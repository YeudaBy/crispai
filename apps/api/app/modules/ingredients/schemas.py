import uuid
from datetime import datetime
from enum import StrEnum
from typing import Annotated

from pydantic import BaseModel, ConfigDict, Field, StringConstraints

from app.modules.users.schemas import UserSummary


class _Out(BaseModel):
    model_config = ConfigDict(frozen=True)


class IngredientRef(_Out):
    """A catalog ingredient, as shown next to a recipe line or in a picker."""

    id: uuid.UUID
    slug: str
    name: str
    name_plural: str | None = Field(description="Plural name, when the language has one.")
    category: str | None = Field(description="Category code, e.g. `vegetables`.")
    image_url: str | None = Field(
        description="Drawing of the ingredient, or of its family or category. Null: none yet."
    )
    pending: bool = Field(
        default=False,
        description="Added by you and waiting for staff approval. Only you see it until then.",
    )


class IngredientCategoryOut(_Out):
    code: str
    name: str
    image_url: str | None


class AllergenOut(_Out):
    code: str
    name: str


class IngredientDetail(IngredientRef):
    parent: IngredientRef | None = Field(description='The family, e.g. "flour" for bread flour.')
    children: list[IngredientRef] = Field(description="Kinds of this ingredient.")
    aliases: list[str] = Field(description="Other names people write, in any language.")
    allergens: list[AllergenOut]
    default_unit_code: str | None = Field(description="The unit recipes usually use.")


class IngredientMatchIn(BaseModel):
    model_config = ConfigDict(extra="forbid")

    names: Annotated[
        list[Annotated[str, StringConstraints(max_length=300)]],
        Field(min_length=1, max_length=200, description="Ingredient names, one per line."),
    ]


class IngredientMatchOut(_Out):
    text: str
    ingredient: IngredientRef | None
    confidence: float | None = Field(description="0–1. Null when nothing matched.")


IngredientName = Annotated[
    str, StringConstraints(strip_whitespace=True, min_length=1, max_length=80)
]


class IngredientSuggestIn(BaseModel):
    """A new ingredient an author wants to link a line to."""

    model_config = ConfigDict(extra="forbid")

    name: IngredientName
    category: str | None = Field(default=None, description="Category code, if the author knows.")


class SuggestionStatus(StrEnum):
    PENDING = "pending"
    ACTIVE = "active"
    REJECTED = "rejected"


class AdminIngredientSuggestion(_Out):
    """An ingredient an author added, for the staff review queue."""

    id: uuid.UUID
    slug: str
    names: dict[str, str]
    category: str | None
    status: SuggestionStatus
    created_at: datetime
    created_by: UserSummary | None
    lines: int = Field(description="Recipe lines linked to it.")
    similar: list[IngredientRef] = Field(description="Catalog ingredients with a close name.")


class ApproveSuggestionIn(BaseModel):
    """Staff may fix the names and category while approving."""

    model_config = ConfigDict(extra="forbid")

    name_he: IngredientName | None = None
    name_en: IngredientName | None = None
    category: str | None = None
    parent_id: uuid.UUID | None = Field(
        default=None, description='The family, e.g. "flour" for a new kind of flour.'
    )


class RejectSuggestionIn(BaseModel):
    model_config = ConfigDict(extra="forbid")

    merge_into_id: uuid.UUID | None = Field(
        default=None,
        description="An existing catalog ingredient that means the same. Lines that used the "
        "suggestion are linked to it. Without it they lose their link.",
    )
