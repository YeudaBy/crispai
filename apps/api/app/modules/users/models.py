import uuid
from datetime import datetime
from enum import StrEnum
from typing import Any

from sqlalchemy import (
    BigInteger,
    Boolean,
    CheckConstraint,
    DateTime,
    ForeignKey,
    Integer,
    LargeBinary,
    String,
    Text,
)
from sqlalchemy.dialects.postgresql import CITEXT, JSONB
from sqlalchemy.orm import Mapped, mapped_column

from app.db.base import Base, SoftDeleteMixin, TimestampMixin, UUIDPrimaryKeyMixin, str_enum
from app.modules.recipes.domain.units import MeasurementSystem

HANDLE_PATTERN = r"^[a-z0-9_]{3,30}$"


class Role(StrEnum):
    MEMBER = "member"
    MODERATOR = "moderator"
    ADMIN = "admin"
    SUPER_ADMIN = "super_admin"

    @property
    def rank(self) -> int:
        return list(Role).index(self)

    def at_least(self, other: "Role") -> bool:
        return self.rank >= other.rank


class UserStatus(StrEnum):
    ACTIVE = "active"
    SUSPENDED = "suspended"
    BANNED = "banned"


class ActivityVisibility(StrEnum):
    """Who sees your activity (cooked, published, commented) in the activity feed."""

    PUBLIC = "public"  # everyone, with your name
    FOLLOWERS = "followers"  # only people who follow you, with your name
    ANONYMOUS = "anonymous"  # everyone, as "someone"; never in a follower's feed


class VerificationKind(StrEnum):
    """The badge a verified account carries (docs/product-spec.md § Creator verification)."""

    CHEF = "chef"  # a working professional: restaurant, cooking school, published book or press
    CREATOR = "creator"  # a home cook with an audience who proved their social account is theirs


class User(UUIDPrimaryKeyMixin, TimestampMixin, SoftDeleteMixin, Base):
    __tablename__ = "users"
    __table_args__ = (
        CheckConstraint(f"handle::text ~ '{HANDLE_PATTERN}'", name="handle_format"),
        CheckConstraint("char_length(display_name) BETWEEN 1 AND 60", name="display_name_length"),
        CheckConstraint("char_length(bio) <= 500", name="bio_length"),
    )

    email: Mapped[str] = mapped_column(CITEXT, unique=True)
    email_verified_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    handle: Mapped[str] = mapped_column(CITEXT, unique=True)
    display_name: Mapped[str] = mapped_column(Text)
    bio: Mapped[str | None] = mapped_column(Text)
    avatar_media_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("media.id", ondelete="SET NULL", use_alter=True)
    )
    # A wide photo across the top of the profile page.
    banner_media_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("media.id", ondelete="SET NULL", use_alter=True)
    )
    # Key of a drawing in packages/default-avatars; null = assigned from the id.
    default_avatar: Mapped[str | None] = mapped_column(String(32))
    links: Mapped[list[dict[str, Any]]] = mapped_column(JSONB, default=list, server_default="[]")
    locale: Mapped[str] = mapped_column(String(16), default="he", server_default="he")
    measurement_system: Mapped[MeasurementSystem] = mapped_column(
        str_enum(MeasurementSystem), default=MeasurementSystem.METRIC, server_default="metric"
    )
    activity_visibility: Mapped[ActivityVisibility] = mapped_column(
        str_enum(ActivityVisibility),
        default=ActivityVisibility.FOLLOWERS,
        server_default="followers",
    )
    role: Mapped[Role] = mapped_column(str_enum(Role), default=Role.MEMBER, server_default="member")
    # Legacy flag, kept in step with `verification_kind` until every client reads the kind
    # (expand/contract). Write both together.
    is_verified_creator: Mapped[bool] = mapped_column(
        Boolean, default=False, server_default="false"
    )
    verification_kind: Mapped[VerificationKind | None] = mapped_column(str_enum(VerificationKind))
    status: Mapped[UserStatus] = mapped_column(
        str_enum(UserStatus), default=UserStatus.ACTIVE, server_default="active"
    )
    suspended_until: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    follower_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    following_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    recipe_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    last_seen_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    # Two-step sign-in (authenticator app). The secret is encrypted (app.core.security.secretbox);
    # it is pending until the first code confirms it (mfa_totp_enabled_at set).
    mfa_totp_secret_enc: Mapped[bytes | None] = mapped_column(LargeBinary)
    mfa_totp_enabled_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    # The last time step used, so a code cannot be used twice.
    mfa_totp_last_step: Mapped[int | None] = mapped_column(BigInteger)

    @property
    def is_verified(self) -> bool:
        return self.email_verified_at is not None
