"""Account lifecycle and token management. Security-sensitive: see docs/security.md."""

import re
import uuid
from dataclasses import dataclass
from datetime import timedelta

import httpx
from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.clock import now
from app.core.config import Settings
from app.core.errors import (
    ConflictError,
    FieldError,
    ForbiddenError,
    UnauthorizedError,
    ValidationFailedError,
)
from app.core.ids import new_id
from app.core.logging import get_logger
from app.core.security.passwords import hash_password, is_breached, needs_rehash, verify_password
from app.core.security.tokens import TokenSigner, hash_opaque_token, new_opaque_token
from app.modules.auth.models import (
    AuthIdentity,
    AuthProvider,
    ClientKind,
    EmailToken,
    EmailTokenPurpose,
    RefreshToken,
)
from app.modules.auth.oauth import OAuthIdentity, OAuthVerificationError, OAuthVerifier
from app.modules.auth.schemas import AuthResult, RegisterRequest
from app.modules.emails.jobs import SEND_EMAIL
from app.modules.jobs.outbox import enqueue
from app.modules.users.models import HANDLE_PATTERN, User, UserStatus
from app.modules.users.service import avatar_url, generate_handle, handle_taken, to_me

log = get_logger(__name__)


@dataclass(frozen=True, slots=True)
class ClientInfo:
    kind: ClientKind
    ip: str | None
    user_agent: str | None


@dataclass
class AuthService:
    session: AsyncSession
    settings: Settings
    signer: TokenSigner
    http: httpx.AsyncClient
    oauth: dict[AuthProvider, OAuthVerifier]

    # ── Registration & login ───────────────────────────────────────────────

    async def register(self, data: RegisterRequest, client: ClientInfo) -> AuthResult:
        await self._check_password_strength(data.password, field="password")
        async with self.session.begin():
            if await self._user_by_email(data.email) is not None:
                # Registration necessarily reveals that an email is in use; it is rate limited.
                raise ConflictError(
                    "An account with this email already exists.", code="email_taken"
                )
            if data.handle and await handle_taken(self.session, data.handle):
                raise ConflictError("This handle is taken.", code="handle_taken")
            handle = data.handle or await generate_handle(
                self.session, data.display_name, data.email.split("@")[0]
            )
            user = User(
                email=data.email,
                handle=handle,
                display_name=data.display_name,
                locale=data.locale,
            )
            self.session.add(user)
            await self.session.flush()
            self.session.add(
                AuthIdentity(
                    user_id=user.id,
                    provider=AuthProvider.PASSWORD,
                    provider_subject=data.email.lower(),
                    password_hash=hash_password(data.password),
                )
            )
            await self._send_email_token(user, EmailTokenPurpose.VERIFY)
            return await self._issue(user, client, is_new_user=True)

    async def login(self, identifier: str, password: str, client: ClientInfo) -> AuthResult:
        """Sign in with an email address or a username (handle)."""
        async with self.session.begin():
            user = await self._user_by_login(identifier)
            identity = (
                await self.session.scalar(
                    select(AuthIdentity).where(
                        AuthIdentity.user_id == user.id,
                        AuthIdentity.provider == AuthProvider.PASSWORD,
                    )
                )
                if user is not None
                else None
            )
            # Always run one hash verification so timing does not reveal whether the account exists.
            valid = verify_password(identity.password_hash if identity else None, password)
            if user is None or identity is None or not valid:
                raise UnauthorizedError(
                    "Email, username or password is incorrect.", code="invalid_credentials"
                )
            self._ensure_can_sign_in(user)
            if identity.password_hash and needs_rehash(identity.password_hash):
                identity.password_hash = hash_password(password)
            return await self._issue(user, client)

    async def oauth_login(
        self,
        provider: AuthProvider,
        id_token: str,
        *,
        nonce: str | None,
        display_name: str | None,
        locale: str,
        client: ClientInfo,
    ) -> AuthResult:
        verifier = self.oauth.get(provider)
        if verifier is None:
            raise UnauthorizedError("Unsupported provider.", code="oauth_provider_unsupported")
        try:
            ident = await verifier.verify(id_token, nonce=nonce)
        except OAuthVerificationError as exc:
            # The reason (expired, wrong audience, nonce mismatch…) never holds token contents.
            log.warning("oauth_rejected", provider=str(provider), reason=str(exc))
            raise UnauthorizedError(
                "Sign-in with this provider failed.", code="oauth_invalid"
            ) from exc

        async with self.session.begin():
            user, is_new = await self._user_for_oauth(ident, display_name, locale)
            self._ensure_can_sign_in(user)
            return await self._issue(user, client, is_new_user=is_new)

    async def _user_for_oauth(
        self, ident: OAuthIdentity, display_name: str | None, locale: str
    ) -> tuple[User, bool]:
        linked = await self.session.scalar(
            select(User)
            .join(AuthIdentity, AuthIdentity.user_id == User.id)
            .where(
                AuthIdentity.provider == ident.provider,
                AuthIdentity.provider_subject == ident.subject,
                User.deleted_at.is_(None),
            )
        )
        if linked is not None:
            return linked, False
        if not ident.email or not ident.email_verified:
            raise UnauthorizedError(
                "The provider did not share a verified email address.", code="oauth_email_required"
            )

        user = await self._user_by_email(ident.email)
        is_new = user is None
        if user is None:
            name = display_name or ident.name or ident.email.split("@")[0]
            user = User(
                email=ident.email,
                email_verified_at=now(),
                handle=await generate_handle(self.session, name, ident.email.split("@")[0]),
                display_name=name[:60],
                locale=locale,
            )
            self.session.add(user)
            await self.session.flush()
        elif user.email_verified_at is None:
            user.email_verified_at = now()  # the provider verified it
        self.session.add(
            AuthIdentity(user_id=user.id, provider=ident.provider, provider_subject=ident.subject)
        )
        return user, is_new

    # ── Tokens ─────────────────────────────────────────────────────────────

    async def refresh(self, refresh_token: str, client: ClientInfo) -> AuthResult:
        async with self.session.begin():
            token = await self.session.scalar(
                select(RefreshToken)
                .where(RefreshToken.token_hash == hash_opaque_token(refresh_token))
                .with_for_update()
            )
            if token is None:
                raise UnauthorizedError("Invalid refresh token.", code="invalid_refresh_token")
            reused = token.used_at is not None or token.revoked_at is not None
            if not reused:
                return await self._rotate(token, client)
            # Reuse of a rotated token means it was stolen: end the whole session family.
            # The revocation must commit, so the error is raised after the transaction ends.
            await self._revoke_family(token.family_id)
        raise UnauthorizedError("Session ended. Sign in again.", code="refresh_token_reused")

    async def _rotate(self, token: RefreshToken, client: ClientInfo) -> AuthResult:
        if token.expires_at <= now():
            raise UnauthorizedError("Session expired. Sign in again.", code="refresh_token_expired")
        token.used_at = now()
        user = await self.session.scalar(
            select(User).where(User.id == token.user_id, User.deleted_at.is_(None))
        )
        if user is None:
            raise UnauthorizedError("Invalid refresh token.", code="invalid_refresh_token")
        self._ensure_can_sign_in(user)
        return await self._issue(
            user, client, family_id=token.family_id, amr=tuple(token.amr or ("pwd",))
        )

    async def logout(self, refresh_token: str) -> None:
        async with self.session.begin():
            token = await self.session.scalar(
                select(RefreshToken).where(
                    RefreshToken.token_hash == hash_opaque_token(refresh_token)
                )
            )
            if token is not None:
                await self._revoke_family(token.family_id)

    async def logout_everywhere(self, user_id: uuid.UUID) -> None:
        async with self.session.begin():
            await self._revoke_all(user_id)

    # ── Email verification & password reset ────────────────────────────────

    async def verify_email(self, raw_token: str) -> None:
        async with self.session.begin():
            token = await self._consume_email_token(raw_token, EmailTokenPurpose.VERIFY)
            user = await self.session.get(User, token.user_id)
            if user is not None and user.email_verified_at is None:
                user.email_verified_at = now()

    async def resend_verification(self, user_id: uuid.UUID) -> None:
        async with self.session.begin():
            user = await self.session.get(User, user_id)
            if user is not None and user.email_verified_at is None:
                await self._send_email_token(user, EmailTokenPurpose.VERIFY)

    async def forgot_password(self, email: str) -> None:
        """Always succeeds from the caller's view, whether or not the account exists."""
        async with self.session.begin():
            user = await self._user_by_email(email)
            if user is not None and user.status is UserStatus.ACTIVE:
                await self._send_email_token(user, EmailTokenPurpose.RESET)

    async def reset_password(self, raw_token: str, password: str) -> None:
        await self._check_password_strength(password, field="password")
        async with self.session.begin():
            token = await self._consume_email_token(raw_token, EmailTokenPurpose.RESET)
            await self._set_password(token.user_id, password)
            user = await self.session.get(User, token.user_id)
            if user is not None and user.email_verified_at is None:
                user.email_verified_at = now()  # they proved access to the inbox
            await self._revoke_all(token.user_id)

    async def change_password(self, user_id: uuid.UUID, current: str, new: str) -> None:
        await self._check_password_strength(new, field="new_password")
        async with self.session.begin():
            identity = await self.session.scalar(
                select(AuthIdentity).where(
                    AuthIdentity.user_id == user_id, AuthIdentity.provider == AuthProvider.PASSWORD
                )
            )
            if identity is None or not verify_password(identity.password_hash, current):
                raise ForbiddenError("The current password is incorrect.", code="invalid_password")
            identity.password_hash = hash_password(new)

    # ── Internals ──────────────────────────────────────────────────────────

    async def _user_by_login(self, identifier: str) -> User | None:
        """An email address when it has an @ past the first character, otherwise a handle."""
        value = identifier.strip()
        if "@" in value.lstrip("@"):
            return await self._user_by_email(value)
        handle = value.lstrip("@").lower()
        if not re.fullmatch(HANDLE_PATTERN, handle):
            return None
        return await self.session.scalar(
            select(User).where(User.handle == handle, User.deleted_at.is_(None))
        )

    async def _user_by_email(self, email: str) -> User | None:
        return await self.session.scalar(
            select(User).where(User.email == email, User.deleted_at.is_(None))
        )

    @staticmethod
    def _ensure_can_sign_in(user: User) -> None:
        suspended = user.status is UserStatus.SUSPENDED and (
            user.suspended_until is None or user.suspended_until > now()
        )
        if user.status is UserStatus.BANNED or suspended:
            raise ForbiddenError("This account is suspended.", code="account_suspended")

    async def _check_password_strength(self, password: str, *, field: str) -> None:
        if self.settings.password_breach_check and await is_breached(password, client=self.http):
            raise ValidationFailedError(
                "Choose a different password.",
                errors=[
                    FieldError(
                        loc=["body", field],
                        code="password_breached",
                        message="This password appears in a known data breach.",
                    )
                ],
            )

    async def _issue(
        self,
        user: User,
        client: ClientInfo,
        *,
        family_id: uuid.UUID | None = None,
        is_new_user: bool = False,
        amr: tuple[str, ...] = ("pwd",),
    ) -> AuthResult:
        family = family_id or new_id()
        raw = new_opaque_token()
        # Sessions that passed two-step sign-in reach staff tools, so they are kept short.
        lifetime = (
            timedelta(hours=self.settings.admin_refresh_ttl_hours)
            if client.kind is ClientKind.ADMIN or "mfa" in amr
            else timedelta(days=self.settings.refresh_ttl_days)
        )
        token = RefreshToken(
            user_id=user.id,
            family_id=family,
            token_hash=hash_opaque_token(raw),
            client=client.kind,
            user_agent=(client.user_agent or "")[:512] or None,
            ip=client.ip,
            expires_at=now() + lifetime,
            amr=list(amr),
        )
        self.session.add(token)
        user.last_seen_at = now()
        await self.session.flush()
        access, _ = self.signer.issue_access_token(
            user_id=user.id, role=user.role.value, session_id=family, amr=amr
        )
        return AuthResult(
            access_token=access,
            expires_in=self.settings.jwt_access_ttl_seconds,
            refresh_token=raw,
            refresh_expires_at=token.expires_at,
            user=to_me(user, await avatar_url(self.session, self.settings, user)),
            is_new_user=is_new_user,
        )

    async def _revoke_family(self, family_id: uuid.UUID) -> None:
        await self.session.execute(
            update(RefreshToken)
            .where(RefreshToken.family_id == family_id, RefreshToken.revoked_at.is_(None))
            .values(revoked_at=now())
        )

    async def _revoke_all(self, user_id: uuid.UUID) -> None:
        await self.session.execute(
            update(RefreshToken)
            .where(RefreshToken.user_id == user_id, RefreshToken.revoked_at.is_(None))
            .values(revoked_at=now())
        )

    async def _send_email_token(self, user: User, purpose: EmailTokenPurpose) -> None:
        raw = new_opaque_token()
        ttl = (
            timedelta(hours=self.settings.email_verify_ttl_hours)
            if purpose is EmailTokenPurpose.VERIFY
            else timedelta(minutes=self.settings.password_reset_ttl_minutes)
        )
        self.session.add(
            EmailToken(
                user_id=user.id,
                purpose=purpose,
                token_hash=hash_opaque_token(raw),
                expires_at=now() + ttl,
            )
        )
        path, template = (
            ("verify-email", "verify_email")
            if purpose is EmailTokenPurpose.VERIFY
            else ("reset-password", "reset_password")
        )
        enqueue(
            self.session,
            SEND_EMAIL,
            {
                "to": user.email,
                "template": template,
                "locale": user.locale,
                "params": {
                    "name": user.display_name,
                    "link": f"{self.settings.web_base_url}/{path}?token={raw}",
                },
            },
        )

    async def _consume_email_token(self, raw: str, purpose: EmailTokenPurpose) -> EmailToken:
        token = await self.session.scalar(
            select(EmailToken)
            .where(
                EmailToken.token_hash == hash_opaque_token(raw),
                EmailToken.purpose == purpose,
            )
            .with_for_update()
        )
        if token is None or token.used_at is not None or token.expires_at <= now():
            raise UnauthorizedError("This link is invalid or has expired.", code="invalid_token")
        token.used_at = now()
        return token

    async def _set_password(self, user_id: uuid.UUID, password: str) -> None:
        identity = await self.session.scalar(
            select(AuthIdentity).where(
                AuthIdentity.user_id == user_id, AuthIdentity.provider == AuthProvider.PASSWORD
            )
        )
        hashed = hash_password(password)
        if identity is None:
            user = await self.session.get(User, user_id)
            if user is None:
                raise UnauthorizedError(
                    "This link is invalid or has expired.", code="invalid_token"
                )
            self.session.add(
                AuthIdentity(
                    user_id=user_id,
                    provider=AuthProvider.PASSWORD,
                    provider_subject=user.email.lower(),
                    password_hash=hashed,
                )
            )
        else:
            identity.password_hash = hashed
