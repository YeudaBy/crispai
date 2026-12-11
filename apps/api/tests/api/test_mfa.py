"""Two-step sign-in with an authenticator app (docs/security.md § MFA)."""

import base64
from typing import Any

from fastapi import FastAPI
from httpx import AsyncClient
from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.security import totp
from app.core.security.tokens import TokenSigner
from app.modules.moderation.models import AuditLog
from app.modules.moderation.operator import reset_mfa, set_role
from app.modules.users.models import Role, User
from tests.helpers import bearer, register


async def _moderator(client: AsyncClient, db: AsyncSession) -> dict[str, Any]:
    session = await register(client, email="mod@example.com", display_name="Mod")
    await db.execute(
        update(User).where(User.id == session["user"]["id"]).values(role=Role.MODERATOR)
    )
    await db.flush()
    return session


def _secret(setup: dict[str, Any]) -> bytes:
    raw = setup["secret"]
    return base64.b32decode(raw + "=" * (-len(raw) % 8))


def _code(secret: bytes, offset: int = 0) -> str:
    return totp.code_at(secret, totp.current_step() + offset)


async def _enroll(client: AsyncClient, session: dict[str, Any]) -> tuple[bytes, dict[str, Any]]:
    headers = bearer(session["access_token"])
    setup = await client.post("/v1/auth/mfa/totp/setup", headers=headers)
    assert setup.status_code == 200, setup.text
    secret = _secret(setup.json())
    confirm = await client.post(
        "/v1/auth/mfa/totp/confirm", json={"code": _code(secret, -1)}, headers=headers
    )
    assert confirm.status_code == 200, confirm.text
    return secret, confirm.json()


async def test_staff_enroll_and_reach_staff_routes(
    app: FastAPI, client: AsyncClient, db: AsyncSession
) -> None:
    session = await _moderator(client, db)
    headers = bearer(session["access_token"])
    status = await client.get("/v1/auth/mfa", headers=headers)
    assert status.json() == {"enrolled": False, "required": True, "verified": False}
    assert (await client.get("/v1/admin/reports", headers=headers)).json()["code"] == (
        "mfa_required"
    )

    setup = await client.post("/v1/auth/mfa/totp/setup", headers=headers)
    body = setup.json()
    assert body["otpauth_uri"].startswith("otpauth://totp/CrispAI:mod@example.com?")
    stored = await db.scalar(
        select(User.mfa_totp_secret_enc).where(User.email == "mod@example.com")
    )
    assert stored is not None
    assert _secret(body) not in stored

    _, upgraded = await _enroll_with(client, headers, _secret(body))
    claims = app.state.token_signer.verify_access_token(upgraded["access_token"])
    assert claims.amr == ("pwd", "mfa")
    staff = bearer(upgraded["access_token"])
    assert (await client.get("/v1/admin/reports", headers=staff)).status_code == 200
    assert (await client.get("/v1/auth/mfa", headers=staff)).json() == {
        "enrolled": True,
        "required": True,
        "verified": True,
    }

    # The session that asked for the upgrade is over; the new one keeps "mfa" when refreshed.
    old = await client.post("/v1/auth/refresh", json={"refresh_token": session["refresh_token"]})
    assert old.status_code == 401
    refreshed = await client.post(
        "/v1/auth/refresh", json={"refresh_token": upgraded["refresh_token"]}
    )
    assert refreshed.status_code == 200
    signer: TokenSigner = app.state.token_signer
    assert signer.verify_access_token(refreshed.json()["access_token"]).amr == ("pwd", "mfa")
    # Two-step sessions are short (ADMIN_REFRESH_TTL_HOURS), unlike the usual 30 days.
    assert refreshed.json()["refresh_expires_at"] < session["refresh_expires_at"]


async def _enroll_with(
    client: AsyncClient, headers: dict[str, str], secret: bytes
) -> tuple[bytes, dict[str, Any]]:
    wrong = await client.post("/v1/auth/mfa/totp/confirm", json={"code": "000000"}, headers=headers)
    if _code(secret) != "000000":
        assert wrong.status_code == 422
        assert wrong.json()["errors"][0]["code"] == "mfa_code_invalid"
    ok = await client.post(
        "/v1/auth/mfa/totp/confirm", json={"code": _code(secret)}, headers=headers
    )
    assert ok.status_code == 200, ok.text
    return secret, ok.json()


async def test_sign_in_again_and_pass_the_second_step(
    client: AsyncClient, db: AsyncSession
) -> None:
    session = await _moderator(client, db)
    secret, _ = await _enroll(client, session)

    login = await client.post(
        "/v1/auth/login",
        json={"email": "mod@example.com", "password": "correct horse battery staple"},
    )
    fresh = bearer(login.json()["access_token"])
    assert (await client.get("/v1/admin/reports", headers=fresh)).status_code == 403

    code = _code(secret)
    verified = await client.post("/v1/auth/mfa/verify", json={"code": code}, headers=fresh)
    assert verified.status_code == 200, verified.text
    staff = bearer(verified.json()["access_token"])
    assert (await client.get("/v1/admin/reports", headers=staff)).status_code == 200

    # A code works once, and an older one after it does not work either.
    again = await client.post("/v1/auth/mfa/verify", json={"code": code}, headers=staff)
    assert again.status_code == 422
    older = await client.post(
        "/v1/auth/mfa/verify", json={"code": _code(secret, -1)}, headers=staff
    )
    assert older.status_code == 422


async def test_setup_rules(client: AsyncClient, db: AsyncSession) -> None:
    member = await register(client, email="member@example.com")
    r = await client.post("/v1/auth/mfa/totp/setup", headers=bearer(member["access_token"]))
    assert r.status_code == 403
    assert r.json()["code"] == "mfa_staff_only"
    status = await client.get("/v1/auth/mfa", headers=bearer(member["access_token"]))
    assert status.json()["required"] is False

    session = await _moderator(client, db)
    headers = bearer(session["access_token"])
    not_started = await client.post(
        "/v1/auth/mfa/totp/confirm", json={"code": "123456"}, headers=headers
    )
    assert not_started.json()["code"] == "mfa_setup_not_started"
    not_enrolled = await client.post(
        "/v1/auth/mfa/verify", json={"code": "123456"}, headers=headers
    )
    assert not_enrolled.json()["code"] == "mfa_not_enrolled"

    _, upgraded = await _enroll(client, session)
    again = await client.post("/v1/auth/mfa/totp/setup", headers=bearer(upgraded["access_token"]))
    assert again.status_code == 409
    assert again.json()["code"] == "mfa_already_enrolled"
    assert (await client.get("/v1/auth/mfa")).status_code == 401


async def test_operator_commands_set_role_and_reset(
    client: AsyncClient, db: AsyncSession, test_sessionmaker: Any
) -> None:
    session = await register(client, email="mod@example.com", display_name="Mod")
    assert await set_role(test_sessionmaker, "mod@example.com", Role.MODERATOR) is Role.MEMBER
    # Changing the role signs the account out everywhere.
    old = await client.post("/v1/auth/refresh", json={"refresh_token": session["refresh_token"]})
    assert old.status_code == 401

    login = await client.post(
        "/v1/auth/login",
        json={"email": "mod@example.com", "password": "correct horse battery staple"},
    )
    await _enroll(client, login.json())
    assert await reset_mfa(test_sessionmaker, "mod@example.com") is True
    user = await db.scalar(select(User).where(User.email == "mod@example.com"))
    assert user is not None
    await db.refresh(user)
    assert user.mfa_totp_enabled_at is None
    assert user.mfa_totp_secret_enc is None
    actions = (await db.scalars(select(AuditLog.action).where(AuditLog.target_id == user.id))).all()
    assert set(actions) >= {"user.role.update", "user.mfa.reset"}
