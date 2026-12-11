"""Two-step sign-in with an authenticator app (TOTP). Required for staff (docs/security.md).

Enrolling: `setup` stores a new secret (encrypted) and returns it once; `confirm` checks the
first code, turns two-step sign-in on and upgrades the session. Afterwards `verify` upgrades a
fresh session. An upgraded session carries "mfa" in `amr`, in every token refreshed from it,
and lives for ADMIN_REFRESH_TTL_HOURS.
"""

import uuid
from dataclasses import dataclass

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.auth_deps import CurrentUser
from app.core.clock import now
from app.core.errors import ConflictError, FieldError, ForbiddenError, ValidationFailedError
from app.core.logging import get_logger
from app.core.security import totp
from app.core.security.secretbox import SecretBox
from app.modules.auth.models import ClientKind, RefreshToken
from app.modules.auth.schemas import AuthResult, MfaStatus, TotpSetup
from app.modules.auth.service import AuthService, ClientInfo
from app.modules.users.models import Role, User

log = get_logger(__name__)

MFA_AMR = ("pwd", "mfa")


def _context(user_id: uuid.UUID) -> bytes:
    return b"totp:" + user_id.bytes


def _bad_code() -> ValidationFailedError:
    return ValidationFailedError(
        "The code is wrong or was already used.",
        errors=[
            FieldError(
                loc=["body", "code"],
                code="mfa_code_invalid",
                message="The code is wrong or was already used.",
            )
        ],
    )


@dataclass
class MfaService:
    auth: AuthService
    box: SecretBox

    @property
    def _session(self) -> AsyncSession:
        return self.auth.session

    async def status(self, viewer: CurrentUser) -> MfaStatus:
        async with self._session.begin():
            user = await self._user(viewer.id)
            return MfaStatus(
                enrolled=user.mfa_totp_enabled_at is not None,
                required=viewer.is_staff and self.auth.settings.staff_require_mfa,
                verified="mfa" in viewer.amr,
            )

    async def setup(self, viewer: CurrentUser) -> TotpSetup:
        if not viewer.role.at_least(Role.MODERATOR):
            raise ForbiddenError(
                "Two-step sign-in is only available to staff for now.", code="mfa_staff_only"
            )
        async with self._session.begin():
            user = await self._user(viewer.id, for_update=True)
            if user.mfa_totp_enabled_at is not None:
                raise ConflictError(
                    "Two-step sign-in is already on for this account.", code="mfa_already_enrolled"
                )
            secret = totp.new_secret()
            user.mfa_totp_secret_enc = self.box.seal(secret, context=_context(user.id))
            user.mfa_totp_last_step = None
            return TotpSetup(
                secret=totp.to_base32(secret),
                otpauth_uri=totp.provisioning_uri(
                    secret, account=user.email, issuer=self.auth.settings.mfa_issuer
                ),
            )

    async def confirm(self, viewer: CurrentUser, code: str, client: ClientInfo) -> AuthResult:
        async with self._session.begin():
            user = await self._user(viewer.id, for_update=True)
            if user.mfa_totp_enabled_at is not None:
                raise ConflictError(
                    "Two-step sign-in is already on for this account.", code="mfa_already_enrolled"
                )
            if user.mfa_totp_secret_enc is None:
                raise ConflictError("Start the setup first.", code="mfa_setup_not_started")
            self._check_code(user, code)
            user.mfa_totp_enabled_at = now()
            log.info("mfa_enrolled", user_id=str(user.id))
            return await self._upgrade(viewer, user, client)

    async def verify(self, viewer: CurrentUser, code: str, client: ClientInfo) -> AuthResult:
        async with self._session.begin():
            user = await self._user(viewer.id, for_update=True)
            if user.mfa_totp_enabled_at is None:
                raise ConflictError(
                    "Two-step sign-in is not set up for this account.", code="mfa_not_enrolled"
                )
            self._check_code(user, code)
            return await self._upgrade(viewer, user, client)

    # ── Internals ──────────────────────────────────────────────────────────

    async def _user(self, user_id: uuid.UUID, *, for_update: bool = False) -> User:
        query = select(User).where(User.id == user_id, User.deleted_at.is_(None))
        if for_update:
            query = query.with_for_update()
        user = await self._session.scalar(query)
        if user is None:  # the access token outlived the account
            raise ForbiddenError("The account no longer exists.", code="account_not_found")
        return user

    def _check_code(self, user: User, code: str) -> None:
        if user.mfa_totp_secret_enc is None:
            raise _bad_code()
        try:
            secret = self.box.open(user.mfa_totp_secret_enc, context=_context(user.id))
        except Exception as exc:  # wrong key or tampered row: never a usable secret
            log.error("mfa_secret_unreadable", user_id=str(user.id), error=type(exc).__name__)
            raise _bad_code() from exc
        step = totp.matching_step(secret, code)
        if step is None or (
            user.mfa_totp_last_step is not None and step <= user.mfa_totp_last_step
        ):
            raise _bad_code()
        user.mfa_totp_last_step = step

    async def _upgrade(self, viewer: CurrentUser, user: User, client: ClientInfo) -> AuthResult:
        # The upgraded session replaces the one that asked for it.
        kind = await self._session.scalar(
            select(RefreshToken.client).where(RefreshToken.family_id == viewer.session_id).limit(1)
        )
        await self.auth._revoke_family(viewer.session_id)
        session_client = ClientInfo(
            kind=kind or ClientKind.WEB, ip=client.ip, user_agent=client.user_agent
        )
        return await self.auth._issue(user, session_client, amr=MFA_AMR)
