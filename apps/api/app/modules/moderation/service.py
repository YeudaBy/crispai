"""Moderation queue for staff (product spec § Admin console, PLAN L3)."""

import uuid
from collections.abc import Iterable, Sequence
from dataclasses import dataclass
from typing import Any

from sqlalchemy import func, select, tuple_
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.auth_deps import CurrentUser
from app.core.clock import now
from app.core.config import Settings
from app.core.errors import ConflictError, NotFoundError, ValidationFailedError
from app.modules.moderation.audit import RequestMeta, record
from app.modules.moderation.models import ModerationAction, ModerationActionType
from app.modules.moderation.schemas import (
    AdminReport,
    AdminReportPage,
    ReportedContent,
    ReportQueue,
    ResolveAction,
)
from app.modules.recipes.models import ModerationState, Recipe
from app.modules.social.models import Comment, CookedPost, Report, ReportStatus, ReportTarget
from app.modules.users.models import User
from app.modules.users.schemas import UserSummary
from app.modules.users.service import avatar_urls, to_summary

ACTIVE = (ReportStatus.OPEN, ReportStatus.IN_REVIEW)
EXCERPT = 280

Hideable = Recipe | Comment | CookedPost


def _short(text: str | None) -> str | None:
    if not text:
        return None
    text = " ".join(text.split())
    return text if len(text) <= EXCERPT else text[: EXCERPT - 1].rstrip() + "…"


@dataclass
class ModerationService:
    session: AsyncSession
    settings: Settings

    # ── Queue ──────────────────────────────────────────────────────────────

    async def list_reports(
        self,
        queue: ReportQueue,
        target_type: ReportTarget | None,
        page: int,
        page_size: int,
    ) -> AdminReportPage:
        async with self.session.begin():
            statuses = ACTIVE if queue is ReportQueue.ACTIVE else (ReportStatus(queue.value),)
            where: list[Any] = [Report.status.in_(statuses)]
            if target_type is not None:
                where.append(Report.target_type == target_type)
            total = await self.session.scalar(select(func.count()).where(*where)) or 0
            # Waiting reports are worked urgent first, then oldest first; closed ones are looked
            # up newest first.
            order = (
                (Report.urgent.desc(), Report.created_at.asc())
                if queue is ReportQueue.ACTIVE
                else (Report.created_at.desc(),)
            )
            reports = list(
                (
                    await self.session.execute(
                        select(Report)
                        .where(*where)
                        .order_by(*order, Report.id)
                        .offset((page - 1) * page_size)
                        .limit(page_size)
                    )
                ).scalars()
            )
            items = await self._present(reports)
        return AdminReportPage(items=items, total=total, page=page, page_size=page_size)

    async def get_report(self, report_id: uuid.UUID) -> AdminReport:
        async with self.session.begin():
            report = await self._report(report_id)
            return (await self._present([report]))[0]

    # ── Actions ────────────────────────────────────────────────────────────

    async def claim(
        self, actor: CurrentUser, meta: RequestMeta, report_id: uuid.UUID
    ) -> AdminReport:
        async with self.session.begin():
            report = await self._report(report_id, for_update=True)
            self._ensure_active(report)
            before = self._state(report)
            report.status = ReportStatus.IN_REVIEW
            report.assignee_id = actor.id
            record(
                self.session,
                actor,
                meta,
                action="report.claim",
                target_type="report",
                target_id=report.id,
                before=before,
                after=self._state(report),
            )
            await self.session.flush()
            return (await self._present([report]))[0]

    async def resolve(
        self,
        actor: CurrentUser,
        meta: RequestMeta,
        report_id: uuid.UUID,
        action: ResolveAction,
        note: str,
    ) -> AdminReport:
        async with self.session.begin():
            report = await self._report(report_id, for_update=True)
            self._ensure_active(report)
            if action is ResolveAction.HIDE:
                if report.target_type is ReportTarget.USER:
                    raise ValidationFailedError("Users can't be hidden.", code="cannot_hide_user")
                content = await self._content(report.target_type, report.target_id)
                if content is None:
                    raise ConflictError(
                        "The content was deleted. Dismiss the report instead.",
                        code="content_gone",
                    )
                await self._set_state(
                    actor,
                    meta,
                    content,
                    report.target_type,
                    ModerationState.HIDDEN,
                    reason=note,
                    report_id=report.id,
                )
            # Every waiting report on the same content is settled by the same decision.
            siblings = await self._active_on_target(report.target_type, report.target_id)
            for item in siblings:
                before = self._state(item)
                item.status = ReportStatus.ACTIONED
                item.assignee_id = item.assignee_id or actor.id
                item.resolution_note = note
                item.resolved_at = now()
                record(
                    self.session,
                    actor,
                    meta,
                    action="report.resolve",
                    target_type="report",
                    target_id=item.id,
                    before=before,
                    after={**self._state(item), "action": action.value},
                )
            await self.session.flush()
            return (await self._present([report]))[0]

    async def dismiss(
        self, actor: CurrentUser, meta: RequestMeta, report_id: uuid.UUID, note: str | None
    ) -> AdminReport:
        async with self.session.begin():
            report = await self._report(report_id, for_update=True)
            self._ensure_active(report)
            before = self._state(report)
            report.status = ReportStatus.DISMISSED
            report.assignee_id = report.assignee_id or actor.id
            report.resolution_note = note
            report.resolved_at = now()
            record(
                self.session,
                actor,
                meta,
                action="report.dismiss",
                target_type="report",
                target_id=report.id,
                before=before,
                after=self._state(report),
            )
            await self.session.flush()
            return (await self._present([report]))[0]

    async def restore(
        self,
        actor: CurrentUser,
        meta: RequestMeta,
        target_type: ReportTarget,
        target_id: uuid.UUID,
        reason: str,
    ) -> None:
        async with self.session.begin():
            if target_type is ReportTarget.USER:
                raise ValidationFailedError("Users can't be hidden.", code="cannot_hide_user")
            content = await self._content(target_type, target_id)
            if content is None:
                raise NotFoundError("Content not found.")
            if content.moderation_state is ModerationState.OK:
                return
            await self._set_state(
                actor, meta, content, target_type, ModerationState.OK, reason=reason
            )

    # ── Internals ──────────────────────────────────────────────────────────

    async def _report(self, report_id: uuid.UUID, *, for_update: bool = False) -> Report:
        query = select(Report).where(Report.id == report_id)
        if for_update:
            query = query.with_for_update()
        report = await self.session.scalar(query)
        if report is None:
            raise NotFoundError("Report not found.")
        return report

    @staticmethod
    def _ensure_active(report: Report) -> None:
        if report.status not in ACTIVE:
            raise ConflictError("This report is already closed.", code="report_closed")

    @staticmethod
    def _state(report: Report) -> dict[str, Any]:
        return {
            "status": report.status.value,
            "assignee_id": str(report.assignee_id) if report.assignee_id else None,
            "resolution_note": report.resolution_note,
        }

    async def _active_on_target(
        self, target_type: ReportTarget, target_id: uuid.UUID
    ) -> list[Report]:
        return list(
            (
                await self.session.execute(
                    select(Report)
                    .where(
                        Report.target_type == target_type,
                        Report.target_id == target_id,
                        Report.status.in_(ACTIVE),
                    )
                    .with_for_update()
                )
            ).scalars()
        )

    async def _content(self, target_type: ReportTarget, target_id: uuid.UUID) -> Hideable | None:
        match target_type:
            case ReportTarget.RECIPE:
                return await self.session.scalar(
                    select(Recipe)
                    .where(Recipe.id == target_id, Recipe.deleted_at.is_(None))
                    .with_for_update()
                )
            case ReportTarget.COMMENT:
                return await self.session.scalar(
                    select(Comment)
                    .where(Comment.id == target_id, Comment.deleted_at.is_(None))
                    .with_for_update()
                )
            case ReportTarget.COOKED_POST:
                return await self.session.scalar(
                    select(CookedPost)
                    .where(CookedPost.id == target_id, CookedPost.deleted_at.is_(None))
                    .with_for_update()
                )
        return None

    async def _set_state(
        self,
        actor: CurrentUser,
        meta: RequestMeta,
        content: Hideable,
        target_type: ReportTarget,
        state: ModerationState,
        *,
        reason: str,
        report_id: uuid.UUID | None = None,
    ) -> None:
        before = content.moderation_state
        content.moderation_state = state
        verb = (
            ModerationActionType.HIDE
            if state is ModerationState.HIDDEN
            else ModerationActionType.RESTORE
        )
        self.session.add(
            ModerationAction(
                actor_id=actor.id,
                target_type=target_type,
                target_id=content.id,
                action=verb,
                reason=reason,
                report_id=report_id,
            )
        )
        record(
            self.session,
            actor,
            meta,
            action=f"{target_type.value}.{verb.value}",
            target_type=target_type.value,
            target_id=content.id,
            before={"moderation_state": before.value},
            after={"moderation_state": state.value, "reason": reason},
        )

    async def _users(self, ids: Iterable[uuid.UUID | None]) -> dict[uuid.UUID, UserSummary]:
        wanted = {i for i in ids if i is not None}
        if not wanted:
            return {}
        users = list(
            (await self.session.execute(select(User).where(User.id.in_(wanted)))).scalars()
        )
        avatars = await avatar_urls(self.session, self.settings, users)
        return {u.id: to_summary(u, avatars.get(u.id)) for u in users}

    async def _present(self, reports: Sequence[Report]) -> list[AdminReport]:
        if not reports:
            return []
        by_type: dict[ReportTarget, set[uuid.UUID]] = {}
        for r in reports:
            by_type.setdefault(r.target_type, set()).add(r.target_id)

        recipes: dict[uuid.UUID, Recipe] = {}
        comments: dict[uuid.UUID, Comment] = {}
        posts: dict[uuid.UUID, CookedPost] = {}
        users: dict[uuid.UUID, User] = {}
        if ids := by_type.get(ReportTarget.COMMENT):
            found_comments = await self.session.scalars(select(Comment).where(Comment.id.in_(ids)))
            comments = {c.id: c for c in found_comments}
        if ids := by_type.get(ReportTarget.COOKED_POST):
            found_posts = await self.session.scalars(
                select(CookedPost).where(CookedPost.id.in_(ids))
            )
            posts = {p.id: p for p in found_posts}
        recipe_ids = set(by_type.get(ReportTarget.RECIPE, set()))
        recipe_ids |= {c.recipe_id for c in comments.values()}
        recipe_ids |= {p.recipe_id for p in posts.values()}
        if recipe_ids:
            found_recipes = await self.session.scalars(
                select(Recipe).where(Recipe.id.in_(recipe_ids))
            )
            recipes = {r.id: r for r in found_recipes}
        if ids := by_type.get(ReportTarget.USER):
            found_users = await self.session.scalars(select(User).where(User.id.in_(ids)))
            users = {u.id: u for u in found_users}

        people = await self._users(
            [r.reporter_id for r in reports]
            + [r.assignee_id for r in reports]
            + [x.author_id for x in recipes.values()]
            + [c.author_id for c in comments.values()]
            + [p.user_id for p in posts.values()]
            + list(users)
        )

        keys = {(r.target_type, r.target_id) for r in reports}
        rows = await self.session.execute(
            select(Report.target_type, Report.target_id, func.count())
            .where(
                Report.status.in_(ACTIVE),
                tuple_(Report.target_type, Report.target_id).in_(list(keys)),
            )
            .group_by(Report.target_type, Report.target_id)
        )
        counts = {(kind, target): n for kind, target, n in rows}

        def content(r: Report) -> ReportedContent:
            base: dict[str, Any] = {"type": r.target_type, "id": r.target_id}
            match r.target_type:
                case ReportTarget.RECIPE:
                    recipe = recipes.get(r.target_id)
                    if recipe is not None:
                        return ReportedContent(
                            **base,
                            available=recipe.deleted_at is None,
                            title=recipe.title,
                            excerpt=_short(recipe.description),
                            author=people.get(recipe.author_id),
                            recipe_id=recipe.id,
                            recipe_slug=recipe.slug,
                            moderation_state=recipe.moderation_state,
                        )
                case ReportTarget.COMMENT:
                    comment = comments.get(r.target_id)
                    if comment is not None:
                        parent = recipes.get(comment.recipe_id)
                        return ReportedContent(
                            **base,
                            available=comment.deleted_at is None,
                            title=parent.title if parent else None,
                            excerpt=_short(comment.body),
                            author=people.get(comment.author_id),
                            recipe_id=comment.recipe_id,
                            recipe_slug=parent.slug if parent else None,
                            moderation_state=comment.moderation_state,
                        )
                case ReportTarget.COOKED_POST:
                    post = posts.get(r.target_id)
                    if post is not None:
                        parent = recipes.get(post.recipe_id)
                        return ReportedContent(
                            **base,
                            available=post.deleted_at is None,
                            title=parent.title if parent else None,
                            excerpt=_short(post.note),
                            author=people.get(post.user_id),
                            recipe_id=post.recipe_id,
                            recipe_slug=parent.slug if parent else None,
                            moderation_state=post.moderation_state,
                        )
                case ReportTarget.USER:
                    user = users.get(r.target_id)
                    if user is not None:
                        return ReportedContent(
                            **base,
                            available=user.deleted_at is None,
                            title=user.display_name,
                            excerpt=_short(user.bio),
                            author=people.get(user.id),
                            recipe_id=None,
                            recipe_slug=None,
                            moderation_state=None,
                        )
            return ReportedContent(
                **base,
                available=False,
                title=None,
                excerpt=None,
                author=None,
                recipe_id=None,
                recipe_slug=None,
                moderation_state=None,
            )

        return [
            AdminReport(
                id=r.id,
                target=content(r),
                reason=r.reason,
                details=r.details,
                urgent=r.urgent,
                status=r.status,
                reporter=people.get(r.reporter_id) if r.reporter_id else None,
                assignee=people.get(r.assignee_id) if r.assignee_id else None,
                resolution_note=r.resolution_note,
                resolved_at=r.resolved_at,
                created_at=r.created_at,
                open_reports_on_target=counts.get((r.target_type, r.target_id), 0),
            )
            for r in reports
        ]
