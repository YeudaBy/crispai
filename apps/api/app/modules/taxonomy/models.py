"""Catalogs managed by staff (admin console). Localized names are `{locale: text}`."""

import uuid
from decimal import Decimal
from typing import Any

from sqlalchemy import ARRAY, Boolean, CheckConstraint, ForeignKey, Integer, Numeric, String, Text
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
    """One ingredient people cook with ("flour", "olive oil").

    The shipped list comes from `app/modules/ingredients/catalog.csv` (synced on deploy).
    `names` and `plural_names` are `{locale: text}`; `aliases` hold other ways people
    write it, in any language. `external_refs` keeps ids in outside datasets, such as
    `{"off": "en:flour"}` for Open Food Facts.
    """

    __tablename__ = "ingredients"
    __table_args__ = (
        CheckConstraint(
            "status IN ('active', 'pending', 'rejected')", name="ingredient_status_values"
        ),
    )

    slug: Mapped[str] = mapped_column(String(96), unique=True)
    names: Mapped[LocalizedNames] = mapped_column(JSONB)
    plural_names: Mapped[LocalizedNames] = mapped_column(JSONB, default=dict, server_default="{}")
    aliases: Mapped[list[str]] = mapped_column(ARRAY(Text), default=list, server_default="{}")
    parent_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("ingredients.id", ondelete="SET NULL"), index=True
    )
    category: Mapped[str | None] = mapped_column(String(32))
    default_unit_code: Mapped[str | None] = mapped_column(
        ForeignKey("units.code", ondelete="SET NULL")
    )
    allergens: Mapped[list[str]] = mapped_column(ARRAY(Text), default=list, server_default="{}")
    external_refs: Mapped[dict[str, Any]] = mapped_column(JSONB, default=dict, server_default="{}")
    status: Mapped[str] = mapped_column(String(16), default="active", server_default="active")
    created_by_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL")
    )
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
