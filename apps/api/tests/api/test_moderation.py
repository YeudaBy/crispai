"""Staff moderation queue under /v1/admin (PLAN L3)."""

from typing import Any

import pytest
from fastapi import FastAPI
from httpx import AsyncClient
from sqlalchemy import select, text, update
from sqlalchemy.exc import DBAPIError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.security.tokens import TokenSigner
from app.modules.moderation.models import AuditLog, ModerationAction
from app.modules.users.models import Role, User
from tests.api.test_social import _published, _users
from tests.helpers import bearer, verified_session


async def _staff(
    app: FastAPI, client: AsyncClient, db: AsyncSession, *, role: Role = Role.MODERATOR
) -> dict[str, str]:
    session = await verified_session(client, db, email="mod@example.com", display_name="Mod")
    await db.execute(update(User).where(User.id == session["user"]["id"]).values(role=role))
    await db.flush()
    signer: TokenSigner = app.state.token_signer
    token, _ = signer.issue_access_token(
        user_id=session["user"]["id"],
        role=role.value,
        session_id=session["user"]["id"],
        amr=("pwd", "mfa"),
    )
    return bearer(token)


async def _report(client: AsyncClient, token: str, target_type: str, target_id: str) -> str:
    r = await client.post(
        "/v1/reports",
        json={"target_type": target_type, "target_id": target_id, "reason": "spam"},
        headers=bearer(token),
    )
    assert r.status_code == 201, r.text
    report_id: str = r.json()["id"]
    return report_id


async def _setup(
    app: FastAPI, client: AsyncClient, db: AsyncSession
) -> tuple[dict[str, Any], dict[str, Any], dict[str, Any], dict[str, str]]:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    staff = await _staff(app, client, db)
    return author, reader, recipe, staff


async def test_queue_lists_reports_with_the_content(
    app: FastAPI, client: AsyncClient, db: AsyncSession
) -> None:
    author, reader, recipe, staff = await _setup(app, client, db)
    third = await verified_session(client, db, email="third@example.com", display_name="Third")
    await _report(client, reader["access_token"], "recipe", recipe["id"])
    await _report(client, third["access_token"], "recipe", recipe["id"])
    await _report(client, reader["access_token"], "user", author["user"]["id"])

    page = (await client.get("/v1/admin/reports", headers=staff)).json()
    assert page["total"] == 3
    assert page["page"] == 1
    first = page["items"][0]
    assert first["status"] == "open"
    assert first["reporter"]["display_name"] == "Reader"
    assert first["open_reports_on_target"] == 2
    assert first["target"] == {
        "type": "recipe",
        "id": recipe["id"],
        "available": True,
        "title": recipe["title"],
        "excerpt": first["target"]["excerpt"],
        "author": first["target"]["author"],
        "recipe_id": recipe["id"],
        "recipe_slug": recipe["slug"],
        "moderation_state": "ok",
    }
    assert first["target"]["author"]["display_name"] == "Chef"
    user_report = page["items"][2]
    assert user_report["target"]["title"] == "Chef"
    assert user_report["target"]["moderation_state"] is None

    users_only = await client.get("/v1/admin/reports?target_type=user", headers=staff)
    assert users_only.json()["total"] == 1
    paged = await client.get("/v1/admin/reports?page=2&page_size=2", headers=staff)
    assert len(paged.json()["items"]) == 1
    closed = await client.get("/v1/admin/reports?queue=dismissed", headers=staff)
    assert closed.json() == {"items": [], "total": 0, "page": 1, "page_size": 25}
    bad = await client.get("/v1/admin/reports?page_size=500", headers=staff)
    assert bad.status_code == 422


async def test_hide_resolves_every_report_on_the_content(
    app: FastAPI, client: AsyncClient, db: AsyncSession
) -> None:
    author, reader, recipe, staff = await _setup(app, client, db)
    third = await verified_session(client, db, email="third@example.com", display_name="Third")
    first = await _report(client, reader["access_token"], "recipe", recipe["id"])
    second = await _report(client, third["access_token"], "recipe", recipe["id"])

    claimed = await client.post(f"/v1/admin/reports/{first}/claim", headers=staff)
    assert claimed.status_code == 200, claimed.text
    assert claimed.json()["status"] == "in_review"
    assert claimed.json()["assignee"]["display_name"] == "Mod"

    r = await client.post(
        f"/v1/admin/reports/{first}/resolve",
        json={"action": "hide", "note": "Copied from a blog"},
        headers=staff,
    )
    assert r.status_code == 200, r.text
    body = r.json()
    assert body["status"] == "actioned"
    assert body["resolution_note"] == "Copied from a blog"
    assert body["target"]["moderation_state"] == "hidden"
    assert body["open_reports_on_target"] == 0
    other = (await client.get(f"/v1/admin/reports/{second}", headers=staff)).json()
    assert other["status"] == "actioned"

    # Hidden from readers, still visible to its author.
    reader_view = await client.get(
        f"/v1/recipes/{recipe['id']}", headers=bearer(reader["access_token"])
    )
    assert reader_view.status_code == 404
    author_view = await client.get(
        f"/v1/recipes/{recipe['id']}", headers=bearer(author["access_token"])
    )
    assert author_view.status_code == 200

    actions = list((await db.execute(select(ModerationAction))).scalars())
    assert [(a.action.value, a.reason) for a in actions] == [("hide", "Copied from a blog")]
    audit = sorted(a.action for a in (await db.execute(select(AuditLog))).scalars())
    assert audit == ["recipe.hide", "report.claim", "report.resolve", "report.resolve"]

    again = await client.post(f"/v1/admin/reports/{first}/dismiss", json={}, headers=staff)
    assert again.status_code == 409
    assert again.json()["code"] == "report_closed"

    restored = await client.post(
        "/v1/admin/moderation/restore",
        json={"target_type": "recipe", "target_id": recipe["id"], "reason": "Author has rights"},
        headers=staff,
    )
    assert restored.status_code == 204
    reader_view = await client.get(
        f"/v1/recipes/{recipe['id']}", headers=bearer(reader["access_token"])
    )
    assert reader_view.status_code == 200


async def test_hide_a_comment_and_dismiss_a_report(
    app: FastAPI, client: AsyncClient, db: AsyncSession
) -> None:
    author, reader, recipe, staff = await _setup(app, client, db)
    comment = await client.post(
        f"/v1/recipes/{recipe['id']}/comments",
        json={"body": "buy cheap watches"},
        headers=bearer(reader["access_token"]),
    )
    assert comment.status_code == 201, comment.text
    cid = comment.json()["id"]
    report = await _report(client, author["access_token"], "comment", cid)
    listed = (await client.get("/v1/admin/reports", headers=staff)).json()["items"][0]
    assert listed["target"]["excerpt"] == "buy cheap watches"
    assert listed["target"]["title"] == recipe["title"]

    r = await client.post(
        f"/v1/admin/reports/{report}/resolve",
        json={"action": "hide", "note": "Spam"},
        headers=staff,
    )
    assert r.status_code == 200, r.text
    comments = (await client.get(f"/v1/recipes/{recipe['id']}/comments")).json()["items"]
    assert comments == []

    user_report = await _report(client, author["access_token"], "user", reader["user"]["id"])
    hide_user = await client.post(
        f"/v1/admin/reports/{user_report}/resolve",
        json={"action": "hide", "note": "x"},
        headers=staff,
    )
    assert hide_user.status_code == 422
    assert hide_user.json()["code"] == "cannot_hide_user"
    dismissed = await client.post(
        f"/v1/admin/reports/{user_report}/dismiss", json={"note": "Not abuse"}, headers=staff
    )
    assert dismissed.status_code == 200
    assert dismissed.json()["status"] == "dismissed"
    assert dismissed.json()["resolved_at"] is not None


async def test_validation(app: FastAPI, client: AsyncClient, db: AsyncSession) -> None:
    _, reader, recipe, staff = await _setup(app, client, db)
    report = await _report(client, reader["access_token"], "recipe", recipe["id"])
    for body in (
        {"action": "hide"},
        {"action": "hide", "note": "  "},
        {"action": "ban", "note": "x"},
    ):
        r = await client.post(f"/v1/admin/reports/{report}/resolve", json=body, headers=staff)
        assert r.status_code == 422, body
    missing = "00000000-0000-7000-8000-000000000000"
    assert (await client.get(f"/v1/admin/reports/{missing}", headers=staff)).status_code == 404


async def test_members_and_staff_without_mfa_are_refused(
    app: FastAPI, client: AsyncClient, db: AsyncSession
) -> None:
    _, reader, recipe, _ = await _setup(app, client, db)
    report = await _report(client, reader["access_token"], "recipe", recipe["id"])
    member = bearer(reader["access_token"])
    calls = [
        ("GET", "/v1/admin/reports", None),
        ("GET", f"/v1/admin/reports/{report}", None),
        ("POST", f"/v1/admin/reports/{report}/claim", None),
        ("POST", f"/v1/admin/reports/{report}/resolve", {"action": "none", "note": "x"}),
        ("POST", f"/v1/admin/reports/{report}/dismiss", {}),
        (
            "POST",
            "/v1/admin/moderation/restore",
            {"target_type": "recipe", "target_id": recipe["id"], "reason": "x"},
        ),
    ]
    for method, url, body in calls:
        assert (await client.request(method, url, json=body)).status_code == 401, url
        r = await client.request(method, url, json=body, headers=member)
        assert r.status_code == 403, url

    # A moderator whose session has no second factor is refused too.
    mod = await db.scalar(select(User).where(User.email == "mod@example.com"))
    assert mod is not None
    signin = await client.post(
        "/v1/auth/login",
        json={"email": "mod@example.com", "password": "correct horse battery staple"},
    )
    r = await client.get("/v1/admin/reports", headers=bearer(signin.json()["access_token"]))
    assert r.status_code == 403
    assert r.json()["code"] == "mfa_required"


async def test_audit_log_is_append_only(
    app: FastAPI, client: AsyncClient, db: AsyncSession
) -> None:
    _, reader, recipe, staff = await _setup(app, client, db)
    report = await _report(client, reader["access_token"], "recipe", recipe["id"])
    await client.post(f"/v1/admin/reports/{report}/claim", headers=staff)
    for statement in ("UPDATE audit_logs SET action = 'x'", "DELETE FROM audit_logs"):
        with pytest.raises(DBAPIError, match="append-only"):
            async with db.begin_nested():
                await db.execute(text(statement))
