"""Fixed-window rate limiting on Valkey/Redis. Fails open if the cache is unavailable."""

import hashlib
import time
from collections.abc import Awaitable, Callable
from dataclasses import dataclass
from enum import StrEnum

from fastapi import Depends, Request, Response
from redis.asyncio import Redis
from redis.exceptions import RedisError

from app.core.errors import RateLimitedError
from app.core.logging import get_logger

log = get_logger(__name__)


class KeyBy(StrEnum):
    IP = "ip"
    BODY_EMAIL = "email"  # per targeted account, e.g. login attempts for one email


@dataclass(frozen=True, slots=True)
class Limit:
    name: str
    limit: int
    window_seconds: int


AUTH_PER_IP = Limit("auth_ip", 10, 60)
AUTH_PER_ACCOUNT = Limit("auth_account", 5, 60)


def client_ip(request: Request) -> str:
    return request.client.host if request.client else "unknown"


async def hit(redis: Redis, limit: Limit, subject: str) -> tuple[bool, int, int]:
    """Count one hit. Returns (allowed, remaining, seconds_until_reset)."""
    window = int(time.time()) // limit.window_seconds
    digest = hashlib.sha256(subject.encode()).hexdigest()[:32]
    key = f"rl:{limit.name}:{window}:{digest}"
    async with redis.pipeline(transaction=True) as pipe:
        pipe.incr(key)
        pipe.expire(key, limit.window_seconds, nx=True)
        count, _ = await pipe.execute()
    reset = limit.window_seconds - int(time.time()) % limit.window_seconds
    return count <= limit.limit, max(limit.limit - int(count), 0), reset


async def enforce(request: Request, response: Response | None, limit: Limit, subject: str) -> None:
    if not request.app.state.settings.rate_limit_enabled:
        return
    try:
        allowed, remaining, reset = await hit(request.app.state.redis, limit, subject)
    except RedisError as exc:
        log.warning("rate_limit_unavailable", error=type(exc).__name__)
        return
    headers = {
        "RateLimit-Limit": str(limit.limit),
        "RateLimit-Remaining": str(remaining),
        "RateLimit-Reset": str(reset),
    }
    if not allowed:
        raise RateLimitedError(
            "Too many attempts. Try again later.", headers={**headers, "Retry-After": str(reset)}
        )
    if response is not None:
        response.headers.update(headers)


def rate_limit(limit: Limit) -> Callable[..., Awaitable[None]]:
    """Dependency: limit by client IP."""

    async def dependency(request: Request, response: Response) -> None:
        await enforce(request, response, limit, client_ip(request))

    return dependency


def RateLimited(limit: Limit) -> object:  # noqa: N802 - reads like a marker in route signatures
    return Depends(rate_limit(limit))
