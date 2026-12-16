from datetime import datetime
from typing import Annotated, Literal

from pydantic import BaseModel, ConfigDict, Field

Diet = Literal["omnivore", "pescatarian", "vegetarian", "vegan"]
Kosher = Literal["none", "kosher", "kosher_separate"]


class FoodPreferences(BaseModel):
    """What you don't eat. Only you can see it."""

    model_config = ConfigDict(frozen=True)

    diet: Diet = Field(description="The strictest diet you keep. omnivore = no limit.")
    kosher: Kosher = Field(
        description="none, kosher (no non-kosher ingredients) or kosher_separate "
        "(also no meat and dairy together)."
    )
    allergens: list[str] = Field(
        description="Allergen codes from /v1/taxonomy/allergens. Shellfish only counts when "
        "kosher is none, since a kosher kitchen has none anyway."
    )
    hide_unsuitable: bool = Field(
        description="Leave unsuitable recipes out of lists. When false they stay, with a mark."
    )
    asked_at: datetime | None = Field(
        description="When you answered or skipped the question. Null: never asked."
    )


class FoodPreferencesIn(BaseModel):
    model_config = ConfigDict(extra="forbid")

    diet: Diet = "omnivore"
    kosher: Kosher = "none"
    allergens: Annotated[list[str], Field(max_length=20)] = []
    hide_unsuitable: bool = False


class AllergenInfo(BaseModel):
    model_config = ConfigDict(frozen=True)

    code: str
    name: str
    kind: Literal["allergen", "sensitivity"] = Field(
        description="allergen = on the food-label list; sensitivity = something else people "
        "avoid (favism)."
    )
