"""Verified badges for chefs and creators (product spec § Creator verification).

An account that meets the checks asks for a badge with links and gets a proof code to put in the
bio of its social account. Staff approve, reject or later revoke; each decision is audited and the
user gets an in-app notification with the reason.
"""

import secrets
import uuid
from collections.abc import Iterable
from dataclasses import dataclass
from datetime import timedelta
from typing import Any

from sqlalchemy import func, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.auth_deps import CurrentUser
from app.core.clock import now
from app.core.config import Settings
from app.core.errors import ConflictError, ForbiddenError, NotFoundError
from app.modules.creators.models import CreatorVerification, VerificationStatus
from app.modules.creators.schemas import (
    AdminVerification,
    AdminVerificationPage,
    AdminVerificationQueue,
    EligibilityCheck,
    EligibilityItem,
    MyVerification,
    VerificationRequest,
    VerificationRequestIn,
)
from app.modules.moderation.audit import RequestMeta, record
from app.modules.notifications.dispatch import notify
from app.modules.social.models import NotificationType
from app.modules.users.models import User, VerificationKind
from app.modules.users.service import avatar_urls, to_summary

# No 0/O or 1/I, so the code survives being read off a screen and typed into a bio.
_CODE_ALPHABET = "23456789ABCDEFGHJKLMNPQRSTUVWXYZ"


def new_proof_code() -> str:
    return "crispi-" + "".join(secrets.choice(_CODE_ALPHABET) for _ in range(5))


def set_badge(user: User, kind: VerificationKind | None) -> None:
    """The one place that changes a badge: the kind and the legacy flag move together."""
    user.verification_kind = kind
    user.is_verified_creator = kind is not None


def _request_out(row: CreatorVerification) -> VerificationRequest:
    return VerificationRequest(
        id=row.id,
        kind=row.kind,
        status=row.status,
        links=list(row.links),
        statement=row.statement,
        proof_code=row.proof_code,
        review_note=row.review_note,
        decided_at=row.decided_at,
        created_at=row.created_at,
    )


@dataclass
class CreatorVerificationService:
    session: AsyncSession
    settings: Settings

    # ── The account's side ────────────────────────────────────────────────

    def _checks(self, user: User) -> list[EligibilityItem]:
        s = self.settings
        age_days = (now() - user.created_at).days
        items = [
            EligibilityItem(check=EligibilityCheck.EMAIL_VERIFIED, met=user.is_verified),
            EligibilityItem(
                check=EligibilityCheck.PROFILE_COMPLETE,
                met=user.avatar_media_id is not None and bool((user.bio or "").strip()),
            ),
            EligibilityItem(
                check=EligibilityCheck.MIN_RECIPES,
                met=user.recipe_count >= s.verification_min_recipes,
                required=s.verification_min_recipes,
                current=user.recipe_count,
            ),
            EligibilityItem(
                check=EligibilityCheck.ACCOUNT_AGE,
                met=age_days >= s.verification_min_account_days,
                required=s.verification_min_account_days,
                current=max(age_days, 0),
            ),
        ]
        if s.verification_require_mfa:
            items.insert(
                1,
                EligibilityItem(
                    check=EligibilityCheck.MFA_ENABLED,
                    met=user.mfa_totp_enabled_at is not None,
                ),
            )
        return items

    async def _user(self, user_id: uuid.UUID) -> User:
        user = await self.session.get(User, user_id)
        if user is None or user.deleted_at is not None:
            raise NotFoundError("User not found.")
        return user

    async def _latest(self, user_id: uuid.UUID) -> CreatorVerification | None:
        return await self.session.scalar(
            select(CreatorVerification)
            .where(CreatorVerification.user_id == user_id)
            .order_by(CreatorVerification.created_at.desc(), CreatorVerification.id.desc())
            .limit(1)
        )

    def _mine(self, user: User, latest: CreatorVerification | None) -> MyVerification:
        checks = self._checks(user)
        return MyVerification(
            kind=user.verification_kind,
            eligible=all(c.met for c in checks),
            checks=checks,
            request=_request_out(latest) if latest else None,
        )

    async def mine(self, viewer: CurrentUser) -> MyVerification:
        async with self.session.begin():
            user = await self._user(viewer.id)
            return self._mine(user, await self._latest(user.id))

    async def ask(self, viewer: CurrentUser, data: VerificationRequestIn) -> MyVerification:
        async with self.session.begin():
            user = await self._user(viewer.id)
            if user.verification_kind == data.kind:
                raise ConflictError(
                    "You already have this badge.", code="verification_already_granted"
                )
            checks = self._checks(user)
            if not all(c.met for c in checks):
                missing = [c.check.value for c in checks if not c.met]
                raise ForbiddenError(
                    "Your account does not meet the checks for a badge yet.",
                    code="verification_not_eligible",
                    extra={"missing": missing},
                )
            latest = await self._latest(user.id)
            if latest is not None and latest.status is VerificationStatus.PENDING:
                raise ConflictError(
                    "You already have a request waiting.", code="verification_pending"
                )
            row = CreatorVerification(
                user_id=user.id,
                kind=data.kind,
                status=VerificationStatus.PENDING,
                links=[str(link) for link in data.links],
                statement=data.statement or None,
                proof_code=new_proof_code(),
            )
            self.session.add(row)
            try:
                await self.session.flush()
            except IntegrityError as exc:  # a second request raced this one
                raise ConflictError(
                    "You already have a request waiting.", code="verification_pending"
                ) from exc
            return self._mine(user, row)

    async def withdraw(self, viewer: CurrentUser) -> MyVerification:
        async with self.session.begin():
            user = await self._user(viewer.id)
            latest = await self._latest(user.id)
            if latest is None or latest.status is not VerificationStatus.PENDING:
                raise NotFoundError("You have no request waiting.")
            latest.status = VerificationStatus.WITHDRAWN
            latest.decided_at = now()
            return self._mine(user, latest)

    # ── Staff ─────────────────────────────────────────────────────────────

    async def _admin_out(self, rows: Iterable[CreatorVerification]) -> list[AdminVerification]:
        rows = list(rows)
        ids = {r.user_id for r in rows} | {r.reviewer_id for r in rows if r.reviewer_id}
        users = {
            u.id: u
            for u in (await self.session.execute(select(User).where(User.id.in_(ids)))).scalars()
        }
        avatars = await avatar_urls(self.session, self.settings, users.values())
        out: list[AdminVerification] = []
        for r in rows:
            user = users[r.user_id]
            reviewer = users.get(r.reviewer_id) if r.reviewer_id else None
            out.append(
                AdminVerification(
                    **_request_out(r).model_dump(),
                    user=to_summary(user, avatars.get(user.id)),
                    reviewer=to_summary(reviewer, avatars.get(reviewer.id)) if reviewer else None,
                    account_created_at=user.created_at,
                    recipe_count=user.recipe_count,
                    follower_count=user.follower_count,
                    mfa_enabled=user.mfa_totp_enabled_at is not None,
                )
            )
        return out

    async def queue(
        self, queue: AdminVerificationQueue, page: int, page_size: int
    ) -> AdminVerificationPage:
        async with self.session.begin():
            where = CreatorVerification.status == VerificationStatus(queue.value)
            total = await self.session.scalar(select(func.count()).where(where)) or 0
            order = (
                CreatorVerification.created_at.asc()
                if queue is AdminVerificationQueue.PENDING
                else CreatorVerification.created_at.desc()
            )
            rows = (
                await self.session.execute(
                    select(CreatorVerification)
                    .where(where)
                    .order_by(order, CreatorVerification.id)
                    .offset((page - 1) * page_size)
                    .limit(page_size)
                )
            ).scalars()
            return AdminVerificationPage(
                items=await self._admin_out(rows), total=total, page=page, page_size=page_size
            )

    async def _get(self, verification_id: uuid.UUID, *, lock: bool = False) -> CreatorVerification:
        stmt = select(CreatorVerification).where(CreatorVerification.id == verification_id)
        if lock:
            stmt = stmt.with_for_update()
        row = await self.session.scalar(stmt)
        if row is None:
            raise NotFoundError("Verification request not found.")
        return row

    async def get(self, verification_id: uuid.UUID) -> AdminVerification:
        async with self.session.begin():
            return (await self._admin_out([await self._get(verification_id)]))[0]

    async def _decide_pending(self, verification_id: uuid.UUID) -> tuple[CreatorVerification, User]:
        row = await self._get(verification_id, lock=True)
        if row.status is not VerificationStatus.PENDING:
            raise ConflictError(
                "This request was already decided.", code="verification_already_decided"
            )
        return row, await self._user(row.user_id)

    async def _tell(self, row: CreatorVerification, event: str, kind: VerificationKind) -> None:
        data: dict[str, Any] = {"event": event, "verification_kind": kind.value}
        if row.review_note:
            data["note"] = row.review_note
        await notify(
            self.session,
            row.user_id,
            NotificationType.SYSTEM,
            None,
            entity_type="verification",
            entity_id=row.id,
            data=data,
        )

    async def approve(
        self,
        staff: CurrentUser,
        meta: RequestMeta,
        verification_id: uuid.UUID,
        kind: VerificationKind | None,
        note: str | None,
    ) -> AdminVerification:
        async with self.session.begin():
            row, user = await self._decide_pending(verification_id)
            before = {"verification_kind": user.verification_kind}
            badge = kind or row.kind
            row.kind = badge
            row.status = VerificationStatus.APPROVED
            row.reviewer_id = staff.id
            row.review_note = note
            row.decided_at = now()
            set_badge(user, badge)
            record(
                self.session,
                staff,
                meta,
                action="verification.approve",
                target_type="user",
                target_id=user.id,
                before=before,
                after={"verification_kind": badge, "request_id": str(row.id)},
            )
            await self._tell(row, "verification_approved", badge)
            await self.session.flush()
            return (await self._admin_out([row]))[0]

    async def reject(
        self, staff: CurrentUser, meta: RequestMeta, verification_id: uuid.UUID, note: str
    ) -> AdminVerification:
        async with self.session.begin():
            row, user = await self._decide_pending(verification_id)
            row.status = VerificationStatus.REJECTED
            row.reviewer_id = staff.id
            row.review_note = note
            row.decided_at = now()
            record(
                self.session,
                staff,
                meta,
                action="verification.reject",
                target_type="user",
                target_id=user.id,
                after={"request_id": str(row.id), "note": note},
            )
            await self._tell(row, "verification_rejected", row.kind)
            await self.session.flush()
            return (await self._admin_out([row]))[0]

    async def revoke(
        self, staff: CurrentUser, meta: RequestMeta, user_id: uuid.UUID, note: str
    ) -> None:
        async with self.session.begin():
            user = await self._user(user_id)
            if user.verification_kind is None and not user.is_verified_creator:
                raise ConflictError("This account has no badge.", code="verification_none")
            old = user.verification_kind or VerificationKind.CREATOR
            approved = await self.session.scalar(
                select(CreatorVerification)
                .where(
                    CreatorVerification.user_id == user.id,
                    CreatorVerification.status == VerificationStatus.APPROVED,
                )
                .order_by(CreatorVerification.decided_at.desc().nulls_last())
                .limit(1)
                .with_for_update()
            )
            if approved is None:  # a badge from before requests existed: keep a record of it
                approved = CreatorVerification(
                    user_id=user.id, kind=old, links=[], proof_code=new_proof_code()
                )
                self.session.add(approved)
            approved.status = VerificationStatus.REVOKED
            approved.reviewer_id = staff.id
            approved.review_note = note
            approved.decided_at = now()
            set_badge(user, None)
            record(
                self.session,
                staff,
                meta,
                action="verification.revoke",
                target_type="user",
                target_id=user.id,
                before={"verification_kind": old},
                after={"verification_kind": None, "note": note},
            )
            await self.session.flush()
            await self._tell(approved, "verification_revoked", old)

    @staticmethod
    def stale_after() -> timedelta:  # pragma: no cover - documented constant
        return timedelta(days=365)
