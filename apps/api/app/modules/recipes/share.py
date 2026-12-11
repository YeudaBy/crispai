"""Preview and search images for a recipe, rendered once and kept in media storage."""

import asyncio
import hashlib
import uuid

from sqlalchemy.ext.asyncio import AsyncSession

from app.core.errors import NotFoundError
from app.modules.media.models import Media, MediaStatus
from app.modules.media.storage import ObjectNotFoundError, Storage
from app.modules.recipes.models import Recipe
from app.modules.recipes.service import can_view
from app.modules.recipes.share_image import RENDER_VERSION, Variant, render

SOURCE_VARIANT = "lg"


def storage_key(recipe_id: uuid.UUID, title: str, cover_key: str | None, variant: Variant) -> str:
    """Changes whenever the picture would change (title, cover or drawing code)."""
    fingerprint = hashlib.sha256(f"{RENDER_VERSION}|{title}|{cover_key or ''}".encode()).hexdigest()
    return f"share/{recipe_id}/{fingerprint[:20]}/{variant}.jpg"


async def share_image(
    session: AsyncSession, storage: Storage, recipe_id: uuid.UUID, variant: Variant
) -> bytes:
    """JPEG for anyone who may open the recipe without signing in (published, public or
    unlisted). Crops need a cover photo; the card has a version without one."""
    recipe = await session.get(Recipe, recipe_id)
    if recipe is None or recipe.deleted_at is not None or not can_view(recipe, None):
        raise NotFoundError("Recipe not found.")

    cover_key: str | None = None
    if recipe.cover_media_id is not None:
        media = await session.get(Media, recipe.cover_media_id)
        if media is not None and media.status is MediaStatus.READY:
            entry = media.variants.get(SOURCE_VARIANT) or media.variants.get("original") or {}
            cover_key = entry.get("key")
    if variant != "card" and cover_key is None:
        raise NotFoundError("This recipe has no photo.")

    key = storage_key(recipe.id, recipe.title, cover_key, variant)
    try:
        return await storage.read(key)
    except ObjectNotFoundError:
        pass
    cover = await storage.read(cover_key) if cover_key else None
    data = await asyncio.to_thread(render, variant, title=recipe.title, cover=cover)
    await storage.write(key, data, content_type="image/jpeg")
    return data
