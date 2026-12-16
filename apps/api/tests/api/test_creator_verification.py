"""Verified badges for chefs and creators: the request, staff review and revoking."""

import uuid
from datetime import timedelta
from typing import Any

from fastapi import FastAPI
from httpx import AsyncClient
from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.clock import now
from app.modules.creators.models import CreatorVerification, VerificationStatus
from app.modules.media.models import Media
from app.modules.moderation.models import AuditLog
from app.modules.social.models import Notification, NotificationType
from app.modules.users.models import Role, User, VerificationKind
from tests.api.test_moderation import _staff
from tests.helpers import bearer, verified_session

LINKS = ["https://www.instagram.com/someone/", "https://www.tiktok.com/@someone"]


async def _eligible(db: AsyncSession, user_id: str) -> None:
    uid = uuid.UUID(user_id)
    media = Media(owner_id=uid, storage_key=f"u/{uid}/avatar/original")
    db.add(media)
    await db.flush()
    await db.execute(
        update(User)
        .where(User.id == uid)
        .values(
            avatar_media_id=media.id,
            bio="Home cook from Haifa",
            mfa_totp_enabled_at=now(),
            recipe_count=5,
            created_at=now() - timedelta(days=40),
        )
    )
    await db.flush()


async def _cook(client: AsyncClient, db: AsyncSession, *, eligible: bool = True) -> dict[str, Any]:
    session = await verified_session(client, db, email="cook@example.com", display_name="Cook")
    if eligible:
        await _eligible(db, session["user"]["id"])
    return session


async def _ask(client: AsyncClient, token: str, **body: Any) -> Any:
    payload = {"kind": "chef", "links": LINKS, "statement": "I run a bistro."} | body
    return await client.post("/v1/me/verification", json=payload, headers=bearer(token))


async def _badge(db: AsyncSession, user_id: str) -> tuple[VerificationKind | None, bool]:
    row = (
        await db.execute(
            select(User.verification_kind, User.is_verified_creator).where(
                User.id == uuid.UUID(user_id)
            )
        )
    ).one()
    return row[0], row[1]


async def test_new_account_sees_what_it_still_needs(client: AsyncClient, db: AsyncSession) -> None:
    cook = await _cook(client, db, eligible=False)
    r = await client.get("/v1/me/verification", headers=bearer(cook["access_token"]))
    assert r.status_code == 200, r.text
    body = r.json()
    assert body["kind"] is None
    assert body["eligible"] is False
    assert body["request"] is None
    checks = {c["check"]: c for c in body["checks"]}
    assert checks["email_verified"]["met"] is True
    assert "mfa_enabled" not in checks  # off by default: two-step sign-in is staff-only
    assert checks["min_recipes"] == {
        "check": "min_recipes",
        "met": False,
        "required": 5,
        "current": 0,
    }

    r = await _ask(client, cook["access_token"])
    assert r.status_code == 403
    assert r.json()["code"] == "verification_not_eligible"
    assert set(r.json()["missing"]) == {
        "profile_complete",
        "min_recipes",
        "account_age",
    }


async def test_request_needs_sign_in(client: AsyncClient) -> None:
    assert (await client.get("/v1/me/verification")).status_code == 401
    assert (await client.post("/v1/me/verification", json={})).status_code == 401


async def test_request_validates_links(client: AsyncClient, db: AsyncSession) -> None:
    cook = await _cook(client, db)
    assert (await _ask(client, cook["access_token"], links=[])).status_code == 422
    six = [f"https://example.com/{n}" for n in range(6)]
    assert (await _ask(client, cook["access_token"], links=six)).status_code == 422
    assert (await _ask(client, cook["access_token"], links=["nope"])).status_code == 422
    r = await _ask(client, cook["access_token"], statement="x" * 1001)
    assert r.status_code == 422


async def test_request_gets_a_proof_code_and_only_one_waits(
    client: AsyncClient, db: AsyncSession
) -> None:
    cook = await _cook(client, db)
    r = await _ask(client, cook["access_token"])
    assert r.status_code == 201, r.text
    request = r.json()["request"]
    assert request["status"] == "pending"
    assert request["kind"] == "chef"
    assert request["proof_code"].startswith("crispi-")
    assert request["links"] == LINKS

    again = await _ask(client, cook["access_token"])
    assert again.status_code == 409
    assert again.json()["code"] == "verification_pending"

    r = await client.delete("/v1/me/verification", headers=bearer(cook["access_token"]))
    assert r.status_code == 200
    assert r.json()["request"]["status"] == "withdrawn"
    r = await client.delete("/v1/me/verification", headers=bearer(cook["access_token"]))
    assert r.status_code == 404
    assert (await _ask(client, cook["access_token"])).status_code == 201


async def test_staff_approve_sets_badge_audits_and_tells_the_user(
    app: FastAPI, client: AsyncClient, db: AsyncSession
) -> None:
    cook = await _cook(client, db)
    request_id = (await _ask(client, cook["access_token"])).json()["request"]["id"]
    staff = await _staff(app, client, db)

    page = (await client.get("/v1/admin/verifications", headers=staff)).json()
    assert page["total"] == 1
    item = page["items"][0]
    assert item["user"]["display_name"] == "Cook"
    assert item["recipe_count"] == 5
    assert item["mfa_enabled"] is True

    r = await client.post(
        f"/v1/admin/verifications/{request_id}/approve",
        json={"kind": "creator", "note": "Welcome"},
        headers=staff,
    )
    assert r.status_code == 200, r.text
    assert r.json()["status"] == "approved"
    assert r.json()["kind"] == "creator"
    assert r.json()["reviewer"]["display_name"] == "Mod"
    assert await _badge(db, cook["user"]["id"]) == (VerificationKind.CREATOR, True)

    me = await client.get("/v1/me", headers=bearer(cook["access_token"]))
    assert me.json()["verification_kind"] == "creator"
    assert me.json()["is_verified_creator"] is True

    audit = (
        await db.execute(select(AuditLog).where(AuditLog.action == "verification.approve"))
    ).scalar_one()
    assert str(audit.target_id) == cook["user"]["id"]
    note = (
        await db.execute(
            select(Notification).where(Notification.user_id == uuid.UUID(cook["user"]["id"]))
        )
    ).scalar_one()
    assert note.type is NotificationType.SYSTEM
    assert note.data["event"] == "verification_approved"
    assert note.data["verification_kind"] == "creator"

    again = await client.post(
        f"/v1/admin/verifications/{request_id}/reject", json={"note": "late"}, headers=staff
    )
    assert again.status_code == 409


async def test_reject_needs_a_note_and_the_user_can_ask_again(
    app: FastAPI, client: AsyncClient, db: AsyncSession
) -> None:
    cook = await _cook(client, db)
    request_id = (await _ask(client, cook["access_token"])).json()["request"]["id"]
    staff = await _staff(app, client, db)
    url = f"/v1/admin/verifications/{request_id}/reject"
    assert (await client.post(url, json={}, headers=staff)).status_code == 422
    r = await client.post(url, json={"note": "The code is not in your bio."}, headers=staff)
    assert r.status_code == 200
    assert r.json()["status"] == "rejected"
    assert await _badge(db, cook["user"]["id"]) == (None, False)

    mine = (await client.get("/v1/me/verification", headers=bearer(cook["access_token"]))).json()
    assert mine["request"]["review_note"] == "The code is not in your bio."
    assert (await _ask(client, cook["access_token"])).status_code == 201


async def test_revoke_removes_the_badge(
    app: FastAPI, client: AsyncClient, db: AsyncSession
) -> None:
    cook = await _cook(client, db)
    request_id = (await _ask(client, cook["access_token"])).json()["request"]["id"]
    staff = await _staff(app, client, db)
    await client.post(f"/v1/admin/verifications/{request_id}/approve", json={}, headers=staff)
    assert await _badge(db, cook["user"]["id"]) == (VerificationKind.CHEF, True)

    url = f"/v1/admin/users/{cook['user']['id']}/verification/revoke"
    r = await client.post(url, json={"note": "Impersonation report upheld."}, headers=staff)
    assert r.status_code == 204, r.text
    assert await _badge(db, cook["user"]["id"]) == (None, False)
    status = await db.scalar(
        select(CreatorVerification.status).where(CreatorVerification.id == uuid.UUID(request_id))
    )
    assert status is VerificationStatus.REVOKED
    assert (await client.post(url, json={"note": "again"}, headers=staff)).status_code == 409


async def test_revoke_works_for_a_badge_from_before_requests(
    app: FastAPI, client: AsyncClient, db: AsyncSession
) -> None:
    cook = await _cook(client, db)
    await db.execute(
        update(User)
        .where(User.id == uuid.UUID(cook["user"]["id"]))
        .values(is_verified_creator=True, verification_kind=VerificationKind.CREATOR)
    )
    await db.flush()
    staff = await _staff(app, client, db)
    url = f"/v1/admin/users/{cook['user']['id']}/verification/revoke"
    assert (await client.post(url, json={"note": "old"}, headers=staff)).status_code == 204
    assert await _badge(db, cook["user"]["id"]) == (None, False)


async def test_admin_routes_are_staff_only(
    app: FastAPI, client: AsyncClient, db: AsyncSession
) -> None:
    cook = await _cook(client, db)
    request_id = (await _ask(client, cook["access_token"])).json()["request"]["id"]
    user = bearer(cook["access_token"])
    assert (await client.get("/v1/admin/verifications")).status_code == 401
    assert (await client.get("/v1/admin/verifications", headers=user)).status_code == 403
    r = await client.post(f"/v1/admin/verifications/{request_id}/approve", json={}, headers=user)
    assert r.status_code == 403
    assert await _badge(db, cook["user"]["id"]) == (None, False)
    staff = await _staff(app, client, db, role=Role.MODERATOR)
    missing = await client.get(f"/v1/admin/verifications/{uuid.uuid4()}", headers=staff)
    assert missing.status_code == 404


async def test_impersonation_is_a_report_reason(client: AsyncClient, db: AsyncSession) -> None:
    cook = await _cook(client, db)
    other = await verified_session(client, db, email="other@example.com", display_name="Other")
    r = await client.post(
        "/v1/reports",
        json={"target_type": "user", "target_id": cook["user"]["id"], "reason": "impersonation"},
        headers=bearer(other["access_token"]),
    )
    assert r.status_code == 201, r.text


def test_two_step_sign_in_becomes_a_check_when_required() -> None:
    from app.modules.creators.service import CreatorVerificationService
    from tests.conftest import make_settings

    service = CreatorVerificationService(
        session=None,  # type: ignore[arg-type]  # _checks reads only the user and settings
        settings=make_settings(verification_require_mfa=True),
    )
    user = User(
        email="x@example.com",
        handle="x",
        display_name="X",
        is_verified_creator=False,
        recipe_count=0,
        created_at=now(),
        mfa_totp_enabled_at=None,
    )
    checks = {c.check.value: c.met for c in service._checks(user)}
    assert checks["mfa_enabled"] is False
