"""Catalogs managed by staff (admin console). Localized names are `{locale: text}`."""

import uuid
from decimal import Decimal
from typing import Any

from sqlalchemy import ARRAY, Boolean, ForeignKey, Integer, Numeric, String, Text
from sqlalchemy.dialects.postgresql import CITEXT, JSONB
from sqlalchemy.orm import Mapped, mapped_column

from app.db.base import Base, TimestampMixin, UUIDPrimaryKeyMixin, str_enum
from app.modules.recipes.domain.units import Dimension, UnitSystem

LocalizedNames = dict[str, Any]


class Category(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    __tablename__ = "categories"

    slug: Mapped[str] = mapped_column(String(64), unique=True)
    names: Mapped[LocalizedNames] = mapped_column(JSONB)
    icon_media_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("media.id", ondelete="SET NULL")
    )
    position: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")


class Cuisine(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    __tablename__ = "cuisines"

    slug: Mapped[str] = mapped_column(String(64), unique=True)
    names: Mapped[LocalizedNames] = mapped_column(JSONB)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")


class Tag(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    __tablename__ = "tags"

    slug: Mapped[str] = mapped_column(CITEXT, unique=True)
    name: Mapped[str] = mapped_column(Text)
    usage_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    is_blocked: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false")
    merged_into_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("tags.id", ondelete="SET NULL")
    )


class DietaryFlag(TimestampMixin, Base):
    __tablename__ = "dietary_flags"

    code: Mapped[str] = mapped_column(String(32), primary_key=True)
    names: Mapped[LocalizedNames] = mapped_column(JSONB)
    position: Mapped[int] = mapped_column(Integer, default=0, server_default="0")


class UnitRow(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Seeded from `recipes.domain.units.UNITS` (the code registry is the source of truth)."""

    __tablename__ = "units"

    code: Mapped[str] = mapped_column(String(16), unique=True)
    names: Mapped[LocalizedNames] = mapped_column(JSONB)
    aliases: Mapped[list[str]] = mapped_column(ARRAY(Text), default=list, server_default="{}")
    dimension: Mapped[Dimension] = mapped_column(str_enum(Dimension))
    system: Mapped[UnitSystem] = mapped_column(str_enum(UnitSystem))
    to_base_factor: Mapped[Decimal | None] = mapped_column(Numeric(18, 9))


class IngredientCatalog(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    __tablename__ = "ingredients"

    slug: Mapped[str] = mapped_column(String(96), unique=True)
    names: Mapped[LocalizedNames] = mapped_column(JSONB)
    aliases: Mapped[list[str]] = mapped_column(ARRAY(Text), default=list, server_default="{}")
    density_g_per_ml: Mapped[Decimal | None] = mapped_column(Numeric(8, 4))
    aisle: Mapped[str | None] = mapped_column(String(64))
    nutrition: Mapped[dict[str, Any] | None] = mapped_column(JSONB)


class Equipment(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    __tablename__ = "equipment"

    slug: Mapped[str] = mapped_column(String(96), unique=True)
    names: Mapped[LocalizedNames] = mapped_column(JSONB)
    icon_media_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("media.id", ondelete="SET NULL")
    )
