"""Prometheus metrics for infra/monitoring: media storage (backend, objects, bytes) and media
items by status.

Served at /metrics on the API's own port. Caddy sends only /v1, /media, /healthz and /readyz to
the API (infra/deploy/Caddyfile), so Prometheus reaches this path over the compose network and
the internet does not.

Counting what is in the bucket means listing all of it, so the count is refreshed at most every
REFRESH_SECONDS, in the background, and every scrape in between reads the last result.
"""

import asyncio
import time
from dataclasses import dataclass
from typing import Final, Protocol

from fastapi import APIRouter, Request, Response
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.core.auth_deps import Public
from app.core.logging import get_logger
from app.modules.media.models import Media, MediaStatus
from app.modules.media.storage import S3Storage, StorageStats

log = get_logger(__name__)

# R2 bills Class A operations; at one listing call per 1,000 objects this stays far inside
# the free monthly allowance.
REFRESH_SECONDS: Final = 15 * 60
# How long a scrape waits for a listing that is under way before answering with the last one.
WAIT_SECONDS: Final = 5.0
CONTENT_TYPE: Final = "text/plain; version=0.0.4; charset=utf-8"


@dataclass(slots=True)
class _Listing:
    stats: StorageStats | None = None
    ok: bool | None = None
    finished_at: float = 0.0
    duration: float = 0.0


class CountableStorage(Protocol):
    async def stats(self) -> StorageStats: ...


class StorageMetrics:
    """The last listing of the media store, refreshed in the background when it gets old."""

    def __init__(
        self, storage: CountableStorage, *, refresh_seconds: float = REFRESH_SECONDS
    ) -> None:
        self.storage = storage
        self.refresh_seconds = refresh_seconds
        self.last = _Listing()
        self._task: asyncio.Task[None] | None = None

    async def _refresh(self) -> None:
        started = time.monotonic()
        try:
            stats = await self.storage.stats()
        except Exception as exc:
            # Keep the previous count; the success gauge tells Grafana it is stale.
            log.warning("storage_listing_failed", error=type(exc).__name__)
            self.last.ok = False
        else:
            self.last.stats, self.last.ok = stats, True
        self.last.finished_at = time.time()
        self.last.duration = time.monotonic() - started

    async def current(self, *, wait: float = WAIT_SECONDS) -> _Listing:
        stale = time.time() - self.last.finished_at >= self.refresh_seconds
        if stale and (self._task is None or self._task.done()):
            self._task = asyncio.create_task(self._refresh())
        if self._task is not None and not self._task.done():
            await asyncio.wait({self._task}, timeout=wait)
        return self.last

    def close(self) -> None:
        if self._task is not None:
            self._task.cancel()


def _label(value: str) -> str:
    return value.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")


def _gauge(name: str, help_text: str, samples: list[tuple[str, int | float]]) -> list[str]:
    lines = [f"# HELP {name} {help_text}", f"# TYPE {name} gauge"]
    # str(), not a float format: byte totals must keep every digit.
    lines += [f"{name}{labels} {value}" for labels, value in samples]
    return lines


async def _media_by_status(sessionmaker: async_sessionmaker[AsyncSession]) -> dict[str, int]:
    counts = dict.fromkeys((s.value for s in MediaStatus), 0)
    async with sessionmaker() as session:
        rows = await session.execute(select(Media.status, func.count()).group_by(Media.status))
        for status, count in rows.all():
            counts[MediaStatus(status).value] = int(count)
    return counts


async def render_metrics(
    metrics: StorageMetrics, sessionmaker: async_sessionmaker[AsyncSession]
) -> str:
    storage = metrics.storage
    backend, bucket = ("s3", storage.bucket) if isinstance(storage, S3Storage) else ("local", "")
    listing = await metrics.current()

    lines = _gauge(
        "crispi_storage_info",
        "Media storage in use: backend (s3 or local) and bucket.",
        [(f'{{backend="{backend}",bucket="{_label(bucket)}"}}', 1)],
    )
    if listing.stats is not None:
        lines += _gauge(
            "crispi_storage_objects",
            "Objects in media storage at the last listing (every size of every photo).",
            [("", listing.stats.objects)],
        )
        lines += _gauge(
            "crispi_storage_bytes",
            "Total size of media storage at the last listing, in bytes.",
            [("", listing.stats.bytes)],
        )
    if listing.ok is not None:
        lines += _gauge(
            "crispi_storage_listing_success",
            "1 if the last listing of media storage worked, 0 if it failed.",
            [("", 1 if listing.ok else 0)],
        )
        lines += _gauge(
            "crispi_storage_listing_timestamp_seconds",
            "When the last listing of media storage finished (Unix time).",
            [("", round(listing.finished_at))],
        )
        lines += _gauge(
            "crispi_storage_listing_duration_seconds",
            "How long the last listing of media storage took.",
            [("", round(listing.duration, 3))],
        )
    try:
        by_status = await _media_by_status(sessionmaker)
    except Exception as exc:
        log.warning("media_metrics_failed", error=type(exc).__name__)
    else:
        lines += _gauge(
            "crispi_media_items",
            "Uploaded photos and videos by processing status.",
            [(f'{{status="{status}"}}', count) for status, count in by_status.items()],
        )
    return "\n".join(lines) + "\n"


router = APIRouter(tags=["ops"], dependencies=[Public])


@router.get(
    "/metrics",
    operation_id="ops_metrics",
    summary="Prometheus metrics",
    include_in_schema=False,
)
async def prometheus_metrics(request: Request) -> Response:
    body = await render_metrics(request.app.state.storage_metrics, request.app.state.sessionmaker)
    return Response(body, media_type=CONTENT_TYPE)
