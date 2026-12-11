"""Public photo and video links when media lives in a private S3/R2 bucket.

Media URLs stay on the site's own origin (MEDIA_PUBLIC_BASE_URL = <site>/media), so no custom
domain or public bucket is needed. Each request is answered with a redirect to a short-lived
signed link, and the browser keeps that redirect for a day. Only finished image sizes and
re-encoded step videos are served: original uploads stay private.
"""

import os
import re

from fastapi import APIRouter, HTTPException, Response
from fastapi.responses import RedirectResponse
from fastapi.staticfiles import StaticFiles
from starlette.types import Scope

from app.modules.media.storage import S3Storage

# u/<owner id>/<media id>/<size>.webp or video.mp4, as written by the media worker
# (service.variant_key and service.video_key).
_UUID = r"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}"
VARIANT_KEY = re.compile(rf"u/{_UUID}/{_UUID}/((thumb|md|lg)\.webp|video\.mp4)")

# A photo size or clip never changes once written (a new photo gets a new media id), so browsers
# and the app may keep it for a year without asking again.
IMMUTABLE = "public, max-age=31536000, immutable"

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


class MediaFiles(StaticFiles):
    """Local media (development, and staging until R2 is on), with long-lived cache headers on
    finished photo sizes and clips. Anything else under /media gets none."""

    def file_response(
        self,
        full_path: str | os.PathLike[str],
        stat_result: os.stat_result,
        scope: Scope,
        status_code: int = 200,
    ) -> Response:
        response = super().file_response(full_path, stat_result, scope, status_code)
        key = scope["path"].removeprefix(scope.get("root_path", "")).lstrip("/")
        if VARIANT_KEY.fullmatch(key):
            response.headers["Cache-Control"] = IMMUTABLE
        return response
