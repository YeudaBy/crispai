"""Enqueue jobs inside the current transaction, and the registry of job handlers."""

from collections.abc import Awaitable, Callable
from dataclasses import dataclass, field
from datetime import timedelta
from typing import TYPE_CHECKING, Any

from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.core.clock import now
from app.core.config import Settings
from app.modules.jobs.models import OutboxMessage

if TYPE_CHECKING:
    from app.modules.emails.sender import EmailSender
    from app.modules.media.storage import Storage
    from app.modules.notifications.push import PushSender


@dataclass(frozen=True, slots=True)
class JobContext:
    settings: Settings
    sessionmaker: async_sessionmaker[AsyncSession]
    email_sender: "EmailSender"
    storage: "Storage"
    # Built from settings on first use when not given (tests pass one with a fake transport).
    push: "PushSender | None" = field(default=None)


JobHandler = Callable[[JobContext, dict[str, Any]], Awaitable[None]]
HANDLERS: dict[str, JobHandler] = {}


def job(name: str) -> Callable[[JobHandler], JobHandler]:
    """Register an idempotent job handler under a stable name."""

    def register(handler: JobHandler) -> JobHandler:
        if name in HANDLERS:
            raise ValueError(f"duplicate job handler {name!r}")
        HANDLERS[name] = handler
        return handler

    return register


def enqueue(
    session: AsyncSession, task: str, payload: dict[str, Any], *, delay: timedelta | None = None
) -> OutboxMessage:
    """Add a job to the outbox. It is dispatched only if the surrounding transaction commits."""
    message = OutboxMessage(task=task, payload=payload, available_at=now() + (delay or timedelta()))
    session.add(message)
    return message
