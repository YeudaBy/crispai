import re
import secrets
import unicodedata

from sqlalchemy import exists, select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.auth_deps import CurrentUser
from app.core.clock import now
from app.core.errors import ConflictError, NotFoundError
from app.modules.auth.models import RefreshToken
from app.modules.users.models import User
from app.modules.users.schemas import Me, MeUpdate, ProfileLink, UserProfile, UserSummary


def to_summary(user: User) -> UserSummary:
    return UserSummary(
        id=user.id,
        handle=user.handle,
        display_name=user.display_name,
        avatar_url=None,  # resolved from media once avatars are uploaded (PLAN 1.7)
        is_verified_creator=user.is_verified_creator,
    )


def to_profile(user: User) -> UserProfile:
    return UserProfile(
        **to_summary(user).model_dump(),
        bio=user.bio,
        links=[ProfileLink.model_validate(link) for link in user.links],
        recipe_count=user.recipe_count,
        follower_count=user.follower_count,
        following_count=user.following_count,
        created_at=user.created_at,
    )


def to_me(user: User) -> Me:
    return Me(
        **to_profile(user).model_dump(),
        email=user.email,
        email_verified=user.is_verified,
        role=user.role,
        locale=user.locale,
        measurement_system=user.measurement_system,
    )


async def handle_taken(session: AsyncSession, handle: str) -> bool:
    return bool(await session.scalar(select(exists().where(User.handle == handle))))


def _handle_base(seed: str) -> str:
    ascii_text = unicodedata.normalize("NFKD", seed).encode("ascii", "ignore").decode()
    base = re.sub(r"[^a-z0-9]+", "_", ascii_text.lower()).strip("_")[:24]
    return base if len(base) >= 3 else "cook"


async def generate_handle(session: AsyncSession, *seeds: str | None) -> str:
    """A free handle derived from the name or email, e.g. "dana_levi" or "dana_levi_4821"."""
    for seed in seeds:
        if not seed:
            continue
        base = _handle_base(seed)
        if base != "cook" and not await handle_taken(session, base):
            return base
    base = _handle_base(next((s for s in seeds if s), "cook"))
    for _ in range(20):
        candidate = f"{base[:25]}_{secrets.randbelow(10_000):04d}"
        if not await handle_taken(session, candidate):
            return candidate
    raise ConflictError("Could not generate a free handle.", code="handle_generation_failed")


async def get_active_user(session: AsyncSession, user_id: object) -> User:
    user = await session.scalar(select(User).where(User.id == user_id, User.deleted_at.is_(None)))
    if user is None:
        raise NotFoundError("User not found.")
    return user


async def get_profile_by_handle(session: AsyncSession, handle: str) -> UserProfile:
    user = await session.scalar(
        select(User).where(User.handle == handle.lower(), User.deleted_at.is_(None))
    )
    if user is None:
        raise NotFoundError("User not found.")
    return to_profile(user)


async def update_me(session: AsyncSession, viewer: CurrentUser, changes: MeUpdate) -> Me:
    async with session.begin():
        user = await get_active_user(session, viewer.id)
        data = changes.model_dump(exclude_unset=True)
        if "handle" in data and data["handle"] is not None and data["handle"] != user.handle:
            if await handle_taken(session, data["handle"]):
                raise ConflictError("This handle is taken.", code="handle_taken")
            user.handle = data["handle"]
        for field in ("display_name", "locale", "measurement_system"):
            if data.get(field) is not None:
                setattr(user, field, data[field])
        if "bio" in data:
            user.bio = data["bio"] or None
        if "links" in data:
            user.links = [link.model_dump(mode="json") for link in changes.links or []]
        await session.flush()
        return to_me(user)


async def delete_me(session: AsyncSession, viewer: CurrentUser) -> None:
    """Soft delete now; personal data is purged by a scheduled job after 30 days."""
    async with session.begin():
        user = await get_active_user(session, viewer.id)
        user.deleted_at = now()
        await session.execute(
            update(RefreshToken)
            .where(RefreshToken.user_id == user.id, RefreshToken.revoked_at.is_(None))
            .values(revoked_at=now())
        )
