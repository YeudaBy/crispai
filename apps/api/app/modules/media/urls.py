"""Public URLs for media variants (served by the CDN in deployed environments)."""

from app.core.config import Settings
from app.modules.media.models import Media, MediaStatus

DEFAULT_VARIANT = "lg"


def media_url(settings: Settings, media: Media, variant: str = DEFAULT_VARIANT) -> str | None:
    if media.status is not MediaStatus.READY:
        return None
    entry = media.variants.get(variant) or media.variants.get("original")
    if not entry:
        return None
    return f"{settings.media_public_base_url.rstrip('/')}/{entry['key']}"


def media_urls(settings: Settings, media: Media) -> dict[str, str]:
    """Every ready variant's URL by name (thumb, md, lg, and video for a clip)."""
    return {
        name: url
        for name in media.variants
        if (url := media_url(settings, media, name)) is not None
    }


def video_url(settings: Settings, media: Media) -> str | None:
    """The re-encoded clip, for video media that is ready."""
    return media_url(settings, media, "video") if "video" in media.variants else None
