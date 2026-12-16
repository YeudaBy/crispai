"""Social layer tables (docs/data-model.md § Social, § Trust and safety)."""

import uuid
from datetime import datetime
from decimal import Decimal
from enum import StrEnum
from typing import Any

from sqlalchemy import (
    ARRAY,
    Boolean,
    CheckConstraint,
    DateTime,
    ForeignKey,
    Index,
    Integer,
    Numeric,
    SmallInteger,
    String,
    Text,
    Uuid,
    func,
)
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column

from app.core.clock import now
from app.db.base import Base, SoftDeleteMixin, TimestampMixin, UUIDPrimaryKeyMixin, str_enum
from app.modules.recipes.domain.units import MeasurementSystem
from app.modules.recipes.models import ModerationState
from app.modules.social.reaction_types import ReactionEmoji


def _created_at() -> Mapped[datetime]:
    return mapped_column(DateTime(timezone=True), server_default=func.now(), default=now)


def _user_fk(*, primary_key: bool = False) -> Mapped[uuid.UUID]:
    return mapped_column(ForeignKey("users.id", ondelete="CASCADE"), primary_key=primary_key)


def _recipe_fk(*, primary_key: bool = False) -> Mapped[uuid.UUID]:
    return mapped_column(ForeignKey("recipes.id", ondelete="CASCADE"), primary_key=primary_key)


class Follow(Base):
    __tablename__ = "follows"
    __table_args__ = (
        CheckConstraint("follower_id <> followee_id", name="not_self"),
        Index(None, "followee_id", "created_at"),
    )

    follower_id: Mapped[uuid.UUID] = _user_fk(primary_key=True)
    followee_id: Mapped[uuid.UUID] = _user_fk(primary_key=True)
    created_at: Mapped[datetime] = _created_at()


class Block(Base):
    __tablename__ = "blocks"
    __table_args__ = (
        CheckConstraint("blocker_id <> blocked_id", name="not_self"),
        Index(None, "blocked_id"),
    )

    blocker_id: Mapped[uuid.UUID] = _user_fk(primary_key=True)
    blocked_id: Mapped[uuid.UUID] = _user_fk(primary_key=True)
    created_at: Mapped[datetime] = _created_at()


class Like(Base):
    __tablename__ = "likes"
    __table_args__ = (Index(None, "recipe_id"),)

    user_id: Mapped[uuid.UUID] = _user_fk(primary_key=True)
    recipe_id: Mapped[uuid.UUID] = _recipe_fk(primary_key=True)
    created_at: Mapped[datetime] = _created_at()


class SwipeAction(StrEnum):
    SAVE = "save"
    SKIP = "skip"


class RecipeSwipe(Base):
    """One decision per person per recipe in "מה בא לי?". A save also lives in the default
    collection; a skip hides the recipe from that person's deck for a while."""

    __tablename__ = "recipe_swipes"
    __table_args__ = (Index(None, "user_id", "created_at"),)

    user_id: Mapped[uuid.UUID] = _user_fk(primary_key=True)
    recipe_id: Mapped[uuid.UUID] = _recipe_fk(primary_key=True)
    action: Mapped[SwipeAction] = mapped_column(str_enum(SwipeAction))
    created_at: Mapped[datetime] = _created_at()


class ReactionTarget(StrEnum):
    RECIPE = "recipe"
    COMMENT = "comment"  # replies are comments too
    COOKED_POST = "cooked_post"


class Reaction(Base):
    """One emoji per person per recipe, comment or cooked post. Choosing another replaces it."""

    __tablename__ = "reactions"
    __table_args__ = (Index(None, "target_type", "target_id"),)

    user_id: Mapped[uuid.UUID] = _user_fk(primary_key=True)
    target_type: Mapped[ReactionTarget] = mapped_column(str_enum(ReactionTarget), primary_key=True)
    target_id: Mapped[uuid.UUID] = mapped_column(Uuid, primary_key=True)
    emoji: Mapped[ReactionEmoji] = mapped_column(str_enum(ReactionEmoji))
    created_at: Mapped[datetime] = _created_at()


class CollectionVisibility(StrEnum):
    PRIVATE = "private"
    PUBLIC = "public"


class Collection(UUIDPrimaryKeyMixin, TimestampMixin, SoftDeleteMixin, Base):
    __tablename__ = "collections"
    __table_args__ = (
        CheckConstraint("char_length(name) BETWEEN 1 AND 80", name="name_length"),
        Index(None, "owner_id", "created_at"),
        # One default "Saved" collection per user.
        Index(
            "uq_collections_default",
            "owner_id",
            unique=True,
            postgresql_where="is_default AND deleted_at IS NULL",
        ),
    )

    owner_id: Mapped[uuid.UUID] = _user_fk()
    name: Mapped[str] = mapped_column(Text)
    description: Mapped[str | None] = mapped_column(Text)
    visibility: Mapped[CollectionVisibility] = mapped_column(
        str_enum(CollectionVisibility), default=CollectionVisibility.PRIVATE
    )
    cover_media_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("media.id", ondelete="SET NULL")
    )
    item_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    is_default: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false")


class CollectionItem(Base):
    __tablename__ = "collection_items"
    __table_args__ = (Index(None, "recipe_id"),)

    collection_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("collections.id", ondelete="CASCADE"), primary_key=True
    )
    recipe_id: Mapped[uuid.UUID] = _recipe_fk(primary_key=True)
    added_at: Mapped[datetime] = _created_at()
    note: Mapped[str | None] = mapped_column(Text)


class Comment(UUIDPrimaryKeyMixin, TimestampMixin, SoftDeleteMixin, Base):
    __tablename__ = "comments"
    __table_args__ = (
        CheckConstraint("char_length(body) BETWEEN 1 AND 2000", name="body_length"),
        Index(None, "recipe_id", "created_at"),
        Index(None, "parent_id"),
    )

    recipe_id: Mapped[uuid.UUID] = _recipe_fk()
    author_id: Mapped[uuid.UUID] = _user_fk()
    parent_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("comments.id", ondelete="CASCADE")
    )
    body: Mapped[str] = mapped_column(Text)
    is_pinned: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false")
    edited_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    moderation_state: Mapped[ModerationState] = mapped_column(
        str_enum(ModerationState), default=ModerationState.OK, server_default="ok"
    )
    like_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")


class Rating(Base):
    __tablename__ = "ratings"
    __table_args__ = (
        CheckConstraint("stars BETWEEN 1 AND 5", name="stars_range"),
        Index(None, "recipe_id"),
    )

    user_id: Mapped[uuid.UUID] = _user_fk(primary_key=True)
    recipe_id: Mapped[uuid.UUID] = _recipe_fk(primary_key=True)
    stars: Mapped[int] = mapped_column(SmallInteger)
    created_at: Mapped[datetime] = _created_at()
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), default=now, onupdate=now
    )


class CookedPost(UUIDPrimaryKeyMixin, SoftDeleteMixin, Base):
    __tablename__ = "cooked_posts"
    __table_args__ = (
        CheckConstraint("char_length(note) <= 1000", name="note_length"),
        Index(None, "recipe_id", "created_at"),
        Index(None, "user_id", "created_at"),
    )

    recipe_id: Mapped[uuid.UUID] = _recipe_fk()
    user_id: Mapped[uuid.UUID] = _user_fk()
    media_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("media.id", ondelete="SET NULL"))
    note: Mapped[str | None] = mapped_column(Text)
    moderation_state: Mapped[ModerationState] = mapped_column(
        str_enum(ModerationState), default=ModerationState.OK, server_default="ok"
    )
    created_at: Mapped[datetime] = _created_at()


class CookingSession(Base):
    __tablename__ = "cooking_sessions"

    user_id: Mapped[uuid.UUID] = _user_fk(primary_key=True)
    recipe_id: Mapped[uuid.UUID] = _recipe_fk(primary_key=True)
    servings: Mapped[Decimal | None] = mapped_column(Numeric(10, 3))
    measurement_system: Mapped[MeasurementSystem | None] = mapped_column(
        str_enum(MeasurementSystem)
    )
    current_step_id: Mapped[uuid.UUID | None] = mapped_column(Uuid)
    checked_ingredient_ids: Mapped[list[uuid.UUID]] = mapped_column(
        ARRAY(Uuid), default=list, server_default="{}"
    )
    completed_step_ids: Mapped[list[uuid.UUID]] = mapped_column(
        ARRAY(Uuid), default=list, server_default="{}"
    )
    timers: Mapped[list[dict[str, Any]]] = mapped_column(JSONB, default=list, server_default="[]")
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), default=now, onupdate=now
    )


class NotificationType(StrEnum):
    FOLLOW = "follow"
    LIKE = "like"
    COMMENT = "comment"
    REPLY = "reply"
    FORK = "fork"
    COOKED = "cooked"
    MENTION = "mention"
    SYSTEM = "system"


class Notification(UUIDPrimaryKeyMixin, Base):
    __tablename__ = "notifications"
    __table_args__ = (Index(None, "user_id", "created_at"),)

    user_id: Mapped[uuid.UUID] = _user_fk()
    type: Mapped[NotificationType] = mapped_column(str_enum(NotificationType))
    actor_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"))
    entity_type: Mapped[str | None] = mapped_column(String(32))
    entity_id: Mapped[uuid.UUID | None] = mapped_column(Uuid)
    data: Mapped[dict[str, Any]] = mapped_column(JSONB, default=dict, server_default="{}")
    read_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = _created_at()


class UserPreferences(Base):
    """Per-user settings (docs/data-model.md `user_preferences`). One row per user, created on the
    first change; a missing row means the defaults."""

    __tablename__ = "user_preferences"

    user_id: Mapped[uuid.UUID] = _user_fk(primary_key=True)
    # {"in_app"|"push"|"email": {"<notification type>": bool}, "announcements": {...},
    # "quiet_hours": {...}}. Missing values take the defaults in social/schemas.py.
    notification_settings: Mapped[dict[str, Any]] = mapped_column(
        JSONB, default=dict, server_default="{}"
    )
    cooking_mode_settings: Mapped[dict[str, Any]] = mapped_column(
        JSONB, default=dict, server_default="{}"
    )
    feed_settings: Mapped[dict[str, Any]] = mapped_column(JSONB, default=dict, server_default="{}")
    # Secret in the unsubscribe link of notification emails; made on the first such email.
    email_unsubscribe_token: Mapped[str | None] = mapped_column(String(64), unique=True)
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), default=now, onupdate=now
    )


class ReportTarget(StrEnum):
    RECIPE = "recipe"
    COMMENT = "comment"
    USER = "user"
    COOKED_POST = "cooked_post"


class ReportReason(StrEnum):
    SPAM = "spam"
    ABUSE = "abuse"
    COPYRIGHT = "copyright"
    DANGEROUS = "dangerous"
    NSFW = "nsfw"
    OTHER = "other"


class ReportStatus(StrEnum):
    OPEN = "open"
    IN_REVIEW = "in_review"
    ACTIONED = "actioned"
    DISMISSED = "dismissed"


class Report(UUIDPrimaryKeyMixin, Base):
    __tablename__ = "reports"
    __table_args__ = (
        CheckConstraint("char_length(details) <= 2000", name="details_length"),
        Index(None, "status", "created_at"),
        Index(None, "target_type", "target_id"),
    )

    reporter_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL")
    )
    target_type: Mapped[ReportTarget] = mapped_column(str_enum(ReportTarget))
    target_id: Mapped[uuid.UUID] = mapped_column(Uuid)
    reason: Mapped[ReportReason] = mapped_column(str_enum(ReportReason))
    details: Mapped[str | None] = mapped_column(Text)
    # The reporter says someone may get hurt or it can't wait: staff get an email and the
    # report goes to the top of the queue.
    urgent: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false")
    status: Mapped[ReportStatus] = mapped_column(
        str_enum(ReportStatus), default=ReportStatus.OPEN, server_default="open"
    )
    assignee_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL")
    )
    resolution_note: Mapped[str | None] = mapped_column(Text)
    resolved_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = _created_at()
