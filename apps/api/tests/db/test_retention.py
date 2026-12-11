"""Retention rules promised by the privacy policy: purge 30 days after deletion, refresh tokens
7 days after expiry."""

import uuid
from datetime import timedelta

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.core.clock import now
from app.core.config import Settings
from app.modules.auth.models import ClientKind, RefreshToken
from app.modules.media.models import Media, MediaStatus
from app.modules.media.storage import build_storage
from app.modules.recipes.models import Recipe
from app.modules.users.models import User
from app.modules.users.retention import (
    prune_refresh_tokens,
    purge_deleted_accounts,
    run_housekeeping,
)
from tests.factories import make_recipe, make_user


def _token(user: User, expires_in: timedelta) -> RefreshToken:
    return RefreshToken(
        user_id=user.id,
        family_id=uuid.uuid4(),
        token_hash=uuid.uuid4().bytes * 2,
        client=ClientKind.WEB,
        ip="203.0.113.7",
        user_agent="test",
        expires_at=now() + expires_in,
    )


async def test_purge_removes_accounts_deleted_over_30_days_ago_with_their_files(
    settings: Settings,
    test_sessionmaker: async_sessionmaker[AsyncSession],
    db: AsyncSession,
) -> None:
    storage = build_storage(settings)
    old = await make_user(db, deleted_at=now() - timedelta(days=31))
    recent = await make_user(db, deleted_at=now() - timedelta(days=29))
    active = await make_user(db)
    old_recipe = await make_recipe(db, old)
    await make_recipe(db, active)
    key = f"media/{old.id}/original"
    variant = f"media/{old.id}/w640.webp"
    await storage.write(key, b"x", content_type="image/jpeg")
    await storage.write(variant, b"x", content_type="image/webp")
    db.add(
        Media(
            owner_id=old.id,
            storage_key=key,
            variants={"w640": {"key": variant, "w": 640, "h": 480}},
            status=MediaStatus.READY,
        )
    )
    await db.commit()

    assert await purge_deleted_accounts(test_sessionmaker, storage) == 1

    remaining = set((await db.scalars(select(User.id))).all())
    assert old.id not in remaining
    assert {recent.id, active.id} <= remaining
    assert await db.get(Recipe, old_recipe.id, populate_existing=True) is None
    assert await storage.size(key) is None
    assert await storage.size(variant) is None
    assert await purge_deleted_accounts(test_sessionmaker, storage) == 0


async def test_refresh_tokens_are_pruned_a_week_after_expiry(
    test_sessionmaker: async_sessionmaker[AsyncSession], db: AsyncSession
) -> None:
    user = await make_user(db)
    stale = _token(user, -timedelta(days=8))
    expired_recently = _token(user, -timedelta(days=6))
    live = _token(user, timedelta(days=20))
    db.add_all([stale, expired_recently, live])
    await db.commit()

    assert await prune_refresh_tokens(test_sessionmaker) == 1
    ids = set((await db.scalars(select(RefreshToken.id))).all())
    assert stale.id not in ids
    assert {expired_recently.id, live.id} <= ids


async def test_housekeeping_runs_every_rule(
    settings: Settings,
    test_sessionmaker: async_sessionmaker[AsyncSession],
    db: AsyncSession,
) -> None:
    gone = await make_user(db, deleted_at=now() - timedelta(days=40))
    keeper = await make_user(db)
    db.add(_token(keeper, -timedelta(days=10)))
    await db.commit()

    await run_housekeeping(test_sessionmaker, build_storage(settings))

    assert await db.scalar(select(User.id).where(User.id == gone.id)) is None
    assert await db.scalar(select(RefreshToken.id).where(RefreshToken.user_id == keeper.id)) is None
