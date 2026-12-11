from datetime import timedelta

import httpx
import pytest
from fastapi import FastAPI
from httpx import AsyncClient
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.clock import now
from app.modules.emails.sender import MemoryEmailSender
from app.modules.users.models import User, UserStatus
from tests.conftest import RunJobs
from tests.helpers import DEFAULT_PASSWORD, bearer, register, token_from_last_email


async def _login(
    client: AsyncClient, email: str, password: str = DEFAULT_PASSWORD
) -> httpx.Response:
    return await client.post("/v1/auth/login", json={"login": email, "password": password})


# ── Registration ───────────────────────────────────────────────────────────


async def test_register_signs_in_and_generates_handle(client: AsyncClient) -> None:
    body = await register(client)
    assert body["token_type"] == "bearer"
    assert body["expires_in"] == 900
    assert body["is_new_user"] is True
    assert body["user"]["email"] == "dana@example.com"
    assert body["user"]["handle"] == "dana_levi"
    assert body["user"]["email_verified"] is False
    assert body["user"]["role"] == "member"

    me = await client.get("/v1/me", headers=bearer(body["access_token"]))
    assert me.status_code == 200
    assert me.json()["id"] == body["user"]["id"]


async def test_register_hebrew_name_falls_back_to_email_for_handle(client: AsyncClient) -> None:
    body = await register(client, email="noa.cohen@example.com", display_name="נועה כהן")
    assert body["user"]["handle"] == "noa_cohen"


async def test_register_rejects_duplicate_email_and_handle(client: AsyncClient) -> None:
    await register(client, handle="dana")
    dup_email = await client.post(
        "/v1/auth/register",
        json={"email": "DANA@example.com", "password": DEFAULT_PASSWORD, "display_name": "D"},
    )
    assert dup_email.status_code == 409
    assert dup_email.json()["code"] == "email_taken"

    dup_handle = await client.post(
        "/v1/auth/register",
        json={
            "email": "other@example.com",
            "password": DEFAULT_PASSWORD,
            "display_name": "D",
            "handle": "Dana",
        },
    )
    assert dup_handle.status_code == 409
    assert dup_handle.json()["code"] == "handle_taken"


@pytest.mark.parametrize(
    ("payload", "field"),
    [
        ({"password": "short"}, "password"),
        ({"email": "not-an-email"}, "email"),
        ({"display_name": ""}, "display_name"),
        ({"handle": "no spaces"}, "handle"),
        ({"locale": "fr"}, "locale"),
        ({"unexpected": True}, "unexpected"),
    ],
)
async def test_register_validation(
    client: AsyncClient, payload: dict[str, object], field: str
) -> None:
    body = {"email": "x@example.com", "password": DEFAULT_PASSWORD, "display_name": "X", **payload}
    response = await client.post("/v1/auth/register", json=body)
    assert response.status_code == 422
    assert field in {e["loc"][-1] for e in response.json()["errors"]}


async def test_register_rejects_breached_password(app: FastAPI, client: AsyncClient) -> None:
    app.state.settings = app.state.settings.model_copy(update={"password_breach_check": True})
    # SHA1("correct horse battery staple") = BE0AF...; serve a matching suffix.
    import hashlib

    digest = hashlib.sha1(DEFAULT_PASSWORD.encode(), usedforsecurity=False).hexdigest().upper()

    def handler(request: httpx.Request) -> httpx.Response:
        assert request.url.path.endswith(digest[:5])
        return httpx.Response(200, text=f"{digest[5:]}:42\nABCDEF:1")

    app.state.http = httpx.AsyncClient(transport=httpx.MockTransport(handler))
    response = await client.post(
        "/v1/auth/register",
        json={"email": "b@example.com", "password": DEFAULT_PASSWORD, "display_name": "B"},
    )
    assert response.status_code == 422
    assert response.json()["errors"][0]["code"] == "password_breached"


async def test_breach_check_fails_open(app: FastAPI, client: AsyncClient) -> None:
    app.state.settings = app.state.settings.model_copy(update={"password_breach_check": True})

    def handler(request: httpx.Request) -> httpx.Response:
        raise httpx.ConnectError("down")

    app.state.http = httpx.AsyncClient(transport=httpx.MockTransport(handler))
    await register(client)


# ── Email verification ─────────────────────────────────────────────────────


async def test_verification_email_flow(
    client: AsyncClient, run_jobs: RunJobs, email_sender: MemoryEmailSender
) -> None:
    body = await register(client, locale="he")
    assert await run_jobs() == 1
    email = email_sender.outbox[-1]
    assert email.to == "dana@example.com"
    assert "אימות" in email.subject
    assert 'dir="rtl"' in email.html
    assert "https://crispai.test/verify-email?token=" in email.text

    token = token_from_last_email(email_sender)
    assert (await client.post("/v1/auth/verify-email", json={"token": token})).status_code == 204
    me = await client.get("/v1/me", headers=bearer(body["access_token"]))
    assert me.json()["email_verified"] is True

    reused = await client.post("/v1/auth/verify-email", json={"token": token})
    assert reused.status_code == 401
    assert reused.json()["code"] == "invalid_token"


async def test_resend_verification(
    client: AsyncClient, run_jobs: RunJobs, email_sender: MemoryEmailSender
) -> None:
    body = await register(client)
    response = await client.post(
        "/v1/auth/verify-email/resend", headers=bearer(body["access_token"])
    )
    assert response.status_code == 202
    assert await run_jobs() == 2


# ── Login ──────────────────────────────────────────────────────────────────


async def test_login_success_and_uniform_failures(client: AsyncClient) -> None:
    await register(client)
    ok = await _login(client, "Dana@Example.com")
    assert ok.status_code == 200
    assert ok.json()["is_new_user"] is False

    wrong_password = await _login(client, "dana@example.com", "wrong password!!")
    unknown_email = await _login(client, "nobody@example.com")
    for response in (wrong_password, unknown_email):
        assert response.status_code == 401
        assert response.json()["code"] == "invalid_credentials"
        assert response.json()["detail"] == "Email, username or password is incorrect."


async def test_login_with_username(client: AsyncClient) -> None:
    await register(client, handle="dana_cooks")
    for login in ("dana_cooks", "@Dana_Cooks", "  dana_cooks "):
        response = await _login(client, login)
        assert response.status_code == 200, login

    wrong_password = await _login(client, "dana_cooks", "wrong password!!")
    unknown = await _login(client, "nobody_here")
    not_a_handle = await _login(client, "דנה")
    for response in (wrong_password, unknown, not_a_handle):
        assert response.status_code == 401
        assert response.json()["code"] == "invalid_credentials"


async def test_login_after_changing_username(client: AsyncClient) -> None:
    body = await register(client)
    changed = await client.patch(
        "/v1/me", json={"handle": "chef_dana"}, headers=bearer(body["access_token"])
    )
    assert changed.status_code == 200
    assert (await _login(client, "chef_dana")).status_code == 200
    assert (await _login(client, body["user"]["handle"])).status_code == 401


async def test_login_still_accepts_the_email_field(client: AsyncClient) -> None:
    await register(client)
    response = await client.post(
        "/v1/auth/login", json={"email": "dana@example.com", "password": DEFAULT_PASSWORD}
    )
    assert response.status_code == 200


async def test_login_needs_an_identifier(client: AsyncClient) -> None:
    response = await client.post("/v1/auth/login", json={"password": DEFAULT_PASSWORD})
    assert response.status_code == 422


async def test_suspended_user_cannot_sign_in_or_use_tokens(
    client: AsyncClient, db: AsyncSession
) -> None:
    body = await register(client)
    user = await db.scalar(select(User).where(User.email == "dana@example.com"))
    assert user is not None
    user.status = UserStatus.SUSPENDED
    user.suspended_until = now() + timedelta(days=1)
    await db.flush()

    login = await _login(client, "dana@example.com")
    assert login.status_code == 403
    assert login.json()["code"] == "account_suspended"
    me = await client.get("/v1/me", headers=bearer(body["access_token"]))
    assert me.status_code == 403


async def test_expired_suspension_allows_sign_in(client: AsyncClient, db: AsyncSession) -> None:
    await register(client)
    user = await db.scalar(select(User).where(User.email == "dana@example.com"))
    assert user is not None
    user.status = UserStatus.SUSPENDED
    user.suspended_until = now() - timedelta(minutes=1)
    await db.flush()
    assert (await _login(client, "dana@example.com")).status_code == 200


async def test_access_token_required_and_validated(client: AsyncClient) -> None:
    missing = await client.get("/v1/me")
    assert missing.status_code == 401
    assert missing.headers["www-authenticate"] == "Bearer"

    garbage = await client.get("/v1/me", headers=bearer("not.a.jwt"))
    assert garbage.status_code == 401
    assert garbage.json()["code"] == "invalid_token"


# ── Refresh tokens ─────────────────────────────────────────────────────────


async def test_refresh_rotates_and_detects_reuse(client: AsyncClient) -> None:
    first = await register(client)
    rotated = await client.post("/v1/auth/refresh", json={"refresh_token": first["refresh_token"]})
    assert rotated.status_code == 200
    second = rotated.json()
    assert second["refresh_token"] != first["refresh_token"]

    # Replaying the old token (as a thief would) ends the whole session family...
    replay = await client.post("/v1/auth/refresh", json={"refresh_token": first["refresh_token"]})
    assert replay.status_code == 401
    assert replay.json()["code"] == "refresh_token_reused"
    # ...including the legitimate newest token.
    after = await client.post("/v1/auth/refresh", json={"refresh_token": second["refresh_token"]})
    assert after.status_code == 401


async def test_unknown_refresh_token(client: AsyncClient) -> None:
    response = await client.post("/v1/auth/refresh", json={"refresh_token": "x" * 43})
    assert response.status_code == 401
    assert response.json()["code"] == "invalid_refresh_token"


async def test_logout_revokes_the_session_only(client: AsyncClient) -> None:
    web = await register(client)
    phone = (await _login(client, "dana@example.com")).json()
    assert (
        await client.post("/v1/auth/logout", json={"refresh_token": web["refresh_token"]})
    ).status_code == 204
    assert (
        await client.post("/v1/auth/refresh", json={"refresh_token": web["refresh_token"]})
    ).status_code == 401
    assert (
        await client.post("/v1/auth/refresh", json={"refresh_token": phone["refresh_token"]})
    ).status_code == 200


async def test_logout_everywhere(client: AsyncClient) -> None:
    web = await register(client)
    phone = (await _login(client, "dana@example.com")).json()
    response = await client.delete("/v1/me/sessions", headers=bearer(web["access_token"]))
    assert response.status_code == 204
    for session in (web, phone):
        refreshed = await client.post(
            "/v1/auth/refresh", json={"refresh_token": session["refresh_token"]}
        )
        assert refreshed.status_code == 401


# ── Passwords ──────────────────────────────────────────────────────────────


async def test_forgot_password_is_uniform_and_reset_works(
    client: AsyncClient, run_jobs: RunJobs, email_sender: MemoryEmailSender
) -> None:
    session = await register(client)
    await run_jobs()  # verification email
    email_sender.outbox.clear()

    for email in ("nobody@example.com", "dana@example.com"):
        response = await client.post("/v1/auth/password/forgot", json={"email": email})
        assert response.status_code == 202
        assert response.json() == {"status": "accepted"}
    assert await run_jobs() == 1  # only the real account got an email

    token = token_from_last_email(email_sender)
    new_password = "a brand new passphrase"
    reset = await client.post(
        "/v1/auth/password/reset", json={"token": token, "password": new_password}
    )
    assert reset.status_code == 204

    # Every existing session is signed out; the new password works; the link is single-use.
    stale = await client.post("/v1/auth/refresh", json={"refresh_token": session["refresh_token"]})
    assert stale.status_code == 401
    assert (await _login(client, "dana@example.com", new_password)).status_code == 200
    again = await client.post(
        "/v1/auth/password/reset", json={"token": token, "password": "yet another passphrase"}
    )
    assert again.status_code == 401


async def test_change_password(client: AsyncClient) -> None:
    session = await register(client)
    headers = bearer(session["access_token"])
    wrong = await client.post(
        "/v1/me/password",
        json={"current_password": "nope", "new_password": "another long password"},
        headers=headers,
    )
    assert wrong.status_code == 403
    assert wrong.json()["code"] == "invalid_password"

    ok = await client.post(
        "/v1/me/password",
        json={"current_password": DEFAULT_PASSWORD, "new_password": "another long password"},
        headers=headers,
    )
    assert ok.status_code == 204
    assert (await _login(client, "dana@example.com", "another long password")).status_code == 200


# ── Rate limiting ──────────────────────────────────────────────────────────


async def test_login_is_rate_limited_per_account(client: AsyncClient) -> None:
    await register(client)
    statuses = [
        (await _login(client, "dana@example.com", "wrong password!!")).status_code for _ in range(6)
    ]
    assert statuses[:5] == [401] * 5
    assert statuses[5] == 429
    limited = await _login(client, "dana@example.com", "wrong password!!")
    assert limited.json()["code"] == "rate_limited"
    assert int(limited.headers["retry-after"]) > 0


async def test_auth_endpoints_are_rate_limited_per_ip(client: AsyncClient) -> None:
    statuses = [
        (
            await client.post("/v1/auth/password/forgot", json={"email": f"u{i}@example.com"})
        ).status_code
        for i in range(11)
    ]
    assert statuses[:10] == [202] * 10
    assert statuses[10] == 429
