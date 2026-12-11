import logging
from dataclasses import dataclass, field

import pytest
from fastapi import FastAPI
from httpx import AsyncClient

from app.modules.auth.models import AuthProvider
from app.modules.auth.oauth import OAuthIdentity, OAuthVerificationError
from tests.helpers import bearer, register


@dataclass
class FakeVerifier:
    provider: AuthProvider
    identities: dict[str, OAuthIdentity] = field(default_factory=dict)

    async def verify(self, id_token: str, *, nonce: str | None) -> OAuthIdentity:
        if id_token not in self.identities:
            raise OAuthVerificationError("bad token")
        return self.identities[id_token]


@pytest.fixture
def google(app: FastAPI) -> FakeVerifier:
    verifier = FakeVerifier(AuthProvider.GOOGLE)
    app.state.oauth_verifiers = {AuthProvider.GOOGLE: verifier}
    return verifier


def _identity(sub: str, email: str | None, verified: bool = True) -> OAuthIdentity:
    return OAuthIdentity(AuthProvider.GOOGLE, sub, email, verified, "Noa Cohen")


TOKEN = "google-id-token-0123456789"


async def test_first_sign_in_creates_verified_account(
    client: AsyncClient, google: FakeVerifier
) -> None:
    google.identities[TOKEN] = _identity("g-1", "noa@example.com")
    first = await client.post("/v1/auth/oauth/google", json={"id_token": TOKEN})
    assert first.status_code == 200, first.text
    body = first.json()
    assert body["is_new_user"] is True
    assert body["user"]["email_verified"] is True
    assert body["user"]["handle"] == "noa_cohen"
    assert body["user"]["sign_in_methods"] == ["google"]

    second = await client.post("/v1/auth/oauth/google", json={"id_token": TOKEN})
    assert second.json()["is_new_user"] is False
    assert second.json()["user"]["id"] == body["user"]["id"]


async def test_links_to_existing_password_account_by_verified_email(
    client: AsyncClient, google: FakeVerifier
) -> None:
    existing = await register(client, email="noa@example.com")
    google.identities[TOKEN] = _identity("g-2", "NOA@example.com")
    response = await client.post("/v1/auth/oauth/google", json={"id_token": TOKEN})
    assert response.json()["user"]["id"] == existing["user"]["id"]
    me = await client.get("/v1/me", headers=bearer(response.json()["access_token"]))
    assert me.json()["sign_in_methods"] == ["google", "password"]
    assert response.json()["user"]["email_verified"] is True


async def test_rejects_unverified_email(client: AsyncClient, google: FakeVerifier) -> None:
    google.identities[TOKEN] = _identity("g-3", "x@example.com", verified=False)
    response = await client.post("/v1/auth/oauth/google", json={"id_token": TOKEN})
    assert response.status_code == 401
    assert response.json()["code"] == "oauth_email_required"


async def test_rejects_invalid_token_and_unconfigured_provider(
    client: AsyncClient, google: FakeVerifier
) -> None:
    bad = await client.post("/v1/auth/oauth/google", json={"id_token": "x" * 40})
    assert bad.status_code == 401
    assert bad.json()["code"] == "oauth_invalid"
    apple = await client.post("/v1/auth/oauth/apple", json={"id_token": "x" * 40})
    assert apple.status_code == 401
    assert apple.json()["code"] == "oauth_provider_unsupported"
    unknown = await client.post("/v1/auth/oauth/facebook", json={"id_token": "x" * 40})
    assert unknown.status_code == 422


async def test_logs_why_a_sign_in_was_rejected_without_the_token(
    client: AsyncClient, google: FakeVerifier, caplog: pytest.LogCaptureFixture
) -> None:
    caplog.set_level(logging.INFO)
    bad = await client.post("/v1/auth/oauth/google", json={"id_token": "x" * 40})
    short = await client.post("/v1/auth/oauth/google", json={"id_token": "zq7"})
    assert (bad.status_code, short.status_code) == (401, 422)
    events = {r.msg["event"]: r.msg for r in caplog.records if isinstance(r.msg, dict)}
    rejected = events["oauth_rejected"]
    assert (rejected["provider"], rejected["reason"]) == ("google", "bad token")
    invalid = events["request_validation_failed"]
    assert invalid["fields"] == [{"loc": "body.id_token", "code": "string_too_short"}]
    assert "x" * 40 not in caplog.text
    assert "zq7" not in caplog.text
