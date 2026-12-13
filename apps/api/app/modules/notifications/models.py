"""Push targets and team announcements (docs/data-model.md)."""

import uuid
from datetime import datetime
from enum import StrEnum
from typing import Any

from sqlalchemy import CheckConstraint, DateTime, ForeignKey, Index, Integer, String, Text, func
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column

from app.core.clock import now
from app.db.base import Base, UUIDPrimaryKeyMixin, str_enum


class PushPlatform(StrEnum):
    WEB = "web"
    ANDROID = "android"
    IOS = "ios"


class PushDevice(UUIDPrimaryKeyMixin, Base):
    """One browser or app install that can receive pushes. `token` is the web push endpoint URL
    or the FCM registration token."""

    __tablename__ = "push_devices"
    __table_args__ = (Index(None, "user_id"),)

    user_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"))
    platform: Mapped[PushPlatform] = mapped_column(str_enum(PushPlatform))
    token: Mapped[str] = mapped_column(Text, unique=True)
    # Web push only: the browser's encryption keys (RFC 8291), base64url.
    p256dh: Mapped[str | None] = mapped_column(String(128))
    auth: Mapped[str | None] = mapped_column(String(64))
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), default=now
    )
    last_used_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), default=now
    )


class Announcement(UUIDPrimaryKeyMixin, Base):
    """A message from the team, sent once to every user who opted in to its channels."""

    __tablename__ = "announcements"
    __table_args__ = (
        CheckConstraint("char_length(title) BETWEEN 1 AND 80", name="title_length"),
        CheckConstraint("char_length(body) BETWEEN 1 AND 1000", name="body_length"),
        Index(None, "created_at"),
    )

    title: Mapped[str] = mapped_column(Text)
    body: Mapped[str] = mapped_column(Text)
    url: Mapped[str | None] = mapped_column(Text)
    # Which channels to use: in_app, push and email, each true or false.
    channels: Mapped[dict[str, Any]] = mapped_column(JSONB, default=dict, server_default="{}")
    created_by: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL")
    )
    # Set for a test sent only to its author.
    only_user_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE")
    )
    # Fan-out progress: users are processed in id order; the job resumes after this id.
    fanout_cursor: Mapped[uuid.UUID | None] = mapped_column()
    recipients: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), default=now
    )
    sent_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
