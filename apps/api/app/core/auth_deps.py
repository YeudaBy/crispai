"""Authentication dependencies and route-level auth markers.

Every route must declare exactly one auth marker (enforced by `tests/api/test_route_auth.py`):
`public`, `optional_user`, `current_user`, `verified_user` or `require_staff(role)`.
"""

import uuid
from collections.abc import Awaitable, Callable
from dataclasses import dataclass
from typing import Annotated, Any

from fastapi import Depends, Request
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy import select

from app.core.clock import now
from app.core.errors import ForbiddenError, UnauthorizedError
from app.core.security.tokens import InvalidTokenError, TokenSigner
from app.db.session import SessionDep
from app.modules.recipes.domain.units import MeasurementSystem
from app.modules.users.models import Role, User, UserStatus

_bearer = HTTPBearer(auto_error=False, description="Access token from /v1/auth/login")


@dataclass(frozen=True, slots=True)
class CurrentUser:
    id: uuid.UUID
    role: Role
    is_verified: bool
    session_id: uuid.UUID
    amr: tuple[str, ...]
    locale: str
    measurement_system: MeasurementSystem = MeasurementSystem.METRIC

    @property
    def is_staff(self) -> bool:
        return self.role.at_least(Role.MODERATOR)


def _mark[F: Callable[..., Any]](fn: F) -> F:
    fn.__auth_marker__ = True  # type: ignore[attr-defined]  # tag read by is_auth_marker
    return fn


def is_auth_marker(call: object) -> bool:
    return bool(getattr(call, "__auth_marker__", False))


async def _resolve(
    request: Request,
    session: SessionDep,
    credentials: HTTPAuthorizationCredentials | None,
) -> CurrentUser | None:
    if credentials is None:
        return None
    signer: TokenSigner = request.app.state.token_signer
    try:
        claims = signer.verify_access_token(credentials.credentials)
    except InvalidTokenError as exc:
        raise UnauthorizedError(
            "The access token is invalid or expired.",
            code="invalid_token",
            headers={"WWW-Authenticate": 'Bearer error="invalid_token"'},
        ) from exc

    user = (
        await session.execute(
            select(User).where(User.id == claims.user_id, User.deleted_at.is_(None))
        )
    ).scalar_one_or_none()
    # End the read-only transaction so the route's service can open its own.
    await session.commit()
    if user is None:
        raise UnauthorizedError("The account no longer exists.", code="account_not_found")
    if user.status is UserStatus.BANNED or (
        user.status is UserStatus.SUSPENDED
        and (user.suspended_until is None or user.suspended_until > now())
    ):
        raise ForbiddenError("This account is suspended.", code="account_suspended")
    return CurrentUser(
        id=user.id,
        role=user.role,  # always from the DB, never trusted from the token
        is_verified=user.is_verified,
        session_id=claims.session_id,
        amr=claims.amr,
        locale=user.locale,
        measurement_system=user.measurement_system,
    )


Credentials = Annotated[HTTPAuthorizationCredentials | None, Depends(_bearer)]


@_mark
async def public() -> None:
    """Marker: the route is intentionally reachable without authentication."""


@_mark
async def optional_user(
    request: Request, session: SessionDep, credentials: Credentials
) -> CurrentUser | None:
    return await _resolve(request, session, credentials)


@_mark
async def current_user(
    request: Request, session: SessionDep, credentials: Credentials
) -> CurrentUser:
    user = await _resolve(request, session, credentials)
    if user is None:
        raise UnauthorizedError(headers={"WWW-Authenticate": "Bearer"})
    return user


@_mark
async def verified_user(
    request: Request, session: SessionDep, credentials: Credentials
) -> CurrentUser:
    user = await current_user(request, session, credentials)
    if not user.is_verified:
        raise ForbiddenError("Verify your email address to do this.", code="email_not_verified")
    return user


def require_staff(minimum: Role = Role.MODERATOR) -> Callable[..., Awaitable[CurrentUser]]:
    @_mark
    async def dependency(
        request: Request, session: SessionDep, credentials: Credentials
    ) -> CurrentUser:
        user = await current_user(request, session, credentials)
        if not user.role.at_least(minimum):
            raise ForbiddenError()
        if request.app.state.settings.staff_require_mfa and "mfa" not in user.amr:
            raise ForbiddenError("Multi-factor authentication is required.", code="mfa_required")
        return user

    return dependency


Public = Depends(public)
OptionalUser = Annotated[CurrentUser | None, Depends(optional_user)]
AuthUser = Annotated[CurrentUser, Depends(current_user)]
VerifiedUser = Annotated[CurrentUser, Depends(verified_user)]
