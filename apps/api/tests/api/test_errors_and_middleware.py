import logging
from collections.abc import AsyncIterator

import pytest
from fastapi import FastAPI
from httpx import AsyncClient
from pydantic import BaseModel, Field

from app.core.auth_deps import Public
from app.core.errors import ConflictError, NotFoundError
from app.core.middleware import CLIENT_HEADER, REQUEST_ID_HEADER, parse_client

PROBLEM = "application/problem+json"


class _Payload(BaseModel):
    title: str = Field(min_length=3)
    servings: int = Field(gt=0)


@pytest.fixture
def app(app: FastAPI) -> FastAPI:
    """Extends the real app with routes that exercise error paths."""

    @app.post("/_test/validate", dependencies=[Public])
    async def validate(payload: _Payload) -> _Payload:
        return payload

    @app.get("/_test/not-found", dependencies=[Public])
    async def not_found() -> None:
        raise NotFoundError("Recipe not found.")

    @app.get("/_test/conflict", dependencies=[Public])
    async def conflict() -> None:
        raise ConflictError(extra={"current_version": 7})

    @app.get("/_test/boom", dependencies=[Public])
    async def boom() -> None:
        raise RuntimeError("secret internal detail")

    return app


def _assert_problem(response_json: dict[str, object], *, status: int, code: str) -> None:
    assert response_json["status"] == status
    assert response_json["code"] == code
    assert response_json["type"] == f"https://crispai.app/problems/{code.replace('_', '-')}"
    assert isinstance(response_json["request_id"], str)


async def test_unknown_route_is_problem_404(client: AsyncClient) -> None:
    response = await client.get("/v1/does-not-exist")
    assert response.status_code == 404
    assert response.headers["content-type"] == PROBLEM
    body = response.json()
    _assert_problem(body, status=404, code="not_found")
    assert body["instance"] == "/v1/does-not-exist"


async def test_method_not_allowed_is_problem_405(client: AsyncClient) -> None:
    response = await client.post("/healthz")
    assert response.status_code == 405
    _assert_problem(response.json(), status=405, code="method_not_allowed")


async def test_validation_error_lists_field_errors(client: AsyncClient) -> None:
    response = await client.post("/_test/validate", json={"title": "ab", "servings": 0})
    assert response.status_code == 422
    assert response.headers["content-type"] == PROBLEM
    body = response.json()
    _assert_problem(body, status=422, code="validation_error")
    assert body["detail"] == "2 fields are invalid."
    errors = {tuple(e["loc"]): e for e in body["errors"]}
    assert errors[("body", "title")]["code"] == "string_too_short"
    assert errors[("body", "title")]["ctx"] == {"min_length": 3}
    assert errors[("body", "servings")]["code"] == "greater_than"


async def test_app_error_maps_to_problem(client: AsyncClient) -> None:
    response = await client.get("/_test/not-found")
    assert response.status_code == 404
    body = response.json()
    _assert_problem(body, status=404, code="not_found")
    assert body["detail"] == "Recipe not found."


async def test_app_error_extra_fields_are_included(client: AsyncClient) -> None:
    response = await client.get("/_test/conflict")
    assert response.status_code == 409
    assert response.json()["current_version"] == 7


async def test_unhandled_error_is_generic_500_without_leaking(client: AsyncClient) -> None:
    response = await client.get("/_test/boom")
    assert response.status_code == 500
    body = response.json()
    _assert_problem(body, status=500, code="internal_error")
    assert "secret" not in response.text
    assert response.headers[REQUEST_ID_HEADER] == body["request_id"]


async def test_request_id_is_generated_and_echoed(client: AsyncClient) -> None:
    response = await client.get("/healthz")
    generated = response.headers[REQUEST_ID_HEADER]
    assert len(generated) == 32

    response = await client.get("/healthz", headers={REQUEST_ID_HEADER: "client-trace-12345"})
    assert response.headers[REQUEST_ID_HEADER] == "client-trace-12345"


async def test_invalid_incoming_request_id_is_replaced(client: AsyncClient) -> None:
    response = await client.get("/healthz", headers={REQUEST_ID_HEADER: "bad id\nwith newline"})
    assert response.headers[REQUEST_ID_HEADER] != "bad id\nwith newline"
    assert len(response.headers[REQUEST_ID_HEADER]) == 32


async def test_request_id_appears_in_problem_body(client: AsyncClient) -> None:
    response = await client.get("/nope", headers={REQUEST_ID_HEADER: "trace-abcdefgh"})
    assert response.json()["request_id"] == "trace-abcdefgh"


async def test_security_headers_are_set(client: AsyncClient) -> None:
    response = await client.get("/healthz")
    assert response.headers["x-content-type-options"] == "nosniff"
    assert response.headers["x-frame-options"] == "DENY"
    assert response.headers["referrer-policy"] == "strict-origin-when-cross-origin"
    assert "strict-transport-security" not in response.headers  # only in production


async def test_oversized_body_with_content_length_is_413(client: AsyncClient) -> None:
    response = await client.post("/_test/validate", content=b"x" * 2_000_000)
    assert response.status_code == 413
    _assert_problem(response.json(), status=413, code="payload_too_large")


async def test_oversized_chunked_body_is_413(client: AsyncClient) -> None:
    async def chunks() -> AsyncIterator[bytes]:
        for _ in range(40):
            yield b"x" * 65_536

    response = await client.post("/_test/validate", content=chunks())
    assert response.status_code == 413
    assert response.headers["content-type"] == PROBLEM
    _assert_problem(response.json(), status=413, code="payload_too_large")
    assert response.headers[REQUEST_ID_HEADER] == response.json()["request_id"]


async def test_body_under_limit_is_accepted(client: AsyncClient) -> None:
    response = await client.post("/_test/validate", json={"title": "Shakshuka", "servings": 4})
    assert response.status_code == 200
    assert response.json() == {"title": "Shakshuka", "servings": 4}


async def test_cors_preflight_allows_configured_origin(client: AsyncClient) -> None:
    response = await client.options(
        "/healthz",
        headers={"Origin": "http://localhost:3000", "Access-Control-Request-Method": "GET"},
    )
    assert response.status_code == 200
    assert response.headers["access-control-allow-origin"] == "http://localhost:3000"


async def test_cors_rejects_unknown_origin(client: AsyncClient) -> None:
    response = await client.get("/healthz", headers={"Origin": "https://evil.example"})
    assert "access-control-allow-origin" not in response.headers


@pytest.mark.parametrize(
    ("header", "expected"),
    [
        ("android/0.1.14+14", ("android", "0.1.14")),
        ("android/0.1.14", ("android", "0.1.14")),
        ("ios/1.2.3", ("ios", "1.2.3")),
        ("android/dev", ("android", "dev")),
        (None, ("other", "")),
        ("", ("other", "")),
        ("android/0.1.14; rm -rf", ("other", "")),
        ("windows/1.0.0", ("other", "")),
        ("android/" + "1" * 40, ("other", "")),
        ("android/0.1.14\n", ("other", "")),
    ],
)
def test_parse_client(header: str | None, expected: tuple[str, str]) -> None:
    assert parse_client(header) == expected


def test_older_android_builds_are_known_by_their_dart_user_agent() -> None:
    assert parse_client(None, "Dart/3.10 (dart:io)") == ("android", "")
    assert parse_client("android/0.1.20", "Dart/3.10 (dart:io)") == ("android", "0.1.20")
    assert parse_client(None, "Mozilla/5.0 (Linux; Android 15)") == ("other", "")


async def test_access_log_names_the_client_and_version(
    client: AsyncClient, caplog: pytest.LogCaptureFixture
) -> None:
    caplog.set_level(logging.INFO)
    await client.get("/v1/nope", headers={CLIENT_HEADER: "android/0.1.14+14"})
    requests = [
        r.msg for r in caplog.records if isinstance(r.msg, dict) and r.msg.get("event") == "request"
    ]
    assert requests[-1]["client"] == "android"
    assert requests[-1]["app_version"] == "0.1.14"
