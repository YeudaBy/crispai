import asyncio
import uuid
from typing import Any

from app.core.logging import get_logger
from app.modules.jobs.outbox import JobContext, job
from app.modules.media.models import Media, MediaStatus
from app.modules.media.processing import RejectedImageError, process_image
from app.modules.media.service import PROCESS_MEDIA, variant_key
from app.modules.media.storage import ObjectNotFoundError

log = get_logger(__name__)


@job(PROCESS_MEDIA)
async def process_media(ctx: JobContext, payload: dict[str, Any]) -> None:
    """Idempotent: does nothing unless the media is still `processing`."""
    media_id = uuid.UUID(payload["media_id"])
    async with ctx.sessionmaker() as session, session.begin():
        media = await session.get(Media, media_id, with_for_update=True)
        if media is None or media.status is not MediaStatus.PROCESSING:
            return
        try:
            original = await ctx.storage.read(media.storage_key)
            result = await asyncio.to_thread(process_image, original)
        except (RejectedImageError, ObjectNotFoundError) as exc:
            log.info("media_rejected", media_id=str(media_id), reason=str(exc))
            media.status = MediaStatus.REJECTED
            await ctx.storage.delete(media.storage_key)
            return

        variants: dict[str, Any] = {}
        for variant in result.variants:
            key = variant_key(media.owner_id, media.id, variant.name)
            await ctx.storage.write(key, variant.data, content_type="image/webp")
            variants[variant.name] = {"key": key, "w": variant.width, "h": variant.height}

        media.variants = variants
        media.width, media.height = result.width, result.height
        media.blurhash = result.blurhash
        media.mime_type = result.mime_type
        media.status = MediaStatus.READY
        # The original may carry EXIF/GPS data: only the re-encoded variants are kept.
        await ctx.storage.delete(media.storage_key)
