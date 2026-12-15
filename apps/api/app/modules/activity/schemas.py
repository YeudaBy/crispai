"""Activity feed: what people cooked, published and commented on."""

import uuid
from datetime import datetime
from enum import StrEnum

from pydantic import BaseModel, ConfigDict, Field

from app.modules.recipes.schemas import MediaRef
from app.modules.social.reaction_types import ReactionSummary
from app.modules.users.schemas import UserSummary


class ActivityKind(StrEnum):
    COOKED = "cooked"
    PUBLISHED = "published"
    COMMENTED = "commented"


class ActivityScope(StrEnum):
    FOLLOWING = "following"
    EVERYONE = "everyone"


class _Out(BaseModel):
    model_config = ConfigDict(frozen=True)


class ActivityRecipe(_Out):
    id: uuid.UUID
    slug: str
    title: str
    language: str = Field(description="Render the title with this `lang` and its direction.")
    cover: MediaRef | None
    author: UserSummary


class ActivityItem(_Out):
    id: str = Field(description="Stable key for lists: the kind and the id of what happened.")
    kind: ActivityKind
    actor: UserSummary | None = Field(
        description='Who did it. Null when they chose to appear as "someone".'
    )
    recipe: ActivityRecipe
    photo: MediaRef | None = Field(
        description='The "I cooked this" photo. Null for other kinds or when there is none; '
        "clients may fall back to the recipe cover."
    )
    text: str | None = Field(
        description="The cooked note or the comment, cut to 280 characters. Null when empty."
    )
    target_id: uuid.UUID = Field(
        description="What to react to: the cooked post, the comment or the published recipe. "
        "Its reaction target type follows `kind`: cooked_post, comment or recipe."
    )
    reactions: ReactionSummary = Field(default_factory=ReactionSummary)
    created_at: datetime
