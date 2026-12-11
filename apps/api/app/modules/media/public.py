"""Public photo and video links when media lives in a private S3/R2 bucket.

Media URLs stay on the site's own origin (MEDIA_PUBLIC_BASE_URL = <site>/media), so no custom
domain or public bucket is needed. Each request is answered with a redirect to a short-lived
signed link, and the browser keeps that redirect for a day. Only finished image sizes and
re-encoded step videos are served: original uploads stay private.
"""

import re

from fastapi import APIRouter, HTTPException, Response
from fastapi.responses import RedirectResponse

from app.modules.media.storage import S3Storage

# u/<owner id>/<media id>/<size>.webp or video.mp4, as written by the media worker
# (service.variant_key and service.video_key).
_UUID = r"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}"
VARIANT_KEY = re.compile(rf"u/{_UUID}/{_UUID}/((thumb|md|lg)\.webp|video\.mp4)")

# A signed link lives for SigV4's maximum, 7 days, so a redirect cached for a day never points
# at an expired link.
SIGNED_LINK_SECONDS = 7 * 24 * 3600
REDIRECT_CACHE_SECONDS = 24 * 3600


def build_media_redirect_router(storage: S3Storage) -> APIRouter:
    router = APIRouter()

    @router.get("/media/{key:path}", include_in_schema=False)
    async def media_redirect(key: str) -> Response:
        if not VARIANT_KEY.fullmatch(key):
            raise HTTPException(status_code=404)
        return RedirectResponse(
            storage.download_url(key, expires_in=SIGNED_LINK_SECONDS),
            status_code=302,
            headers={"Cache-Control": f"public, max-age={REDIRECT_CACHE_SECONDS}"},
        )

    return router
