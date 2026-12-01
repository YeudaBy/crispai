import uuid
from datetime import datetime
from typing import Annotated

from pydantic import BaseModel, ConfigDict, Field, StringConstraints

Text = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=300)]


class ShoppingItemIn(BaseModel):
    model_config = ConfigDict(extra="forbid")

    text: Text = Field(description='What to buy, e.g. "2 כוסות קמח".')
    recipe_id: uuid.UUID | None = Field(default=None, description="The recipe it is for.")


class ShoppingItemsIn(BaseModel):
    model_config = ConfigDict(extra="forbid")

    items: Annotated[list[ShoppingItemIn], Field(min_length=1, max_length=100)]


class ShoppingItemUpdate(BaseModel):
    model_config = ConfigDict(extra="forbid")

    checked: bool | None = None
    text: Text | None = None


class ShoppingItemOut(BaseModel):
    model_config = ConfigDict(frozen=True)

    id: uuid.UUID
    text: str
    recipe_id: uuid.UUID | None
    recipe_title: str | None
    checked: bool
    created_at: datetime
