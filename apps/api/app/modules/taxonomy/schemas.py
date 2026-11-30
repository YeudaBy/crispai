import uuid
from decimal import Decimal

from pydantic import BaseModel, ConfigDict

from app.modules.recipes.domain.units import Dimension, UnitSystem


class _Out(BaseModel):
    model_config = ConfigDict(frozen=True)


class UnitOut(_Out):
    code: str
    dimension: Dimension
    system: UnitSystem
    to_base_factor: Decimal | None
    name: str
    name_plural: str
    aliases: list[str]


class CategoryOut(_Out):
    id: uuid.UUID
    slug: str
    name: str


class CuisineOut(_Out):
    id: uuid.UUID
    slug: str
    name: str


class DietaryFlagOut(_Out):
    code: str
    name: str


class TagOut(_Out):
    slug: str
    name: str
    usage_count: int
