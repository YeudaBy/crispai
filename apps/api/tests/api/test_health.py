from httpx import ASGITransport, AsyncClient
from pydantic import RedisDsn

from app.main import create_app
from tests.conftest import make_settings


async def test_liveness_returns_ok(client: AsyncClient) -> None:
    response = await client.get("/healthz")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


async def test_readiness_reports_each_dependency(client: AsyncClient) -> None:
    response = await client.get("/readyz")
    assert response.status_code == 200
    assert response.json() == {"status": "ok", "checks": {"database": "ok", "cache": "ok"}}


async def test_readiness_is_503_when_a_dependency_is_down() -> None:
    app = create_app(make_settings(redis_url=RedisDsn("redis://127.0.0.1:1/0")))
    async with (
        app.router.lifespan_context(app),
        AsyncClient(transport=ASGITransport(app=app), base_url="http://testserver") as client,
    ):
        response = await client.get("/readyz")
    assert response.status_code == 503
    assert response.json() == {"status": "fail", "checks": {"database": "ok", "cache": "fail"}}
