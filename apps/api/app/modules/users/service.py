import re
import secrets
import unicodedata
import uuid
from collections.abc import Iterable
from typing import cast

from sqlalchemy import exists, select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.auth_deps import CurrentUser
from app.core.clock import now
from app.core.config import Settings
from app.core.errors import ConflictError, FieldError, NotFoundError, ValidationFailedError
from app.modules.auth.models import AuthIdentity, RefreshToken
from app.modules.media.models import Media, MediaKind, MediaStatus
from app.modules.media.urls import media_url
from app.modules.users.default_avatars import resolve_avatar
from app.modules.users.models import User
from app.modules.users.retention import hide_content_of
from app.modules.users.schemas import (
    Me,
    MeUpdate,
    ProfileLink,
    SignInMethod,
    UserProfile,
    UserSummary,
)


def to_summary(user: User, avatar_url: str | None = None) -> UserSummary:
    return UserSummary(
        id=user.id,
        handle=user.handle,
        display_name=user.display_name,
        avatar_url=avatar_url,
        default_avatar=resolve_avatar(user.id, user.default_avatar),
        is_verified_creator=user.is_verified_creator,
        verification_kind=user.verification_kind,
    )


def to_profile(
    user: User, avatar_url: str | None = None, banner_url: str | None = None
) -> UserProfile:
    return UserProfile(
        **to_summary(user, avatar_url).model_dump(),
        banner_url=banner_url,
        bio=user.bio,
        links=[ProfileLink.model_validate(link) for link in user.links],
        recipe_count=user.recipe_count,
        follower_count=user.follower_count,
        following_count=user.following_count,
        activity_visibility=user.activity_visibility,
        created_at=user.created_at,
    )


def to_me(
    user: User,
    avatar_url: str | None = None,
    sign_in_methods: Iterable[str] = (),
    banner_url: str | None = None,
) -> Me:
    return Me(
        **to_profile(user, avatar_url, banner_url).model_dump(),
        email=user.email,
        email_verified=user.is_verified,
        role=user.role,
        locale=user.locale,
        measurement_system=user.measurement_system,
        sign_in_methods=cast("list[SignInMethod]", sorted(set(sign_in_methods))),
    )


async def sign_in_methods(session: AsyncSession, user_id: uuid.UUID) -> list[str]:
    """The providers this user has an identity with (password, google, apple)."""
    rows = await session.scalars(
        select(AuthIdentity.provider).where(AuthIdentity.user_id == user_id).distinct()
    )
    return [str(provider) for provider in rows]


async def load_me(session: AsyncSession, settings: Settings, user: User) -> Me:
    """`Me` with its avatar and banner URLs and sign-in methods filled in."""
    return to_me(
        user,
        await avatar_url(session, settings, user),
        await sign_in_methods(session, user.id),
        await banner_url(session, settings, user),
    )


async def avatar_urls(
    session: AsyncSession, settings: Settings, users: Iterable[User]
) -> dict[uuid.UUID, str | None]:
    """Resolve avatar URLs for many users with one query."""
    wanted = {u.avatar_media_id: u.id for u in users if u.avatar_media_id}
    if not wanted:
        return {}
    rows = (await session.execute(select(Media).where(Media.id.in_(wanted)))).scalars()
    return {wanted[m.id]: media_url(settings, m, "thumb") for m in rows}


async def avatar_url(session: AsyncSession, settings: Settings, user: User) -> str | None:
    return (await avatar_urls(session, settings, [user])).get(user.id)


async def banner_url(session: AsyncSession, settings: Settings, user: User) -> str | None:
    if user.banner_media_id is None:
        return None
    media = await session.get(Media, user.banner_media_id)
    return media_url(settings, media, "lg") if media else None


# Handles nobody can pick, so no one can pass as the service or its staff.
RESERVED_HANDLES = frozenset(
    {
        "admin",
        "administrator",
        "crispai",
        "help",
        "mod",
        "moderator",
        "official",
        "root",
        "staff",
        "support",
        "system",
        "team",
    }
)


async def handle_taken(session: AsyncSession, handle: str) -> bool:
    if handle in RESERVED_HANDLES:
        return True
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


async def get_profile_by_handle(
    session: AsyncSession, settings: Settings, handle: str
) -> UserProfile:
    user = await session.scalar(
        select(User).where(User.handle == handle.lower(), User.deleted_at.is_(None))
    )
    if user is None:
        raise NotFoundError("User not found.")
    return to_profile(
        user, await avatar_url(session, settings, user), await banner_url(session, settings, user)
    )


async def get_me(session: AsyncSession, settings: Settings, viewer: CurrentUser) -> Me:
    user = await get_active_user(session, viewer.id)
    return await load_me(session, settings, user)


async def update_me(
    session: AsyncSession, settings: Settings, viewer: CurrentUser, changes: MeUpdate
) -> Me:
    async with session.begin():
        user = await get_active_user(session, viewer.id)
        data = changes.model_dump(exclude_unset=True)
        if "avatar_media_id" in data:
            user.avatar_media_id = await _checked_image(
                session, viewer, changes.avatar_media_id, "avatar_media_id"
            )
        if "banner_media_id" in data:
            user.banner_media_id = await _checked_image(
                session, viewer, changes.banner_media_id, "banner_media_id"
            )
        if "handle" in data and data["handle"] is not None and data["handle"] != user.handle:
            if await handle_taken(session, data["handle"]):
                raise ConflictError("This handle is taken.", code="handle_taken")
            user.handle = data["handle"]
        for field in ("display_name", "locale", "measurement_system", "activity_visibility"):
            if data.get(field) is not None:
                setattr(user, field, data[field])
        if "default_avatar" in data:
            user.default_avatar = changes.default_avatar.value if changes.default_avatar else None
        if "bio" in data:
            user.bio = data["bio"] or None
        if "links" in data:
            user.links = [link.model_dump(mode="json") for link in changes.links or []]
        await session.flush()
        return await load_me(session, settings, user)


async def _checked_image(
    session: AsyncSession, viewer: CurrentUser, media_id: uuid.UUID | None, field: str
) -> uuid.UUID | None:
    if media_id is None:
        return None
    media = await session.get(Media, media_id)
    if (
        media is None
        or media.owner_id != viewer.id
        or media.status is not MediaStatus.READY
        or media.kind is not MediaKind.IMAGE
    ):
        raise ValidationFailedError(
            "Upload and process the image first.",
            errors=[
                FieldError(
                    loc=["body", field],
                    code="unknown_media",
                    message="The image is not yours or is not ready yet.",
                )
            ],
        )
    return media.id


async def delete_me(session: AsyncSession, viewer: CurrentUser) -> None:
    """Close the account and hide its content now; `retention` purges it after 30 days."""
    async with session.begin():
        user = await get_active_user(session, viewer.id)
        user.deleted_at = now()
        await hide_content_of(session, user.id, user.deleted_at)
        await session.execute(
            update(RefreshToken)
            .where(RefreshToken.user_id == user.id, RefreshToken.revoked_at.is_(None))
            .values(revoked_at=now())
        )
