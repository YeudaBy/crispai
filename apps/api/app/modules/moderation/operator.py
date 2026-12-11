"""Server-side operator commands for staff accounts (run with `python -m app.cli`).

These are the bootstrap path: the first staff account has to be made by someone with shell
access to the server. Each change is written to the audit log with actor_role "operator".
"""

from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.core.clock import now
from app.modules.auth.models import RefreshToken
from app.modules.moderation.models import AuditLog
from app.modules.users.models import Role, User


async def _user(session: AsyncSession, email: str) -> User:
    user = await session.scalar(
        select(User).where(User.email == email, User.deleted_at.is_(None)).with_for_update()
    )
    if user is None:
        raise ValueError(f"no account with the email {email}")
    return user


async def _end_sessions(session: AsyncSession, user: User) -> None:
    await session.execute(
        update(RefreshToken)
        .where(RefreshToken.user_id == user.id, RefreshToken.revoked_at.is_(None))
        .values(revoked_at=now())
    )


async def set_role(sessions: async_sessionmaker[AsyncSession], email: str, role: Role) -> Role:
    """Give an account a role. Returns the previous role. Signs the account out everywhere."""
    async with sessions() as session, session.begin():
        user = await _user(session, email)
        before = user.role
        user.role = role
        await _end_sessions(session, user)
        session.add(
            AuditLog(
                actor_id=None,
                actor_role="operator",
                action="user.role.update",
                target_type="user",
                target_id=user.id,
                before={"role": before.value},
                after={"role": role.value},
            )
        )
        return before


async def reset_mfa(sessions: async_sessionmaker[AsyncSession], email: str) -> bool:
    """Turn two-step sign-in off, for a lost phone. Returns False if it was already off."""
    async with sessions() as session, session.begin():
        user = await _user(session, email)
        was_on = user.mfa_totp_secret_enc is not None
        user.mfa_totp_secret_enc = None
        user.mfa_totp_enabled_at = None
        user.mfa_totp_last_step = None
        await _end_sessions(session, user)
        session.add(
            AuditLog(
                actor_id=None,
                actor_role="operator",
                action="user.mfa.reset",
                target_type="user",
                target_id=user.id,
                before={"mfa": was_on},
                after={"mfa": False},
            )
        )
        return was_on
