"""A dedicated sign-in for app store reviewers (`python -m app.cli create-review-account`).

Google Play and the App Store ask for a working login so their reviewers can see the
signed-in parts of the app. Reviewers cannot receive our verification mail, so this
account is created with its email already verified and a generated password. It is an
ordinary member account: no staff role, no special permissions.
"""

import re
import secrets
from dataclasses import dataclass

from pydantic import EmailStr, TypeAdapter
from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.core.clock import now
from app.core.security.passwords import hash_password
from app.modules.auth.models import AuthIdentity, AuthProvider, RefreshToken
from app.modules.users.models import HANDLE_PATTERN, Role, User, UserStatus

DEFAULT_HANDLE = "store_reviewer"
DEFAULT_DISPLAY_NAME = "App Review"


@dataclass(frozen=True)
class ReviewAccountResult:
    email: str
    handle: str
    created: bool
    password: str | None
    """The new password, set only when the account was created or its password reset."""


def generate_password() -> str:
    # 24 URL-safe characters (~144 bits): easy to paste into a console form, no ambiguity.
    return secrets.token_urlsafe(18)


async def ensure_review_account(
    sessionmaker: async_sessionmaker[AsyncSession],
    *,
    email: str,
    handle: str = DEFAULT_HANDLE,
    display_name: str = DEFAULT_DISPLAY_NAME,
    reset_password: bool = False,
) -> ReviewAccountResult:
    """Create the reviewer account, or leave an existing one as is (idempotent).

    With `reset_password`, an existing account gets a new password and all its sessions
    are signed out. The command never touches an account it did not create: an existing
    email must already carry the reviewer handle.
    """
    try:
        email = TypeAdapter(EmailStr).validate_python(email.strip())
    except ValueError as exc:
        raise ValueError(f"{email!r} is not a valid email address.") from exc
    if not re.fullmatch(HANDLE_PATTERN, handle):
        raise ValueError("The handle must be 3 to 30 lowercase letters, digits or underscores.")
    async with sessionmaker() as session, session.begin():
        user = await session.scalar(select(User).where(User.email == email))
        if user is None:
            if await session.scalar(select(User.id).where(User.handle == handle)) is not None:
                raise ValueError(f"The handle @{handle} is already used by another account.")
            password = generate_password()
            user = User(
                email=email,
                handle=handle,
                display_name=display_name,
                locale="he",
                role=Role.MEMBER,
                email_verified_at=now(),
            )
            session.add(user)
            await session.flush()
            session.add(
                AuthIdentity(
                    user_id=user.id,
                    provider=AuthProvider.PASSWORD,
                    provider_subject=email.lower(),
                    password_hash=hash_password(password),
                )
            )
            return ReviewAccountResult(email, handle, created=True, password=password)

        if user.handle.lower() != handle.lower():
            raise ValueError(
                f"{email} belongs to @{user.handle}, not the reviewer handle @{handle}. "
                "Use a separate address for the review account."
            )
        if user.role is not Role.MEMBER:
            raise ValueError("The review account must be an ordinary member, not staff.")
        if user.deleted_at is not None or user.status is not UserStatus.ACTIVE:
            raise ValueError(f"@{user.handle} is deleted or not active; restore it first.")
        if user.email_verified_at is None:
            user.email_verified_at = now()

        identity = await session.scalar(
            select(AuthIdentity).where(
                AuthIdentity.user_id == user.id, AuthIdentity.provider == AuthProvider.PASSWORD
            )
        )
        if not reset_password and identity is not None:
            return ReviewAccountResult(email, user.handle, created=False, password=None)

        password = generate_password()
        if identity is None:
            session.add(
                AuthIdentity(
                    user_id=user.id,
                    provider=AuthProvider.PASSWORD,
                    provider_subject=email.lower(),
                    password_hash=hash_password(password),
                )
            )
        else:
            identity.password_hash = hash_password(password)
        await session.execute(
            update(RefreshToken)
            .where(RefreshToken.user_id == user.id, RefreshToken.revoked_at.is_(None))
            .values(revoked_at=now())
        )
        return ReviewAccountResult(email, user.handle, created=False, password=password)
