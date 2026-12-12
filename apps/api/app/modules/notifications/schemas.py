import uuid
from datetime import datetime
from typing import Annotated, Literal

from pydantic import BaseModel, ConfigDict, Field, StringConstraints, field_validator

from app.modules.notifications.models import PushPlatform

Text = Annotated[str, StringConstraints(strip_whitespace=True)]


class _In(BaseModel):
    model_config = ConfigDict(extra="forbid")


class _Out(BaseModel):
    model_config = ConfigDict(frozen=True)


# ── Push ───────────────────────────────────────────────────────────────────


class WebPushConfig(_Out):
    enabled: bool = Field(description="Whether the server can send web pushes.")
    vapid_public_key: str | None = Field(
        description="Pass as `applicationServerKey` to `PushManager.subscribe` (base64url)."
    )


class PushConfig(_Out):
    web: WebPushConfig
    android: bool = Field(description="Whether the server can send Android pushes (FCM).")


class WebPushKeys(_In):
    p256dh: Annotated[str, StringConstraints(min_length=80, max_length=128)] = Field(
        description="The subscription's `keys.p256dh` (base64url)."
    )
    auth: Annotated[str, StringConstraints(min_length=16, max_length=64)] = Field(
        description="The subscription's `keys.auth` (base64url)."
    )


class PushDeviceIn(_In):
    platform: PushPlatform
    token: Annotated[str, StringConstraints(min_length=10, max_length=2048)] = Field(
        description="Web: the subscription's endpoint URL. Android: the FCM registration token."
    )
    keys: WebPushKeys | None = Field(default=None, description="Required for web.")


class PushDeviceRemoveIn(_In):
    token: Annotated[str, StringConstraints(min_length=10, max_length=2048)] = Field(
        description="The endpoint or registration token to stop sending to."
    )


class PushDeviceOut(_Out):
    id: uuid.UUID
    platform: PushPlatform
    created_at: datetime
    last_used_at: datetime


class PushDeviceList(_Out):
    items: list[PushDeviceOut]


# ── Unsubscribe ────────────────────────────────────────────────────────────

UnsubscribeWhat = Literal["notifications", "announcements"]


class UnsubscribeIn(_In):
    token: Annotated[str, StringConstraints(min_length=20, max_length=64)] = Field(
        description="From the link in a notification email."
    )
    what: UnsubscribeWhat = Field(
        default="notifications",
        description="`notifications`: stop every notification email. "
        "`announcements`: stop announcement emails.",
    )


class UnsubscribeOut(_Out):
    what: UnsubscribeWhat


# ── Announcements (admin) ──────────────────────────────────────────────────


class AnnouncementChannels(BaseModel):
    model_config = ConfigDict(extra="forbid")

    in_app: bool = Field(default=True, description="Add to the notification list.")
    push: bool = Field(default=False, description="Send a push to phones and browsers.")
    email: bool = Field(default=False, description="Send an email.")


class AnnouncementIn(_In):
    title: Annotated[Text, StringConstraints(min_length=1, max_length=80)] = Field(
        description="Short headline; the push title and email subject."
    )
    body: Annotated[Text, StringConstraints(min_length=1, max_length=1000)] = Field(
        description="Plain text. Pushes show about the first 240 characters."
    )
    url: Annotated[Text, StringConstraints(max_length=300)] | None = Field(
        default=None, description="A path on the site to open, e.g. `/about`. Must start with /."
    )
    channels: AnnouncementChannels = Field(default_factory=AnnouncementChannels)
    only_me: bool = Field(
        default=False,
        description="Send only to yourself, on every chosen channel, to see how it looks.",
    )

    @field_validator("url")
    @classmethod
    def _site_path(cls, value: str | None) -> str | None:
        if not value:
            return None
        if not value.startswith("/") or value.startswith("//") or "\\" in value:
            raise ValueError("Use a path on the site that starts with /.")
        return value


class AnnouncementOut(_Out):
    id: uuid.UUID
    title: str
    body: str
    url: str | None
    channels: AnnouncementChannels
    only_me: bool
    recipients: int = Field(description="Users reached so far on at least one channel.")
    created_at: datetime
    sent_at: datetime | None = Field(description="When delivery finished; null while sending.")


class AnnouncementList(_Out):
    items: list[AnnouncementOut]


class AnnouncementAudience(_Out):
    """How many users each channel would reach right now."""

    in_app: int
    push: int = Field(description="Opted in and have at least one push device.")
    email: int = Field(description="Opted in and have a verified email.")
    push_available: bool = Field(description="Whether the server has push keys at all.")
