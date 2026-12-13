import asyncio
import tempfile
import uuid
from pathlib import Path
from typing import Any

from app.core.logging import get_logger
from app.modules.jobs.outbox import JobContext, job
from app.modules.media.models import Media, MediaKind, MediaStatus
from app.modules.media.processing import ProcessedImage, RejectedImageError, process_image
from app.modules.media.service import PROCESS_MEDIA, variant_key, video_key
from app.modules.media.storage import ObjectNotFoundError, Storage
from app.modules.media.video import RejectedVideoError, process_video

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
            if media.kind is MediaKind.VIDEO:
                await _process_video(ctx.storage, media)
            else:
                await _process_image(ctx.storage, media)
        except (RejectedImageError, RejectedVideoError, ObjectNotFoundError) as exc:
            log.info("media_rejected", media_id=str(media_id), reason=str(exc))
            media.status = MediaStatus.REJECTED
            await ctx.storage.delete(media.storage_key)
            return

        media.status = MediaStatus.READY
        # The original may carry EXIF/GPS data: only the re-encoded files are kept.
        await ctx.storage.delete(media.storage_key)


async def _write_poster(storage: Storage, media: Media, result: ProcessedImage) -> dict[str, Any]:
    variants: dict[str, Any] = {}
    for variant in result.variants:
        key = variant_key(media.owner_id, media.id, variant.name)
        await storage.write(key, variant.data, content_type="image/webp")
        variants[variant.name] = {"key": key, "w": variant.width, "h": variant.height}
    media.blurhash = result.blurhash
    return variants


async def _process_image(storage: Storage, media: Media) -> None:
    original = await storage.read(media.storage_key)
    result = await asyncio.to_thread(process_image, original)
    media.variants = await _write_poster(storage, media, result)
    media.width, media.height = result.width, result.height
    media.mime_type = result.mime_type


async def _process_video(storage: Storage, media: Media) -> None:
    with tempfile.TemporaryDirectory(prefix="crispai-video-") as tmp:
        workdir = Path(tmp)
        source = workdir / "source"
        await storage.download(media.storage_key, source)
        result = await asyncio.to_thread(process_video, source, workdir)
        variants = await _write_poster(storage, media, result.poster)
        key = video_key(media.owner_id, media.id)
        data = await asyncio.to_thread(result.path.read_bytes)
        await storage.write(key, data, content_type="video/mp4")
    variants["video"] = {"key": key, "w": result.width, "h": result.height}
    media.variants = variants
    media.width, media.height = result.width, result.height
    media.duration_ms = result.duration_ms
    media.mime_type = "video/mp4"
    media.bytes = len(data)
