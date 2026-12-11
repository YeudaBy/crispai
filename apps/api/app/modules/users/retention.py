"""What happens to a deleted account, and how long data is kept (docs/security.md, the privacy
policy's "שמירת מידע" section).

- On deletion, the account's own content is hidden at once (soft-deleted).
- 30 days later the account row is deleted for good. Foreign keys cascade to everything the
  person owned, and their image files are removed from storage.
- Refresh tokens, which hold the sign-in IP address and user agent, are deleted 7 days after
  they expire.

The worker runs `run_housekeeping` about once an hour, so every rule here must be idempotent
and safe to run from several workers at once.
"""

import uuid
from datetime import datetime, timedelta
from typing import Any

from sqlalchemy import delete, select, update
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.core.clock import now
from app.core.logging import get_logger
from app.db import models as _all_models  # noqa: F401 - every mapper, e.g. Recipe -> Category
from app.modules.auth.models import RefreshToken
from app.modules.media.models import Media
from app.modules.media.storage import ObjectNotFoundError, Storage
from app.modules.recipes.models import Recipe
from app.modules.social.models import Collection, Comment, CookedPost
from app.modules.users.models import User

ACCOUNT_PURGE_AFTER = timedelta(days=30)
REFRESH_TOKEN_KEEP_AFTER_EXPIRY = timedelta(days=7)
PURGE_BATCH = 50

log = get_logger(__name__)


async def hide_content_of(session: AsyncSession, user_id: uuid.UUID, at: datetime) -> None:
    """Soft-delete everything the account published, so it disappears with the account."""
    for model, owner in (
        (Recipe, Recipe.author_id),
        (Comment, Comment.author_id),
        (CookedPost, CookedPost.user_id),
        (Collection, Collection.owner_id),
    ):
        await session.execute(
            update(model)
            .where(owner == user_id, model.deleted_at.is_(None))
            .values(deleted_at=at)
            .execution_options(synchronize_session=False)
        )


def _media_keys(media: Media) -> list[str]:
    keys = [media.storage_key]
    variants: dict[str, Any] = media.variants or {}
    keys += [v["key"] for v in variants.values() if isinstance(v, dict) and v.get("key")]
    return keys


async def purge_deleted_accounts(
    sessionmaker: async_sessionmaker[AsyncSession], storage: Storage
) -> int:
    """Delete accounts that were deleted more than 30 days ago. Returns how many."""
    cutoff = now() - ACCOUNT_PURGE_AFTER
    purged = 0
    while True:
        async with sessionmaker() as session, session.begin():
            ids = list(
                (
                    await session.scalars(
                        select(User.id)
                        .where(User.deleted_at.is_not(None), User.deleted_at < cutoff)
                        .limit(PURGE_BATCH)
                        .with_for_update(skip_locked=True)
                    )
                ).all()
            )
            if not ids:
                return purged
            media = (await session.scalars(select(Media).where(Media.owner_id.in_(ids)))).all()
            keys = [key for item in media for key in _media_keys(item)]
            await session.execute(delete(User).where(User.id.in_(ids)))
        # Files go only after the rows are gone, so nothing ever points at a missing file.
        # A file that fails to delete is logged and left behind, never retried forever.
        for key in keys:
            try:
                await storage.delete(key)
            except ObjectNotFoundError:
                pass
            except Exception as exc:
                log.warning("purge_file_failed", error=type(exc).__name__)
        purged += len(ids)
        log.info("accounts_purged", count=len(ids))


async def prune_refresh_tokens(sessionmaker: async_sessionmaker[AsyncSession]) -> int:
    """Delete refresh tokens (and the IP and device they hold) 7 days after they expire."""
    cutoff = now() - REFRESH_TOKEN_KEEP_AFTER_EXPIRY
    async with sessionmaker() as session, session.begin():
        result = await session.execute(delete(RefreshToken).where(RefreshToken.expires_at < cutoff))
    count = int(getattr(result, "rowcount", 0) or 0)
    if count:
        log.info("refresh_tokens_pruned", count=count)
    return count


async def run_housekeeping(
    sessionmaker: async_sessionmaker[AsyncSession], storage: Storage
) -> None:
    await purge_deleted_accounts(sessionmaker, storage)
    await prune_refresh_tokens(sessionmaker)
