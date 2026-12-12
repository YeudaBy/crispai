"""Background worker entrypoint: `python -m app.worker`."""

import asyncio

from app.core.config import get_settings
from app.core.logging import configure_logging
from app.db.session import create_engine, create_sessionmaker
from app.modules.emails import jobs as _email_jobs  # noqa: F401 - registers handlers
from app.modules.emails.sender import SmtpEmailSender
from app.modules.jobs.outbox import JobContext
from app.modules.jobs.worker import run_forever
from app.modules.media import jobs as _media_jobs  # noqa: F401 - registers handlers
from app.modules.media.storage import build_storage
from app.modules.notifications import jobs as _notification_jobs  # noqa: F401 - registers handlers


async def main() -> None:
    settings = get_settings()
    configure_logging(settings)
    engine = create_engine(settings)
    ctx = JobContext(
        settings=settings,
        sessionmaker=create_sessionmaker(engine),
        email_sender=SmtpEmailSender(settings),
        storage=build_storage(settings),
    )
    try:
        await run_forever(ctx)
    finally:
        await engine.dispose()


if __name__ == "__main__":
    asyncio.run(main())
