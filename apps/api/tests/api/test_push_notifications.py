"""Push, notification emails and team announcements (PLAN 3.7 / 4.7 / 5.7)."""

import json
import struct
from datetime import timedelta
from pathlib import Path
from typing import Any

import httpx
import pytest
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import ec, rsa
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
from cryptography.hazmat.primitives.kdf.hkdf import HKDF
from fastapi import FastAPI
from httpx import AsyncClient
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.core.clock import now
from app.core.config import Settings
from app.modules.emails.sender import MemoryEmailSender
from app.modules.jobs.models import OutboxMessage
from app.modules.jobs.outbox import JobContext
from app.modules.jobs.worker import run_once
from app.modules.media.storage import build_storage
from app.modules.moderation.models import AuditLog
from app.modules.notifications.dispatch import PUSH_JOB, quiet_delay
from app.modules.notifications.models import Announcement, PushDevice
from app.modules.notifications.push import PushSender
from app.modules.notifications.webpush import VapidKey, b64url_decode, b64url_encode
from app.modules.social.models import Notification
from app.modules.social.schemas import QuietHours
from app.modules.users.models import Role
from tests.api.test_moderation import _staff
from tests.api.test_social import _users
from tests.conftest import make_settings
from tests.helpers import bearer

ENDPOINT = "https://fcm.googleapis.com/fcm/send/device-one"
VAPID_PRIVATE = VapidKey.generate_private_b64()
FCM_KEY = rsa.generate_private_key(public_exponent=65537, key_size=2048)
SERVICE_ACCOUNT = json.dumps(
    {
        "type": "service_account",
        "project_id": "crispai-test",
        "client_email": "push@crispai-test.iam.gserviceaccount.com",
        "private_key": FCM_KEY.private_bytes(
            serialization.Encoding.PEM,
            serialization.PrivateFormat.PKCS8,
            serialization.NoEncryption(),
        ).decode(),
    }
)


@pytest.fixture
def settings(tmp_path: Path) -> Settings:
    return make_settings(
        storage_local_path=tmp_path / "media",
        web_push_vapid_private_key=VAPID_PRIVATE,
        fcm_service_account_json=SERVICE_ACCOUNT,
    )


class Browser:
    """A fake browser subscription that can decrypt what the server sends (RFC 8291)."""

    def __init__(self, endpoint: str = ENDPOINT) -> None:
        self.endpoint = endpoint
        self.key = ec.generate_private_key(ec.SECP256R1())
        self.public = self.key.public_key().public_bytes(
            serialization.Encoding.X962, serialization.PublicFormat.UncompressedPoint
        )
        self.auth = b"0123456789abcdef"

    def registration(self) -> dict[str, Any]:
        return {
            "platform": "web",
            "token": self.endpoint,
            "keys": {"p256dh": b64url_encode(self.public), "auth": b64url_encode(self.auth)},
        }

    def decrypt(self, body: bytes) -> dict[str, Any]:
        salt, (rs, idlen) = body[:16], struct.unpack("!IB", body[16:21])
        assert rs == 4096
        as_public = body[21 : 21 + idlen]
        ciphertext = body[21 + idlen :]
        server_key = ec.EllipticCurvePublicKey.from_encoded_point(ec.SECP256R1(), as_public)
        shared = self.key.exchange(ec.ECDH(), server_key)

        def hkdf(salt_: bytes, ikm: bytes, info: bytes, length: int) -> bytes:
            return HKDF(hashes.SHA256(), length, salt_, info).derive(ikm)

        ikm = hkdf(self.auth, shared, b"WebPush: info\x00" + self.public + as_public, 32)
        cek = hkdf(salt, ikm, b"Content-Encoding: aes128gcm\x00", 16)
        nonce = hkdf(salt, ikm, b"Content-Encoding: nonce\x00", 12)
        plain = AESGCM(cek).decrypt(nonce, ciphertext, None)
        assert plain.endswith(b"\x02")
        decoded: dict[str, Any] = json.loads(plain[:-1])
        return decoded


class PushServices:
    """Records what reaches the push services; `web_status` sets the browser service reply."""

    def __init__(self) -> None:
        self.requests: list[httpx.Request] = []
        self.web_status = 201

    def handler(self, request: httpx.Request) -> httpx.Response:
        self.requests.append(request)
        if request.url.host == "oauth2.googleapis.com":
            return httpx.Response(200, json={"access_token": "ya29.test", "expires_in": 3600})
        if request.url.path.startswith("/v1/projects/"):
            return httpx.Response(200, json={"name": "projects/crispai-test/messages/1"})
        return httpx.Response(self.web_status)

    def web(self) -> list[httpx.Request]:
        return [r for r in self.requests if r.url.path.startswith("/fcm/send/")]

    def fcm(self) -> list[httpx.Request]:
        return [r for r in self.requests if r.url.path.startswith("/v1/projects/")]


@pytest.fixture
def services() -> PushServices:
    return PushServices()


@pytest.fixture
def jobs(
    settings: Settings,
    test_sessionmaker: async_sessionmaker[AsyncSession],
    email_sender: MemoryEmailSender,
    services: PushServices,
) -> Any:
    ctx = JobContext(
        settings=settings,
        sessionmaker=test_sessionmaker,
        email_sender=email_sender,
        storage=build_storage(settings),
        push=PushSender(
            settings, httpx.AsyncClient(transport=httpx.MockTransport(services.handler))
        ),
    )

    async def run() -> int:
        total = 0
        while processed := await run_once(ctx):
            total += processed
        return total

    return run


async def _settings(client: AsyncClient, token: str, body: dict[str, Any]) -> dict[str, Any]:
    r = await client.put("/v1/notifications/settings", json=body, headers=bearer(token))
    assert r.status_code == 200, r.text
    result: dict[str, Any] = r.json()
    return result


def _notices(sender: MemoryEmailSender) -> list[Any]:
    return [e for e in sender.outbox if "List-Unsubscribe" in e.headers]


# ── Config and settings ────────────────────────────────────────────────────


async def test_push_config_shows_the_public_key(client: AsyncClient) -> None:
    r = await client.get("/v1/push/config")
    assert r.status_code == 200
    body = r.json()
    assert body["web"]["enabled"] is True
    assert (
        body["web"]["vapid_public_key"] == VapidKey.from_private_b64(VAPID_PRIVATE).public_key_b64
    )
    assert body["android"] is True


async def test_push_is_off_without_keys(tmp_path: Path) -> None:
    from app.modules.notifications.service import NotificationsService

    plain = make_settings(storage_local_path=tmp_path, web_push_vapid_private_key="")
    config = NotificationsService(session=None, settings=plain).push_config()  # type: ignore[arg-type]  # push_config reads no database
    assert config.web.enabled is False
    assert config.web.vapid_public_key is None
    assert config.android is False


def test_android_push_reads_the_key_file_and_stays_off_without_it(tmp_path: Path) -> None:
    key_file = tmp_path / "firebase-admin.json"

    def sender() -> PushSender:
        return PushSender(
            make_settings(storage_local_path=tmp_path, fcm_service_account_file=key_file)
        )

    assert sender().fcm is None  # no file yet
    key_file.write_text("  \n")
    assert sender().fcm is None  # an empty placeholder
    key_file.write_text(SERVICE_ACCOUNT)
    fcm = sender().fcm
    assert fcm is not None
    assert fcm.project_id == "crispai-test"


async def test_settings_defaults_and_partial_updates_keep_other_groups(
    client: AsyncClient, db: AsyncSession
) -> None:
    _, reader = await _users(client, db)
    token = reader["access_token"]
    r = await client.get("/v1/notifications/settings", headers=bearer(token))
    body = r.json()
    assert body["push"]["like"] is False
    assert body["push"]["follow"] is True
    assert body["email"]["comment"] is False
    assert body["announcements"] == {"in_app": True, "push": False, "email": False}
    assert body["quiet_hours"]["enabled"] is False

    await _settings(client, token, {"announcements": {"push": True}, "email": {"follow": True}})
    # An older client that only knows the in-app group must not reset the rest.
    after = await _settings(client, token, {"in_app": {"like": False}})
    assert after["in_app"]["like"] is False
    assert after["announcements"]["push"] is True
    assert after["email"]["follow"] is True


async def test_settings_reject_a_bad_time_zone(client: AsyncClient, db: AsyncSession) -> None:
    _, reader = await _users(client, db)
    r = await client.put(
        "/v1/notifications/settings",
        json={"quiet_hours": {"enabled": True, "time_zone": "Mars/Base"}},
        headers=bearer(reader["access_token"]),
    )
    assert r.status_code == 422


# ── Devices ────────────────────────────────────────────────────────────────


async def test_register_list_and_remove_a_browser(client: AsyncClient, db: AsyncSession) -> None:
    author, reader = await _users(client, db)
    browser = Browser()
    r = await client.post(
        "/v1/push/devices", json=browser.registration(), headers=bearer(reader["access_token"])
    )
    assert r.status_code == 200, r.text
    assert r.json()["platform"] == "web"
    listed = await client.get("/v1/push/devices", headers=bearer(reader["access_token"]))
    assert len(listed.json()["items"]) == 1

    # The same browser signing in to another account moves there.
    r = await client.post(
        "/v1/push/devices", json=browser.registration(), headers=bearer(author["access_token"])
    )
    assert r.status_code == 200
    rows = (await db.execute(select(PushDevice))).scalars().all()
    assert len(rows) == 1
    assert str(rows[0].user_id) == author["user"]["id"]

    r = await client.post(
        "/v1/push/devices/remove",
        json={"token": browser.endpoint},
        headers=bearer(author["access_token"]),
    )
    assert r.status_code == 204
    assert (await db.execute(select(PushDevice))).first() is None


async def test_register_refuses_unknown_push_hosts_and_bad_keys(
    client: AsyncClient, db: AsyncSession
) -> None:
    _, reader = await _users(client, db)
    headers = bearer(reader["access_token"])
    evil = Browser("https://169.254.169.254/latest/meta-data").registration()
    r = await client.post("/v1/push/devices", json=evil, headers=headers)
    assert r.status_code == 400
    assert r.json()["code"] == "unsupported_push_service"

    no_keys = {"platform": "web", "token": ENDPOINT}
    r = await client.post("/v1/push/devices", json=no_keys, headers=headers)
    assert r.status_code == 400
    assert r.json()["code"] == "missing_keys"

    bad = Browser().registration()
    bad["keys"]["p256dh"] = "A" * 87
    r = await client.post("/v1/push/devices", json=bad, headers=headers)
    assert r.status_code == 400
    assert r.json()["code"] == "invalid_keys"


async def test_devices_need_sign_in(client: AsyncClient) -> None:
    r = await client.post("/v1/push/devices", json=Browser().registration())
    assert r.status_code == 401
    assert (await client.get("/v1/push/devices")).status_code == 401


# ── Delivery ───────────────────────────────────────────────────────────────


async def test_follow_sends_an_encrypted_web_push(
    client: AsyncClient, db: AsyncSession, jobs: Any, services: PushServices
) -> None:
    author, reader = await _users(client, db)
    browser = Browser()
    await client.post(
        "/v1/push/devices", json=browser.registration(), headers=bearer(author["access_token"])
    )
    r = await client.post(
        f"/v1/users/{author['user']['id']}/follow", headers=bearer(reader["access_token"])
    )
    assert r.status_code == 200
    await jobs()

    [sent] = services.web()
    assert sent.headers["content-encoding"] == "aes128gcm"
    assert sent.headers["authorization"].startswith("vapid t=")
    message = browser.decrypt(sent.content)
    assert message["body"] == "Reader התחיל/ה לעקוב אחריך"
    assert message["path"] == f"/@{reader['user']['handle']}"


async def test_a_gone_subscription_is_forgotten(
    client: AsyncClient, db: AsyncSession, jobs: Any, services: PushServices
) -> None:
    author, reader = await _users(client, db)
    await client.post(
        "/v1/push/devices", json=Browser().registration(), headers=bearer(author["access_token"])
    )
    services.web_status = 410
    await client.post(
        f"/v1/users/{author['user']['id']}/follow", headers=bearer(reader["access_token"])
    )
    await jobs()
    assert len(services.web()) == 1
    assert (await db.execute(select(PushDevice))).first() is None


async def test_turned_off_push_is_not_sent(
    client: AsyncClient, db: AsyncSession, jobs: Any, services: PushServices
) -> None:
    author, reader = await _users(client, db)
    await client.post(
        "/v1/push/devices", json=Browser().registration(), headers=bearer(author["access_token"])
    )
    await _settings(client, author["access_token"], {"push": {"follow": False}})
    await client.post(
        f"/v1/users/{author['user']['id']}/follow", headers=bearer(reader["access_token"])
    )
    await jobs()
    assert services.web() == []
    # The in-app list still has it.
    notes = await client.get("/v1/notifications", headers=bearer(author["access_token"]))
    assert [n["type"] for n in notes.json()["items"]] == ["follow"]


async def test_android_push_goes_through_fcm(
    client: AsyncClient, db: AsyncSession, jobs: Any, services: PushServices
) -> None:
    author, reader = await _users(client, db)
    r = await client.post(
        "/v1/push/devices",
        json={"platform": "android", "token": "fcm-registration-token-123"},
        headers=bearer(author["access_token"]),
    )
    assert r.status_code == 200, r.text
    await client.post(
        f"/v1/users/{author['user']['id']}/follow", headers=bearer(reader["access_token"])
    )
    await jobs()
    [sent] = services.fcm()
    assert sent.headers["authorization"] == "Bearer ya29.test"
    message = json.loads(sent.content)["message"]
    assert message["token"] == "fcm-registration-token-123"
    assert message["notification"]["title"] == "עוקב חדש"
    assert message["data"]["path"] == f"/@{reader['user']['handle']}"


async def test_quiet_hours_hold_pushes_until_they_end(
    client: AsyncClient, db: AsyncSession, jobs: Any, services: PushServices
) -> None:
    author, reader = await _users(client, db)
    await client.post(
        "/v1/push/devices", json=Browser().registration(), headers=bearer(author["access_token"])
    )
    zone = "UTC"
    start = (now() - timedelta(hours=1)).strftime("%H:%M")
    end = (now() + timedelta(hours=2)).strftime("%H:%M")
    await _settings(
        client,
        author["access_token"],
        {"quiet_hours": {"enabled": True, "start": start, "end": end, "time_zone": zone}},
    )
    await client.post(
        f"/v1/users/{author['user']['id']}/follow", headers=bearer(reader["access_token"])
    )
    await jobs()
    assert services.web() == []
    held = (
        await db.execute(
            select(OutboxMessage).where(
                OutboxMessage.task == PUSH_JOB, OutboxMessage.processed_at.is_(None)
            )
        )
    ).scalar_one()
    assert held.payload["after_quiet_hours"] is True
    assert held.available_at > now() + timedelta(minutes=90)


def test_quiet_delay_handles_windows_across_midnight() -> None:
    quiet = QuietHours(enabled=True, start="22:00", end="08:00", time_zone="UTC")
    at = now().replace(hour=23, minute=30, second=0, microsecond=0)
    assert quiet_delay(quiet, at) == timedelta(hours=8, minutes=30)
    assert quiet_delay(quiet, at.replace(hour=12)) is None
    assert quiet_delay(quiet.model_copy(update={"enabled": False}), at) is None


async def test_email_notifications_and_one_click_unsubscribe(
    client: AsyncClient, db: AsyncSession, jobs: Any, email_sender: MemoryEmailSender
) -> None:
    author, reader = await _users(client, db)
    await _settings(client, author["access_token"], {"email": {"follow": True}})
    await client.post(
        f"/v1/users/{author['user']['id']}/follow", headers=bearer(reader["access_token"])
    )
    await jobs()
    [email] = _notices(email_sender)
    assert email.to == "chef@example.com"
    assert email.subject == "Reader התחיל/ה לעקוב אחריך"
    assert email.headers["List-Unsubscribe-Post"] == "List-Unsubscribe=One-Click"
    one_click = email.headers["List-Unsubscribe"].strip("<>")
    assert "/v1/notifications/unsubscribe/one-click?token=" in one_click
    assert "https://crispai.test/unsubscribe?token=" in email.text

    r = await client.post(one_click.replace("http://testserver", ""))
    assert r.status_code == 204
    after = await client.get("/v1/notifications/settings", headers=bearer(author["access_token"]))
    assert after.json()["email"]["follow"] is False

    r = await client.post(
        "/v1/notifications/unsubscribe", json={"token": "x" * 43, "what": "notifications"}
    )
    assert r.status_code == 404
    assert r.json()["code"] == "invalid_unsubscribe_link"


async def test_unverified_addresses_get_no_notification_email(
    client: AsyncClient, db: AsyncSession, jobs: Any, email_sender: MemoryEmailSender
) -> None:
    from sqlalchemy import update

    from app.modules.users.models import User

    author, reader = await _users(client, db)
    await db.execute(
        update(User).where(User.id == author["user"]["id"]).values(email_verified_at=None)
    )
    await _settings(client, author["access_token"], {"email": {"follow": True}})
    await client.post(
        f"/v1/users/{author['user']['id']}/follow", headers=bearer(reader["access_token"])
    )
    await jobs()
    assert _notices(email_sender) == []


# ── Announcements ──────────────────────────────────────────────────────────


async def test_announcements_reach_only_those_who_opted_in(
    app: FastAPI,
    client: AsyncClient,
    db: AsyncSession,
    jobs: Any,
    services: PushServices,
    email_sender: MemoryEmailSender,
) -> None:
    author, reader = await _users(client, db)
    admin = await _staff(app, client, db, role=Role.ADMIN)
    # Reader opts in to push and email; the author keeps the defaults (in-app only).
    await _settings(
        client, reader["access_token"], {"announcements": {"push": True, "email": True}}
    )
    browser = Browser()
    await client.post(
        "/v1/push/devices", json=browser.registration(), headers=bearer(reader["access_token"])
    )

    audience = await client.get("/v1/admin/announcements/audience", headers=admin)
    assert audience.status_code == 200
    assert audience.json() == {"in_app": 3, "push": 1, "email": 1, "push_available": True}

    r = await client.post(
        "/v1/admin/announcements",
        json={
            "title": "מה חדש",
            "body": "אפשר להוסיף תמונה לכל שלב.",
            "url": "/about",
            "channels": {"in_app": True, "push": True, "email": True},
        },
        headers=admin,
    )
    assert r.status_code == 201, r.text
    announcement_id = r.json()["id"]
    await jobs()

    for user in (author, reader):
        notes = await client.get("/v1/notifications", headers=bearer(user["access_token"]))
        [note] = [n for n in notes.json()["items"] if n["type"] == "system"]
        assert note["data"]["title"] == "מה חדש"
        assert note["entity_type"] == "announcement"
    [push] = services.web()
    assert browser.decrypt(push.content)["path"] == "/about"
    [email] = _notices(email_sender)
    assert email.to == "reader@example.com"
    assert email.subject == "מה חדש"
    assert "what=announcements" in email.headers["List-Unsubscribe"]

    done = await client.get(f"/v1/admin/announcements/{announcement_id}", headers=admin)
    assert done.json()["sent_at"] is not None
    assert done.json()["recipients"] == 3
    listed = await client.get("/v1/admin/announcements", headers=admin)
    assert [a["id"] for a in listed.json()["items"]] == [announcement_id]
    audit = (
        await db.execute(select(AuditLog).where(AuditLog.action == "announcement.send"))
    ).scalar_one()
    assert str(audit.target_id) == announcement_id


async def test_a_test_announcement_goes_only_to_its_author(
    app: FastAPI, client: AsyncClient, db: AsyncSession, jobs: Any
) -> None:
    _, _reader = await _users(client, db)
    admin = await _staff(app, client, db, role=Role.ADMIN)
    r = await client.post(
        "/v1/admin/announcements",
        json={"title": "בדיקה", "body": "רק לי", "only_me": True},
        headers=admin,
    )
    assert r.status_code == 201
    assert r.json()["only_me"] is True
    await jobs()
    rows = (await db.execute(select(Notification))).scalars().all()
    assert len(rows) == 1
    announcement = (await db.execute(select(Announcement))).scalar_one()
    assert rows[0].user_id == announcement.created_by


async def test_announcement_validation_and_permissions(
    app: FastAPI, client: AsyncClient, db: AsyncSession
) -> None:
    _, reader = await _users(client, db)
    moderator = await _staff(app, client, db, role=Role.MODERATOR)
    body = {"title": "x", "body": "y"}
    member = await client.post(
        "/v1/admin/announcements", json=body, headers=bearer(reader["access_token"])
    )
    assert member.status_code == 403
    assert (
        await client.post("/v1/admin/announcements", json=body, headers=moderator)
    ).status_code == 403
    assert (await client.post("/v1/admin/announcements", json=body)).status_code == 401


async def test_announcement_needs_a_channel_and_a_site_path(
    app: FastAPI, client: AsyncClient, db: AsyncSession
) -> None:
    admin = await _staff(app, client, db, role=Role.ADMIN)
    none = {"title": "x", "body": "y", "channels": {"in_app": False}}
    r = await client.post("/v1/admin/announcements", json=none, headers=admin)
    assert r.status_code == 400
    assert r.json()["code"] == "no_channels"
    offsite = {"title": "x", "body": "y", "url": "https://evil.example"}
    r = await client.post("/v1/admin/announcements", json=offsite, headers=admin)
    assert r.status_code == 422


def test_vapid_key_round_trip() -> None:
    key = VapidKey.from_private_b64(VAPID_PRIVATE)
    assert len(b64url_decode(key.public_key_b64)) == 65
    with pytest.raises(ValueError, match="32 bytes"):
        VapidKey.from_private_b64(b64url_encode(b"short"))
