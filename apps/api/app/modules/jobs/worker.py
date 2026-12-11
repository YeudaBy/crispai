"""Outbox worker: claims due jobs with `FOR UPDATE SKIP LOCKED` (safe with many workers),
runs their handler, and retries failures with exponential backoff."""

import asyncio
import contextlib
import signal
from datetime import timedelta

from sqlalchemy import select

from app.core.clock import now
from app.core.logging import get_logger
from app.modules.jobs.models import OutboxMessage
from app.modules.jobs.outbox import HANDLERS, JobContext
from app.modules.users.retention import run_housekeeping

MAX_ATTEMPTS = 8
BATCH_SIZE = 20
POLL_INTERVAL_SECONDS = 1.0
HOUSEKEEPING_INTERVAL = timedelta(hours=1)

log = get_logger(__name__)


def _backoff(attempts: int) -> timedelta:
    return timedelta(seconds=min(2**attempts * 5, 3600))


async def run_once(ctx: JobContext, *, batch_size: int = BATCH_SIZE) -> int:
    """Process one batch of due jobs. Returns how many were attempted."""
    async with ctx.sessionmaker() as session, session.begin():
        rows = (
            await session.execute(
                select(OutboxMessage)
                .where(
                    OutboxMessage.processed_at.is_(None),
                    OutboxMessage.available_at <= now(),
                    OutboxMessage.attempts < MAX_ATTEMPTS,
                )
                .order_by(OutboxMessage.available_at)
                .limit(batch_size)
                .with_for_update(skip_locked=True)
            )
        ).scalars()
        messages = list(rows)
        for message in messages:
            handler = HANDLERS.get(message.task)
            message.attempts += 1
            if handler is None:
                message.last_error = f"no handler for {message.task!r}"
                message.available_at = now() + _backoff(message.attempts)
                log.error("job_unknown", task=message.task, job_id=str(message.id))
                continue
            try:
                await handler(ctx, message.payload)
            except Exception as exc:  # a failing job must not stop the batch
                message.last_error = f"{type(exc).__name__}: {exc}"[:2000]
                message.available_at = now() + _backoff(message.attempts)
                log.warning(
                    "job_failed",
                    task=message.task,
                    job_id=str(message.id),
                    attempts=message.attempts,
                )
            else:
                message.processed_at = now()
                message.last_error = None
                log.info("job_done", task=message.task, job_id=str(message.id))
    return len(messages)


async def run_forever(ctx: JobContext) -> None:
    stop = asyncio.Event()
    loop = asyncio.get_running_loop()
    for sig in (signal.SIGINT, signal.SIGTERM):
        with contextlib.suppress(NotImplementedError):
            loop.add_signal_handler(sig, stop.set)
    log.info("worker_started", handlers=sorted(HANDLERS))
    next_housekeeping = now()
    while not stop.is_set():
        if now() >= next_housekeeping:
            next_housekeeping = now() + HOUSEKEEPING_INTERVAL
            try:
                await run_housekeeping(ctx.sessionmaker, ctx.storage)
            except Exception as exc:  # retention must never stop the job queue
                log.error("housekeeping_failed", error=type(exc).__name__)
        processed = await run_once(ctx)
        if processed == 0:
            with contextlib.suppress(TimeoutError):
                await asyncio.wait_for(stop.wait(), timeout=POLL_INTERVAL_SECONDS)
    log.info("worker_stopped")
