"""Sends one push message to one device, on whichever service the device uses."""

import json
from functools import cached_property
from typing import Literal

import httpx

from app.core.config import Settings
from app.core.logging import get_logger
from app.modules.notifications import webpush
from app.modules.notifications.fcm import FcmClient, FcmTokenGoneError
from app.modules.notifications.models import PushDevice, PushPlatform
from app.modules.notifications.texts import Message

log = get_logger(__name__)

Outcome = Literal["sent", "gone", "skipped"]


class PushSender:
    def __init__(self, settings: Settings, client: httpx.AsyncClient | None = None) -> None:
        self._settings = settings
        self._client = client

    @property
    def client(self) -> httpx.AsyncClient:
        if self._client is None:
            self._client = httpx.AsyncClient(timeout=10)
        return self._client

    @cached_property
    def vapid(self) -> webpush.VapidKey | None:
        key = self._settings.web_push_vapid_private_key
        if key is None:
            return None
        try:
            return webpush.VapidKey.from_private_b64(key.get_secret_value())
        except ValueError:
            log.error("web_push_bad_key")
            return None

    @cached_property
    def fcm(self) -> FcmClient | None:
        raw = self._fcm_key()
        if raw is None:
            return None
        try:
            return FcmClient.from_service_account_json(raw)
        except (ValueError, KeyError, TypeError):
            log.error("fcm_bad_service_account")
            return None

    def _fcm_key(self) -> str | None:
        """The service account key, from the setting or else from the key file."""
        if self._settings.fcm_service_account_json is not None:
            return self._settings.fcm_service_account_json.get_secret_value()
        path = self._settings.fcm_service_account_file
        if path is None:
            return None
        try:
            text = path.read_text(encoding="utf-8")
        except FileNotFoundError:
            return None
        except OSError:
            log.error("fcm_key_file_unreadable")
            return None
        return text if text.strip() else None

    @property
    def contact(self) -> str:
        if self._settings.push_contact_email:
            return self._settings.push_contact_email
        address = self._settings.email_from.rpartition("<")[2].rstrip(">").strip()
        return address or "no-reply@crispai.local"

    def enabled(self, platform: PushPlatform) -> bool:
        if platform is PushPlatform.WEB:
            return self.vapid is not None
        if platform is PushPlatform.ANDROID:
            return self.fcm is not None
        return False

    async def send(self, device: PushDevice, message: Message) -> Outcome:
        if device.platform is PushPlatform.WEB:
            vapid = self.vapid
            if vapid is None or not device.p256dh or not device.auth:
                return "skipped"
            payload = json.dumps(message.as_payload(), ensure_ascii=False).encode()
            try:
                await webpush.send(
                    self.client,
                    vapid=vapid,
                    contact=self.contact,
                    endpoint=device.token,
                    p256dh=device.p256dh,
                    auth=device.auth,
                    payload=payload,
                    topic=_topic(message.tag),
                )
            except webpush.WebPushGoneError:
                return "gone"
            return "sent"
        if device.platform is PushPlatform.ANDROID:
            fcm = self.fcm
            if fcm is None:
                return "skipped"
            try:
                await fcm.send(
                    self.client,
                    token=device.token,
                    title=message.title,
                    body=message.body,
                    data={"path": message.path, "tag": message.tag},
                    tag=message.tag,
                )
            except FcmTokenGoneError:
                return "gone"
            return "sent"
        return "skipped"


def _topic(tag: str) -> str:
    # The Topic header allows only URL-safe base64 characters.
    return "".join(c if c.isalnum() or c in "-_" else "_" for c in tag)[:32]


_senders: dict[int, PushSender] = {}


def sender_for(settings: Settings) -> PushSender:
    """One sender (and HTTP connection pool) per settings object."""
    sender = _senders.get(id(settings))
    if sender is None:
        sender = _senders[id(settings)] = PushSender(settings)
    return sender
