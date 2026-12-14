"""Urgent reports: staff get an email, once per piece of content, and the queue lists them
first (Dec 14 backlog)."""

from fastapi import FastAPI
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.emails.sender import MemoryEmailSender
from tests.api.test_moderation import _report, _setup
from tests.conftest import RunJobs
from tests.helpers import bearer, verified_session


async def _urgent(client: AsyncClient, token: str, target_type: str, target_id: str) -> str:
    r = await client.post(
        "/v1/reports",
        json={
            "target_type": target_type,
            "target_id": target_id,
            "reason": "dangerous",
            "urgent": True,
        },
        headers=bearer(token),
    )
    assert r.status_code == 201, r.text
    report_id: str = r.json()["id"]
    return report_id


async def test_urgent_report_emails_staff_once_and_goes_first(
    app: FastAPI,
    client: AsyncClient,
    db: AsyncSession,
    run_jobs: RunJobs,
    email_sender: MemoryEmailSender,
) -> None:
    author, reader, recipe, staff = await _setup(app, client, db)
    third = await verified_session(client, db, email="third@example.com", display_name="Third")
    await run_jobs()
    email_sender.outbox.clear()

    calm = await _report(client, reader["access_token"], "user", author["user"]["id"])
    await run_jobs()
    assert email_sender.outbox == []

    urgent = await _urgent(client, reader["access_token"], "recipe", recipe["id"])
    await _urgent(client, third["access_token"], "recipe", recipe["id"])
    await run_jobs()

    assert [m.to for m in email_sender.outbox] == ["mod@example.com"]
    mail = email_sender.outbox[0]
    assert mail.subject == "דיווח דחוף בקריספי"
    assert "תוכן מסוכן" in mail.text
    assert "/staff" in mail.text
    assert recipe["title"] not in mail.text  # the reason only, never the content

    page = (await client.get("/v1/admin/reports", headers=staff)).json()
    assert [item["urgent"] for item in page["items"]] == [True, True, False]
    assert page["items"][0]["id"] == urgent
    assert page["items"][2]["id"] == calm


async def test_marking_an_open_report_urgent_later_sends_the_email(
    app: FastAPI,
    client: AsyncClient,
    db: AsyncSession,
    run_jobs: RunJobs,
    email_sender: MemoryEmailSender,
) -> None:
    _, reader, recipe, staff = await _setup(app, client, db)
    await run_jobs()
    email_sender.outbox.clear()

    first = await _report(client, reader["access_token"], "recipe", recipe["id"])
    again = await _urgent(client, reader["access_token"], "recipe", recipe["id"])
    await run_jobs()

    assert again == first
    assert len(email_sender.outbox) == 1
    item = (await client.get(f"/v1/admin/reports/{first}", headers=staff)).json()
    assert item["urgent"] is True


async def test_members_do_not_get_the_email(
    app: FastAPI,
    client: AsyncClient,
    db: AsyncSession,
    run_jobs: RunJobs,
    email_sender: MemoryEmailSender,
) -> None:
    _, reader, recipe, _ = await _setup(app, client, db)
    await run_jobs()
    email_sender.outbox.clear()
    await _urgent(client, reader["access_token"], "recipe", recipe["id"])
    await run_jobs()
    recipients = {m.to for m in email_sender.outbox}
    assert recipients == {"mod@example.com"}
