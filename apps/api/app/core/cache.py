"""A small read-through cache on Valkey for responses that many anonymous visitors share.

Only data that is the same for every signed-out visitor goes here (a public recipe page, the
first pages of the public feeds). Everything fails open: if Valkey is down or full, the caller
reads the database as if there were no cache.

Memory stays bounded by Valkey itself (`maxmemory` with `allkeys-lru` in production), and every
key has a TTL, so nothing piles up.
"""

import hashlib
from dataclasses import dataclass
from typing import Final

from pydantic import BaseModel
from redis.asyncio import Redis
from redis.exceptions import RedisError

from app.core.logging import get_logger

log = get_logger(__name__)

PREFIX: Final = "rc"
# Bumped on any change that can add or remove a recipe from a public list.
LISTS_GENERATION_KEY: Final = f"{PREFIX}:gen:lists"


def schema_fingerprint(*models: type[BaseModel]) -> str:
    """Short hash of the response schemas, so a deploy that changes their shape starts afresh
    instead of reading entries written by the previous version."""
    digest = hashlib.sha256()
    for model in models:
        digest.update(repr(model.model_json_schema()).encode())
    return digest.hexdigest()[:10]


@dataclass(slots=True)
class ResponseCache:
    redis: Redis | None
    ttl_seconds: int

    @property
    def enabled(self) -> bool:
        return self._client() is not None

    def _client(self) -> Redis | None:
        return self.redis if self.ttl_seconds > 0 else None

    async def get(self, key: str) -> bytes | None:
        if (redis := self._client()) is None:
            return None
        try:
            value = await redis.get(key)
        except RedisError as exc:
            log.warning("response_cache_unavailable", error=type(exc).__name__)
            return None
        return value if isinstance(value, bytes) else None

    async def set(self, key: str, value: bytes, *, ttl_seconds: int | None = None) -> None:
        if (redis := self._client()) is None:
            return
        try:
            await redis.set(key, value, ex=ttl_seconds or self.ttl_seconds)
        except RedisError as exc:
            log.warning("response_cache_unavailable", error=type(exc).__name__)

    async def delete(self, *keys: str) -> None:
        if (redis := self._client()) is None or not keys:
            return
        try:
            await redis.delete(*keys)
        except RedisError as exc:
            log.warning("response_cache_unavailable", error=type(exc).__name__)

    async def lists_generation(self) -> int | None:
        """The current generation of the public lists, or None when the cache can't be used."""
        if (redis := self._client()) is None:
            return None
        try:
            value = await redis.get(LISTS_GENERATION_KEY)
        except RedisError as exc:
            log.warning("response_cache_unavailable", error=type(exc).__name__)
            return None
        return int(value) if value else 0

    async def bump_lists(self) -> None:
        """Make every cached public list stale at once (old entries expire on their own)."""
        if (redis := self._client()) is None:
            return
        try:
            await redis.incr(LISTS_GENERATION_KEY)
        except RedisError as exc:
            log.warning("response_cache_unavailable", error=type(exc).__name__)


def disabled_cache() -> ResponseCache:
    return ResponseCache(redis=None, ttl_seconds=0)
