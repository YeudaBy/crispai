"""Reaction types shared by the social and recipe schemas (no app imports, so both can use
them without an import cycle)."""

from enum import StrEnum

from pydantic import BaseModel, ConfigDict, Field


class ReactionEmoji(StrEnum):
    """A fixed set, stored by name; clients draw the emoji."""

    HEART = "heart"  # ❤️
    YUM = "yum"  # 😋
    FIRE = "fire"  # 🔥
    CLAP = "clap"  # 👏
    LAUGH = "laugh"  # 😂
    WOW = "wow"  # 😮


class ReactionCount(BaseModel):
    model_config = ConfigDict(frozen=True)

    emoji: ReactionEmoji
    count: int


class ReactionSummary(BaseModel):
    """Who reacted how. `heart` ❤️, `yum` 😋, `fire` 🔥, `clap` 👏, `laugh` 😂, `wow` 😮."""

    model_config = ConfigDict(frozen=True)

    counts: list[ReactionCount] = Field(
        default=[], description="Only emoji someone chose, the most chosen first."
    )
    mine: ReactionEmoji | None = Field(default=None, description="Your reaction, if any.")
