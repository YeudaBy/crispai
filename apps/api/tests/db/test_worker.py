from typing import Any

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.core.config import Settings
from app.modules.emails.sender import MemoryEmailSender
from app.modules.jobs.models import OutboxMessage
from app.modules.jobs.outbox import HANDLERS, JobContext, enqueue, job
from app.modules.jobs.worker import run_once
from app.modules.media.storage import build_storage

calls: list[dict[str, Any]] = []


@job("test.flaky")
async def flaky(ctx: JobContext, payload: dict[str, Any]) -> None:
    calls.append(payload)
    if payload.get("fail"):
        raise RuntimeError("boom")


async def test_jobs_run_once_and_failures_back_off(
    settings: Settings,
    test_sessionmaker: async_sessionmaker[AsyncSession],
    db: AsyncSession,
) -> None:
    calls.clear()
    ctx = JobContext(settings, test_sessionmaker, MemoryEmailSender(), build_storage(settings))
    enqueue(db, "test.flaky", {"n": 1})
    enqueue(db, "test.flaky", {"n": 2, "fail": True})
    enqueue(db, "missing.handler", {})
    await db.commit()

    assert await run_once(ctx) == 3
    assert [c["n"] for c in calls] == [1, 2]

    rows = {m.payload.get("n"): m for m in (await db.execute(select(OutboxMessage))).scalars()}
    await db.refresh(rows[1])
    await db.refresh(rows[2])
    assert rows[1].processed_at is not None
    assert rows[2].processed_at is None
    assert rows[2].attempts == 1
    assert rows[2].last_error == "RuntimeError: boom"
    assert rows[2].available_at > rows[2].created_at  # backed off

    assert await run_once(ctx) == 0  # nothing due until the backoff passes
    assert "test.flaky" in HANDLERS
