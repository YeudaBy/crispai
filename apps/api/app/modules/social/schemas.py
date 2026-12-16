import uuid
from datetime import datetime
from decimal import Decimal
from typing import Annotated, Any
from zoneinfo import ZoneInfo, ZoneInfoNotFoundError

from pydantic import (
    BaseModel,
    ConfigDict,
    Field,
    StringConstraints,
    field_validator,
    model_validator,
)

from app.modules.recipes.domain.units import MeasurementSystem
from app.modules.recipes.schemas import MediaRef
from app.modules.social.models import (
    CollectionVisibility,
    NotificationType,
    ReportReason,
    ReportTarget,
)
from app.modules.social.reaction_types import ReactionEmoji, ReactionSummary
from app.modules.users.schemas import UserSummary

Text = Annotated[str, StringConstraints(strip_whitespace=True)]


class _In(BaseModel):
    model_config = ConfigDict(extra="forbid")


class _Out(BaseModel):
    model_config = ConfigDict(frozen=True)


# ── Relationships ──────────────────────────────────────────────────────────


class Relationship(_Out):
    following: bool = Field(description="You follow this user.")
    followed_by: bool = Field(description="This user follows you.")
    blocked: bool = Field(description="You blocked this user.")


# ── Reactions ──────────────────────────────────────────────────────────────


class ReactionIn(_In):
    emoji: ReactionEmoji


# ── Collections ────────────────────────────────────────────────────────────


class CollectionIn(_In):
    name: Annotated[Text, StringConstraints(min_length=1, max_length=80)]
    description: Annotated[Text, StringConstraints(max_length=500)] | None = None
    visibility: CollectionVisibility = CollectionVisibility.PRIVATE


class CollectionUpdate(_In):
    name: Annotated[Text, StringConstraints(min_length=1, max_length=80)] | None = None
    description: Annotated[Text, StringConstraints(max_length=500)] | None = None
    visibility: CollectionVisibility | None = None


class CollectionOut(_Out):
    id: uuid.UUID
    name: str
    description: str | None
    visibility: CollectionVisibility
    is_default: bool = Field(description='The automatic "Saved" collection.')
    item_count: int
    cover: MediaRef | None
    owner: UserSummary
    contains_recipe: bool | None = Field(
        default=None, description="Set when listing with `recipe_id`: the recipe is in it."
    )
    created_at: datetime
    updated_at: datetime


class SaveState(_Out):
    saved: bool
    save_count: int


class LikeState(_Out):
    liked: bool
    like_count: int


# ── Comments ───────────────────────────────────────────────────────────────


class CommentIn(_In):
    body: Annotated[Text, StringConstraints(min_length=1, max_length=2000)]
    parent_id: uuid.UUID | None = Field(
        default=None, description="Reply to this comment (one level of replies only)."
    )


class CommentUpdate(_In):
    body: Annotated[Text, StringConstraints(min_length=1, max_length=2000)]


class CommentPinIn(_In):
    pinned: bool


class CommentOut(_Out):
    id: uuid.UUID
    recipe_id: uuid.UUID
    parent_id: uuid.UUID | None
    author: UserSummary
    body: str
    is_pinned: bool
    is_recipe_author: bool = Field(description="Written by the recipe's author (badge).")
    can_edit: bool
    can_delete: bool
    edited_at: datetime | None
    created_at: datetime
    reactions: ReactionSummary = Field(default_factory=ReactionSummary)
    replies: list["CommentOut"] = []


# ── Ratings and cooked posts ───────────────────────────────────────────────


class RatingIn(_In):
    stars: Annotated[int, Field(ge=1, le=5)]


class RatingState(_Out):
    rating: int | None = Field(description="Your rating, or null.")
    rating_avg: Decimal | None
    rating_count: int


COOKED_PHOTOS_MAX = 4


class CookedIn(_In):
    note: Annotated[Text, StringConstraints(max_length=1000)] | None = None
    media_id: uuid.UUID | None = Field(
        default=None,
        description="A processed image you uploaded. Older clients; prefer media_ids.",
    )
    media_ids: Annotated[list[uuid.UUID], Field(max_length=COOKED_PHOTOS_MAX)] = Field(
        default_factory=list,
        description=f"Up to {COOKED_PHOTOS_MAX} processed images you uploaded, in order.",
    )
    stars: Annotated[int, Field(ge=1, le=5)] | None = Field(
        default=None,
        description="How it turned out. Also sets your rating of the recipe.",
    )

    @model_validator(mode="after")
    def _photos(self) -> "CookedIn":
        if self.media_id is not None and self.media_ids and self.media_ids[0] != self.media_id:
            raise ValueError("Send media_ids, or media_id alone.")
        if len(set(self.media_ids)) != len(self.media_ids):
            raise ValueError("A photo appears twice.")
        return self

    @property
    def photo_ids(self) -> list[uuid.UUID]:
        if self.media_ids:
            return list(self.media_ids)
        return [self.media_id] if self.media_id is not None else []


class CookedOut(_Out):
    id: uuid.UUID
    recipe_id: uuid.UUID
    user: UserSummary
    note: str | None
    photo: MediaRef | None = Field(description="The first photo, if any.")
    photos: list[MediaRef] = Field(default_factory=list, description="Every photo, in order.")
    stars: int | None = Field(
        default=None, description="The poster's current rating of the recipe, if any."
    )
    created_at: datetime
    reactions: ReactionSummary = Field(default_factory=ReactionSummary)


# ── Cooking sessions ───────────────────────────────────────────────────────


class TimerState(BaseModel):
    model_config = ConfigDict(extra="forbid", frozen=True)

    timer_id: uuid.UUID
    started_at: datetime | None = Field(default=None, description="Null while paused.")
    paused_remaining: Annotated[int, Field(ge=0, le=172_800)] | None = Field(
        default=None, description="Seconds left when paused."
    )


class CookingSessionIn(_In):
    servings: Annotated[Decimal, Field(gt=0, le=1000)] | None = None
    measurement_system: MeasurementSystem | None = None
    current_step_id: uuid.UUID | None = None
    checked_ingredient_ids: Annotated[list[uuid.UUID], Field(max_length=500)] = []
    completed_step_ids: Annotated[list[uuid.UUID], Field(max_length=500)] = []
    timers: Annotated[list[TimerState], Field(max_length=20)] = []


class CookingSessionOut(_Out):
    recipe_id: uuid.UUID
    servings: Decimal | None
    measurement_system: MeasurementSystem | None
    current_step_id: uuid.UUID | None
    checked_ingredient_ids: list[uuid.UUID]
    completed_step_ids: list[uuid.UUID]
    timers: list[TimerState]
    updated_at: datetime


# ── Notifications ──────────────────────────────────────────────────────────


class NotificationOut(_Out):
    id: uuid.UUID
    type: NotificationType
    actor: UserSummary | None
    entity_type: str | None
    entity_id: uuid.UUID | None
    data: dict[str, Any] = Field(
        description="Display data, e.g. `recipe_title`, `recipe_id`, `comment_excerpt`."
    )
    read: bool
    created_at: datetime


class NotificationsReadIn(_In):
    ids: Annotated[list[uuid.UUID], Field(max_length=200)] | None = Field(
        default=None, description="Mark these as read. Omit to mark everything as read."
    )


class UnreadCount(_Out):
    unread: int


class InAppNotificationSettings(BaseModel):
    """Which notification types appear in the in-app list. System messages always do."""

    model_config = ConfigDict(extra="forbid")

    follow: bool = True
    like: bool = True
    comment: bool = True
    reply: bool = True
    mention: bool = True
    fork: bool = True
    cooked: bool = True


class PushNotificationSettings(BaseModel):
    """Which notification types are sent as a push to your phone and browsers. Likes are off by
    default because they come in bursts."""

    model_config = ConfigDict(extra="forbid")

    follow: bool = True
    like: bool = False
    comment: bool = True
    reply: bool = True
    mention: bool = True
    fork: bool = True
    cooked: bool = True


class EmailNotificationSettings(BaseModel):
    """Which notification types are also sent by email. All off by default; account emails
    (verification, password reset) are always sent."""

    model_config = ConfigDict(extra="forbid")

    follow: bool = False
    like: bool = False
    comment: bool = False
    reply: bool = False
    mention: bool = False
    fork: bool = False
    cooked: bool = False


class AnnouncementSettings(BaseModel):
    """News from the Crispi team. Push and email are opt-in."""

    model_config = ConfigDict(extra="forbid")

    in_app: bool = Field(default=True, description="Show announcements in the notification list.")
    push: bool = Field(default=False, description="Send announcements as a push.")
    email: bool = Field(default=False, description="Send announcements by email.")


_HHMM = r"^([01][0-9]|2[0-3]):[0-5][0-9]$"


class QuietHours(BaseModel):
    """No pushes between `start` and `end` (local time in `time_zone`). Pushes due in that window
    are sent when it ends; the in-app list is not affected."""

    model_config = ConfigDict(extra="forbid")

    enabled: bool = False
    start: Annotated[str, StringConstraints(pattern=_HHMM)] = Field(
        default="22:00", description="HH:MM, 24-hour clock."
    )
    end: Annotated[str, StringConstraints(pattern=_HHMM)] = Field(
        default="08:00", description="HH:MM, 24-hour clock. May be earlier than `start`."
    )
    time_zone: Annotated[str, StringConstraints(min_length=1, max_length=64)] = Field(
        default="Asia/Jerusalem", description="IANA time zone name."
    )

    @field_validator("time_zone")
    @classmethod
    def _known_zone(cls, value: str) -> str:
        try:
            ZoneInfo(value)
        except (ZoneInfoNotFoundError, ValueError) as exc:
            raise ValueError("Unknown time zone.") from exc
        return value


class NotificationSettings(BaseModel):
    model_config = ConfigDict(
        extra="forbid",
        json_schema_extra={
            "examples": [{"in_app": {"like": False}, "announcements": {"push": True}}]
        },
    )

    in_app: InAppNotificationSettings = Field(default_factory=InAppNotificationSettings)
    push: PushNotificationSettings = Field(default_factory=PushNotificationSettings)
    email: EmailNotificationSettings = Field(default_factory=EmailNotificationSettings)
    announcements: AnnouncementSettings = Field(default_factory=AnnouncementSettings)
    quiet_hours: QuietHours = Field(default_factory=QuietHours)


# ── Reports ────────────────────────────────────────────────────────────────


class ReportIn(_In):
    target_type: ReportTarget
    target_id: uuid.UUID
    reason: ReportReason
    details: Annotated[Text, StringConstraints(max_length=2000)] | None = None
    urgent: bool = Field(
        default=False,
        description="Someone may get hurt, or it can't wait. Staff get an email about it.",
    )


class ReportOut(_Out):
    id: uuid.UUID
    status: str
    created_at: datetime
