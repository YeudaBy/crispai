"""Dependency probes for readiness. Each probe has a short timeout and never raises."""

import asyncio
from collections.abc import Awaitable

from redis.asyncio import Redis
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncEngine

from app.core.logging import get_logger
from app.modules.health.schemas import CheckStatus, Readiness

PROBE_TIMEOUT_SECONDS = 2.0

log = get_logger(__name__)


async def _probe_database(engine: AsyncEngine) -> CheckStatus:
    async with engine.connect() as conn:
        await conn.execute(text("SELECT 1"))
    return CheckStatus.OK


async def _probe_cache(redis: Redis) -> CheckStatus:
    await redis.ping()
    return CheckStatus.OK


async def _guarded(name: str, probe: Awaitable[CheckStatus]) -> CheckStatus:
    try:
        return await asyncio.wait_for(probe, timeout=PROBE_TIMEOUT_SECONDS)
    except Exception as exc:  # a failing probe must never crash readiness
        log.warning("readiness_probe_failed", probe=name, error=type(exc).__name__)
        return CheckStatus.FAIL


async def check_readiness(engine: AsyncEngine, redis: Redis) -> Readiness:
    names = ("database", "cache")
    results = await asyncio.gather(
        _guarded("database", _probe_database(engine)),
        _guarded("cache", _probe_cache(redis)),
    )
    checks = dict(zip(names, results, strict=True))
    overall = CheckStatus.OK if all(r is CheckStatus.OK for r in results) else CheckStatus.FAIL
    return Readiness(status=overall, checks=checks)
