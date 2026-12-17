import uuid
from datetime import datetime
from typing import Annotated, Literal

from pydantic import AnyHttpUrl, BaseModel, BeforeValidator, ConfigDict, Field, StringConstraints

from app.modules.recipes.domain.units import MeasurementSystem
from app.modules.users.default_avatars import DefaultAvatar
from app.modules.users.models import HANDLE_PATTERN, ActivityVisibility, Role, VerificationKind


def _normalize_handle(value: object) -> object:
    return value.strip().lstrip("@").lower() if isinstance(value, str) else value


Handle = Annotated[
    str,
    BeforeValidator(_normalize_handle),
    StringConstraints(pattern=HANDLE_PATTERN),
    Field(description="Unique public handle: 3–30 of a–z, 0–9, _", examples=["yeuda_cooks"]),
]
DisplayName = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=60)]
Locale = Annotated[str, Field(pattern=r"^(en|he)$", description="UI language.", examples=["he"])]


class ProfileLink(BaseModel):
    model_config = ConfigDict(extra="forbid", frozen=True)

    label: Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=40)]
    url: AnyHttpUrl


class UserSummary(BaseModel):
    """Compact public representation (authors, commenters)."""

    model_config = ConfigDict(from_attributes=True, frozen=True)

    id: uuid.UUID
    handle: str
    display_name: str
    avatar_url: str | None = None
    default_avatar: DefaultAvatar = Field(
        description="The drawing to show when `avatar_url` is null: the user's pick, or one "
        "assigned from the user id. Drawings: packages/default-avatars."
    )
    is_verified_creator: bool = Field(
        description="Kept for older clients. True when `verification_kind` is set."
    )
    verification_kind: VerificationKind | None = Field(
        default=None,
        description="The badge staff granted: `chef` for a professional chef, `creator` for "
        "a recipe creator. Null when the account has no badge.",
    )


class UserProfile(UserSummary):
    banner_url: str | None = Field(
        default=None, description="A wide photo (about 3:1) for the top of the profile page."
    )
    bio: str | None
    links: list[ProfileLink]
    recipe_count: int
    follower_count: int
    following_count: int
    activity_visibility: ActivityVisibility = Field(
        description="Who sees what this user cooks, publishes and comments in the activity feed: "
        "`public` (everyone, with their name), `followers` (only people who follow them) or "
        '`anonymous` (everyone, as "someone"). Followers only until they change it. Clients use '
        "it to show the profile's activity tab, a locked card, or no tab at all."
    )
    created_at: datetime


SignInMethod = Literal["password", "google", "apple"]


class Me(UserProfile):
    email: str
    email_verified: bool
    role: Role
    locale: str
    measurement_system: MeasurementSystem
    sign_in_methods: list[SignInMethod] = Field(
        description=(
            "How this account can sign in. Without `password` there is no password to change, "
            "so clients hide that form."
        ),
    )


class MeUpdate(BaseModel):
    """Partial update (JSON Merge Patch semantics: omitted fields are unchanged)."""

    model_config = ConfigDict(extra="forbid")

    handle: Handle | None = None
    display_name: DisplayName | None = None
    bio: Annotated[str, StringConstraints(strip_whitespace=True, max_length=500)] | None = None
    links: Annotated[list[ProfileLink], Field(max_length=5)] | None = None
    locale: Locale | None = None
    measurement_system: MeasurementSystem | None = None
    activity_visibility: ActivityVisibility | None = None
    avatar_media_id: uuid.UUID | None = Field(
        default=None, description="A processed image you uploaded; null removes the avatar."
    )
    default_avatar: DefaultAvatar | None = Field(
        default=None,
        description="The drawing shown when you have no photo; null goes back to the assigned one.",
    )
    banner_media_id: uuid.UUID | None = Field(
        default=None,
        description="A processed wide image you uploaded for your profile page; null removes it.",
    )
