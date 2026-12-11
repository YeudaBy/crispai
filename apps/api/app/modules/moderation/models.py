"""Moderation history and the staff audit log (docs/data-model.md § Trust and safety)."""

import uuid
from datetime import datetime
from enum import StrEnum
from typing import Any

from sqlalchemy import DateTime, ForeignKey, Index, String, Text, Uuid, func
from sqlalchemy.dialects.postgresql import INET, JSONB
from sqlalchemy.orm import Mapped, mapped_column

from app.core.clock import now
from app.db.base import Base, UUIDPrimaryKeyMixin, str_enum
from app.modules.social.models import ReportTarget


class ModerationActionType(StrEnum):
    HIDE = "hide"
    RESTORE = "restore"
    WARN = "warn"
    SUSPEND = "suspend"
    BAN = "ban"
    DELETE = "delete"
    FEATURE = "feature"
    UNFEATURE = "unfeature"


class ModerationAction(UUIDPrimaryKeyMixin, Base):
    """What staff did to a piece of content or an account; shown as history on the target."""

    __tablename__ = "moderation_actions"
    __table_args__ = (Index(None, "target_type", "target_id", "created_at"),)

    actor_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("users.id", ondelete="SET NULL"))
    target_type: Mapped[ReportTarget] = mapped_column(str_enum(ReportTarget))
    target_id: Mapped[uuid.UUID] = mapped_column(Uuid)
    action: Mapped[ModerationActionType] = mapped_column(str_enum(ModerationActionType))
    reason: Mapped[str | None] = mapped_column(Text)
    report_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("reports.id", ondelete="SET NULL")
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), default=now
    )


class AuditLog(UUIDPrimaryKeyMixin, Base):
    """Append-only record of every staff write. The service never updates or deletes rows."""

    __tablename__ = "audit_logs"
    __table_args__ = (
        Index(None, "actor_id", "created_at"),
        Index(None, "target_type", "target_id"),
        Index(None, "created_at"),
    )

    actor_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("users.id", ondelete="SET NULL"))
    actor_role: Mapped[str] = mapped_column(String(32))
    action: Mapped[str] = mapped_column(String(64))
    target_type: Mapped[str | None] = mapped_column(String(32))
    target_id: Mapped[uuid.UUID | None] = mapped_column(Uuid)
    before: Mapped[dict[str, Any] | None] = mapped_column(JSONB)
    after: Mapped[dict[str, Any] | None] = mapped_column(JSONB)
    ip: Mapped[str | None] = mapped_column(INET)
    user_agent: Mapped[str | None] = mapped_column(Text)
    request_id: Mapped[str | None] = mapped_column(String(64))
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), default=now
    )
