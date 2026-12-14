import uuid
from typing import Annotated

from pydantic import BaseModel, ConfigDict, Field, StringConstraints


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
