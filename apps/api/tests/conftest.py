import asyncio
import os
from collections.abc import AsyncIterator, Awaitable, Callable
from pathlib import Path

import pytest
from alembic import command
from alembic.config import Config
from fastapi import FastAPI
from httpx import ASGITransport, AsyncClient
from pydantic import PostgresDsn, RedisDsn
from redis.asyncio import Redis
from sqlalchemy.ext.asyncio import (
    AsyncConnection,
    AsyncEngine,
    AsyncSession,
    async_sessionmaker,
    create_async_engine,
)

from app.core.config import Environment, Settings
from app.main import create_app
from app.modules.emails import jobs as _email_jobs  # noqa: F401 - registers handlers
from app.modules.emails.sender import MemoryEmailSender
from app.modules.jobs.outbox import JobContext
from app.modules.jobs.worker import run_once
from app.modules.media import jobs as _media_jobs  # noqa: F401 - registers handlers
from app.modules.media.storage import build_storage
from app.modules.notifications import jobs as _notification_jobs  # noqa: F401 - registers handlers
from app.modules.taxonomy.reference_data import sync_reference_data

RunJobs = Callable[[], Awaitable[int]]

API_ROOT = Path(__file__).resolve().parents[1]

TEST_DATABASE_URL = os.environ.get(
    "TEST_DATABASE_URL", "postgresql+asyncpg://crispai:crispai@localhost:5432/crispai_test"
)
TEST_REDIS_URL = os.environ.get("TEST_REDIS_URL", "redis://localhost:6379/15")


def make_settings(**overrides: object) -> Settings:
    values: dict[str, object] = {
        "app_env": Environment.TEST,
        "database_url": PostgresDsn(TEST_DATABASE_URL),
        "redis_url": RedisDsn(TEST_REDIS_URL),
        "database_pool_size": 2,
        "log_level": "WARNING",
        "password_breach_check": False,
        "web_base_url": "https://crispai.test",
        "api_base_url": "http://testserver",
        "media_public_base_url": "http://testserver/media",
    }
    values.update(overrides)
    return Settings.model_validate(values)


def alembic_config(database_url: str) -> Config:
    config = Config(str(API_ROOT / "alembic.ini"))
    config.attributes["database_url"] = database_url
    config.attributes["configure_logger"] = False
    return config


@pytest.fixture(scope="session")
def _migrated_database() -> None:
    """Bring the test database to the latest migration and load reference data once."""
    command.upgrade(alembic_config(TEST_DATABASE_URL), "head")

    async def load_reference_data() -> None:
        engine = create_async_engine(TEST_DATABASE_URL)
        async with async_sessionmaker(engine)() as session, session.begin():
            await sync_reference_data(session)
        await engine.dispose()

    asyncio.run(load_reference_data())


@pytest.fixture(scope="session")
async def engine(_migrated_database: None) -> AsyncIterator[AsyncEngine]:
    engine = create_async_engine(TEST_DATABASE_URL, pool_size=2)
    yield engine
    await engine.dispose()


@pytest.fixture
async def db_connection(engine: AsyncEngine) -> AsyncIterator[AsyncConnection]:
    """One outer transaction per test, rolled back at the end: tests never leak data."""
    async with engine.connect() as connection:
        transaction = await connection.begin()
        try:
            yield connection
        finally:
            await transaction.rollback()


@pytest.fixture
def test_sessionmaker(db_connection: AsyncConnection) -> async_sessionmaker[AsyncSession]:
    # Sessions join the outer transaction; their commits become savepoint releases.
    return async_sessionmaker(
        bind=db_connection,
        expire_on_commit=False,
        autoflush=False,
        join_transaction_mode="create_savepoint",
    )


@pytest.fixture
async def db(test_sessionmaker: async_sessionmaker[AsyncSession]) -> AsyncIterator[AsyncSession]:
    """A session for arranging and asserting data directly in tests."""
    async with test_sessionmaker() as session:
        yield session


@pytest.fixture
async def redis() -> AsyncIterator[Redis]:
    client = Redis.from_url(TEST_REDIS_URL)
    await client.flushdb()
    yield client
    await client.flushdb()
    await client.aclose()


@pytest.fixture
def settings(tmp_path: Path) -> Settings:
    return make_settings(storage_local_path=tmp_path / "media")


@pytest.fixture
def app(settings: Settings) -> FastAPI:
    return create_app(settings)


@pytest.fixture
async def client(
    app: FastAPI,
    test_sessionmaker: async_sessionmaker[AsyncSession],
    redis: Redis,
) -> AsyncIterator[AsyncClient]:
    async with app.router.lifespan_context(app):
        app.state.sessionmaker = test_sessionmaker
        async with AsyncClient(
            transport=ASGITransport(app=app, raise_app_exceptions=False),
            base_url="http://testserver",
        ) as c:
            yield c


@pytest.fixture
def email_sender() -> MemoryEmailSender:
    return MemoryEmailSender()


@pytest.fixture
def run_jobs(
    settings: Settings,
    test_sessionmaker: async_sessionmaker[AsyncSession],
    email_sender: MemoryEmailSender,
) -> RunJobs:
    """Process every due outbox job, as the worker would."""
    ctx = JobContext(
        settings=settings,
        sessionmaker=test_sessionmaker,
        email_sender=email_sender,
        storage=build_storage(settings),
    )

    async def run() -> int:
        total = 0
        while processed := await run_once(ctx):
            total += processed
        return total

    return run
