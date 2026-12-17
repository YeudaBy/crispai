"""Requests for a verified badge (docs/data-model.md § Creator verification)."""

import uuid
from datetime import datetime
from enum import StrEnum

from sqlalchemy import CheckConstraint, DateTime, ForeignKey, Index, String, Text, func
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column

from app.core.clock import now
from app.db.base import Base, UUIDPrimaryKeyMixin, str_enum
from app.modules.users.models import VerificationKind


class VerificationStatus(StrEnum):
    PENDING = "pending"  # waiting for staff
    APPROVED = "approved"  # the badge is on the account
    REJECTED = "rejected"  # staff said no; the user may ask again
    WITHDRAWN = "withdrawn"  # the user took the request back
    REVOKED = "revoked"  # approved earlier, badge taken away by staff


class CreatorVerification(UUIDPrimaryKeyMixin, Base):
    """One request for a badge and what staff decided. Rows are never deleted while the account
    exists, so the history of an account's badge stays readable."""

    __tablename__ = "creator_verifications"
    __table_args__ = (
        CheckConstraint("char_length(statement) <= 1000", name="statement_length"),
        Index(None, "user_id", "created_at"),
        Index(None, "status", "created_at"),
        # At most one waiting request per account.
        Index(
            "uq_creator_verifications_pending",
            "user_id",
            unique=True,
            postgresql_where="status = 'pending'",
        ),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"))
    kind: Mapped[VerificationKind] = mapped_column(str_enum(VerificationKind))
    status: Mapped[VerificationStatus] = mapped_column(
        str_enum(VerificationStatus), default=VerificationStatus.PENDING
    )
    # Public pages that show who this is: social profiles, a restaurant site, press.
    links: Mapped[list[str]] = mapped_column(JSONB, default=list, server_default="[]")
    statement: Mapped[str | None] = mapped_column(Text)
    # Short code the user puts in the bio of a linked social account to prove it is theirs.
    proof_code: Mapped[str] = mapped_column(String(16))
    reviewer_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL")
    )
    review_note: Mapped[str | None] = mapped_column(Text)
    decided_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), default=now
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), default=now, onupdate=now
    )
