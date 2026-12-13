import uuid
from dataclasses import dataclass
from datetime import timedelta

from sqlalchemy.ext.asyncio import AsyncSession

from app.core.auth_deps import CurrentUser
from app.core.clock import now
from app.core.config import Settings
from app.core.errors import (
    ConflictError,
    FieldError,
    NotFoundError,
    PayloadTooLargeError,
    ValidationFailedError,
)
from app.core.ids import new_id
from app.modules.jobs.outbox import enqueue
from app.modules.media.models import Media, MediaKind, MediaStatus
from app.modules.media.schemas import (
    VIDEO_TYPES,
    MediaOut,
    UploadInstructions,
    UploadRequest,
    UploadTicket,
)
from app.modules.media.storage import Storage
from app.modules.media.urls import media_urls

PROCESS_MEDIA = "media.process"


def original_key(owner_id: uuid.UUID, media_id: uuid.UUID) -> str:
    return f"u/{owner_id}/{media_id}/original"


def variant_key(owner_id: uuid.UUID, media_id: uuid.UUID, name: str) -> str:
    return f"u/{owner_id}/{media_id}/{name}.webp"


def video_key(owner_id: uuid.UUID, media_id: uuid.UUID) -> str:
    return f"u/{owner_id}/{media_id}/video.mp4"


def max_bytes(settings: Settings, kind: MediaKind) -> int:
    if kind is MediaKind.VIDEO:
        return settings.media_max_video_bytes
    return settings.media_max_upload_bytes


def to_out(settings: Settings, media: Media) -> MediaOut:
    urls = media_urls(settings, media)
    return MediaOut(
        id=media.id,
        kind=media.kind,
        status=media.status,
        width=media.width,
        height=media.height,
        blurhash=media.blurhash,
        alt_text=media.alt_text,
        urls=urls,
        duration_ms=media.duration_ms,
    )


@dataclass
class MediaService:
    session: AsyncSession
    settings: Settings
    storage: Storage

    async def create_upload(self, viewer: CurrentUser, body: UploadRequest) -> UploadTicket:
        kind = MediaKind.VIDEO if body.content_type in VIDEO_TYPES else MediaKind.IMAGE
        limit = max_bytes(self.settings, kind)
        if body.size > limit:
            noun = "Videos" if kind is MediaKind.VIDEO else "Images"
            raise PayloadTooLargeError(
                f"{noun} can be at most {limit // (1024 * 1024)} MB.", code="file_too_large"
            )
        media_id = new_id()
        key = original_key(viewer.id, media_id)
        ttl = self.settings.media_upload_url_ttl_seconds
        target = self.storage.upload_target(
            key, content_type=body.content_type, size=body.size, expires_in=ttl
        )
        async with self.session.begin():
            self.session.add(
                Media(
                    id=media_id,
                    owner_id=viewer.id,
                    kind=kind,
                    storage_key=key,
                    mime_type=body.content_type,
                    bytes=body.size,
                    alt_text=body.alt_text,
                    status=MediaStatus.PENDING,
                )
            )
        return UploadTicket(
            media_id=media_id,
            upload=UploadInstructions(
                method="PUT",
                url=target.url,
                headers=target.headers,
                expires_at=now() + timedelta(seconds=ttl),
            ),
        )

    async def complete(self, viewer: CurrentUser, media_id: uuid.UUID) -> MediaOut:
        async with self.session.begin():
            media = await self._owned(viewer, media_id, lock=True)
            if media.status is not MediaStatus.PENDING:
                raise ConflictError("This upload was already completed.", code="already_completed")
            size = await self.storage.size(media.storage_key)
            if size is None:
                raise ValidationFailedError(
                    "Upload the file before completing.",
                    errors=[
                        FieldError(
                            loc=["path", "media_id"],
                            code="upload_missing",
                            message="No file was uploaded.",
                        )
                    ],
                )
            if size > max_bytes(self.settings, media.kind):
                raise PayloadTooLargeError(code="file_too_large")
            media.bytes = size
            media.status = MediaStatus.PROCESSING
            enqueue(self.session, PROCESS_MEDIA, {"media_id": str(media.id)})
            return to_out(self.settings, media)

    async def get(self, viewer: CurrentUser, media_id: uuid.UUID) -> MediaOut:
        return to_out(self.settings, await self._owned(viewer, media_id))

    async def _owned(
        self, viewer: CurrentUser, media_id: uuid.UUID, *, lock: bool = False
    ) -> Media:
        media = await self.session.get(Media, media_id, with_for_update=lock)
        if media is None or media.owner_id != viewer.id:
            raise NotFoundError("Media not found.")
        return media
