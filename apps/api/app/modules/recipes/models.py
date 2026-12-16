"""The recipe aggregate. Children are owned by the recipe (cascade delete-orphan) and
ordered by `position`; ids of children are stable across edits."""

import uuid
from datetime import datetime
from decimal import Decimal
from enum import StrEnum
from typing import TYPE_CHECKING, Any

from sqlalchemy import (
    ARRAY,
    REAL,
    Boolean,
    CheckConstraint,
    Column,
    DateTime,
    ForeignKey,
    Index,
    Integer,
    Numeric,
    SmallInteger,
    String,
    Table,
    Text,
    UniqueConstraint,
)
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.base import Base, SoftDeleteMixin, TimestampMixin, UUIDPrimaryKeyMixin, str_enum

if TYPE_CHECKING:
    from app.modules.taxonomy.models import Category, Tag


class Visibility(StrEnum):
    PUBLIC = "public"
    UNLISTED = "unlisted"
    PRIVATE = "private"


class RecipeStatus(StrEnum):
    DRAFT = "draft"
    PUBLISHED = "published"
    ARCHIVED = "archived"


class ModerationState(StrEnum):
    OK = "ok"
    HIDDEN = "hidden"
    UNDER_REVIEW = "under_review"


class Difficulty(StrEnum):
    EASY = "easy"
    MEDIUM = "medium"
    HARD = "hard"


class SourceType(StrEnum):
    ORIGINAL = "original"
    URL = "url"
    BOOK = "book"
    OTHER = "other"


recipe_tags = Table(
    "recipe_tags",
    Base.metadata,
    Column("recipe_id", ForeignKey("recipes.id", ondelete="CASCADE"), primary_key=True),
    Column("tag_id", ForeignKey("tags.id", ondelete="CASCADE"), primary_key=True, index=True),
)

recipe_categories = Table(
    "recipe_categories",
    Base.metadata,
    Column("recipe_id", ForeignKey("recipes.id", ondelete="CASCADE"), primary_key=True),
    Column(
        "category_id", ForeignKey("categories.id", ondelete="CASCADE"), primary_key=True, index=True
    ),
)

step_ingredient_refs = Table(
    "step_ingredient_refs",
    Base.metadata,
    Column("step_id", ForeignKey("recipe_steps.id", ondelete="CASCADE"), primary_key=True),
    Column(
        "ingredient_id",
        ForeignKey("recipe_ingredients.id", ondelete="CASCADE"),
        primary_key=True,
        index=True,
    ),
)


class Recipe(UUIDPrimaryKeyMixin, TimestampMixin, SoftDeleteMixin, Base):
    __tablename__ = "recipes"
    __table_args__ = (
        CheckConstraint("char_length(title) BETWEEN 1 AND 120", name="title_length"),
        CheckConstraint("servings_amount > 0", name="servings_positive"),
        Index(None, "author_id", "created_at"),
        Index(
            "ix_recipes_public_feed",
            "published_at",
            postgresql_where="status = 'published' AND visibility = 'public' "
            "AND moderation_state = 'ok' AND deleted_at IS NULL",
        ),
        Index("ix_recipes_dietary_flags", "dietary_flags", postgresql_using="gin"),
        Index("ix_recipes_allergens", "allergens", postgresql_using="gin"),
        Index(
            "ix_recipes_search_text_trgm",
            "search_text",
            postgresql_using="gin",
            postgresql_ops={"search_text": "gin_trgm_ops"},
        ),
    )

    author_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"))
    slug: Mapped[str] = mapped_column(String(140))
    title: Mapped[str] = mapped_column(Text)
    description: Mapped[str | None] = mapped_column(Text)
    language: Mapped[str] = mapped_column(String(16))
    cover_media_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("media.id", ondelete="SET NULL")
    )
    servings_amount: Mapped[Decimal] = mapped_column(Numeric(10, 3), default=Decimal(4))
    servings_unit: Mapped[str] = mapped_column(String(40), default="servings")
    prep_minutes: Mapped[int | None] = mapped_column(Integer)
    cook_minutes: Mapped[int | None] = mapped_column(Integer)
    rest_minutes: Mapped[int | None] = mapped_column(Integer)
    difficulty: Mapped[Difficulty | None] = mapped_column(str_enum(Difficulty))
    cuisine_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("cuisines.id", ondelete="SET NULL")
    )
    dietary_flags: Mapped[list[str]] = mapped_column(
        ARRAY(String(32)), default=list, server_default="{}"
    )
    # Worked out from the catalog-linked ingredients (app.modules.food_prefs.facts).
    allergens: Mapped[list[str]] = mapped_column(
        ARRAY(String(32)), default=list, server_default="{}"
    )
    diet_level: Mapped[str | None] = mapped_column(String(16))
    kosher_class: Mapped[str | None] = mapped_column(String(16))
    tips: Mapped[str | None] = mapped_column(Text)
    links: Mapped[list[dict[str, Any]]] = mapped_column(
        JSONB, default=list, server_default="[]", doc="Social posts and videos: [{url}]."
    )
    source_type: Mapped[SourceType] = mapped_column(
        str_enum(SourceType), default=SourceType.ORIGINAL, server_default="original"
    )
    source_url: Mapped[str | None] = mapped_column(Text)
    source_name: Mapped[str | None] = mapped_column(Text)
    visibility: Mapped[Visibility] = mapped_column(
        str_enum(Visibility), default=Visibility.PRIVATE, server_default="private"
    )
    status: Mapped[RecipeStatus] = mapped_column(
        str_enum(RecipeStatus), default=RecipeStatus.DRAFT, server_default="draft"
    )
    moderation_state: Mapped[ModerationState] = mapped_column(
        str_enum(ModerationState), default=ModerationState.OK, server_default="ok"
    )
    is_featured: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false")
    forked_from_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("recipes.id", ondelete="SET NULL")
    )
    forked_from_revision_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("recipe_revisions.id", ondelete="SET NULL", use_alter=True)
    )
    version: Mapped[int] = mapped_column(Integer, default=1, server_default="1")
    published_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))

    like_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    save_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    comment_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    cooked_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    fork_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    view_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    rating_avg: Mapped[Decimal | None] = mapped_column(Numeric(3, 2))
    rating_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    search_text: Mapped[str] = mapped_column(
        Text,
        default="",
        server_default="",
        doc="Title, description, tags and ingredients, lower-cased, for search (pg_trgm index).",
    )

    ingredient_sections: Mapped[list["IngredientSection"]] = relationship(
        order_by="IngredientSection.position",
        cascade="all, delete-orphan",
        lazy="raise",
    )
    step_sections: Mapped[list["StepSection"]] = relationship(
        order_by="StepSection.position", cascade="all, delete-orphan", lazy="raise"
    )
    equipment: Mapped[list["RecipeEquipment"]] = relationship(
        order_by="RecipeEquipment.position", cascade="all, delete-orphan", lazy="raise"
    )
    gallery: Mapped[list["RecipeMedia"]] = relationship(
        order_by="RecipeMedia.position", cascade="all, delete-orphan", lazy="raise"
    )
    categories: Mapped[list["Category"]] = relationship(secondary=recipe_categories, lazy="raise")
    tags: Mapped[list["Tag"]] = relationship(secondary=recipe_tags, lazy="raise")


class IngredientSection(UUIDPrimaryKeyMixin, Base):
    __tablename__ = "recipe_ingredient_sections"

    recipe_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("recipes.id", ondelete="CASCADE"), index=True
    )
    title: Mapped[str | None] = mapped_column(Text)
    position: Mapped[int] = mapped_column(SmallInteger)

    items: Mapped[list["RecipeIngredient"]] = relationship(
        order_by="RecipeIngredient.position", cascade="all, delete-orphan", lazy="raise"
    )


class RecipeIngredient(UUIDPrimaryKeyMixin, Base):
    __tablename__ = "recipe_ingredients"
    __table_args__ = (
        CheckConstraint(
            "quantity_max IS NULL OR quantity_max > quantity_min", name="quantity_range"
        ),
        CheckConstraint("quantity_min IS NULL OR quantity_min > 0", name="quantity_positive"),
        CheckConstraint(
            "match_source IS NULL OR match_source IN ('author', 'auto', 'none')",
            name="match_source_values",
        ),
    )

    section_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("recipe_ingredient_sections.id", ondelete="CASCADE"), index=True
    )
    position: Mapped[int] = mapped_column(SmallInteger)
    quantity_min: Mapped[Decimal | None] = mapped_column(Numeric(10, 3))
    quantity_max: Mapped[Decimal | None] = mapped_column(Numeric(10, 3))
    unit_code: Mapped[str | None] = mapped_column(
        ForeignKey("units.code", ondelete="SET NULL", onupdate="CASCADE")
    )
    unit_text: Mapped[str | None] = mapped_column(String(40))
    ingredient_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("ingredients.id", ondelete="SET NULL"), index=True
    )
    # How `ingredient_id` was set: the author picked it, the server matched the name, or
    # the author said "not this" (never match again). NULL: not looked at yet, or no match.
    match_source: Mapped[str | None] = mapped_column(String(8))
    name: Mapped[str] = mapped_column(Text)
    note: Mapped[str | None] = mapped_column(Text)
    is_optional: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false")
    raw_text: Mapped[str] = mapped_column(Text)
    parse_confidence: Mapped[float | None] = mapped_column(REAL)


class StepSection(UUIDPrimaryKeyMixin, Base):
    __tablename__ = "recipe_step_sections"

    recipe_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("recipes.id", ondelete="CASCADE"), index=True
    )
    title: Mapped[str | None] = mapped_column(Text)
    position: Mapped[int] = mapped_column(SmallInteger)

    steps: Mapped[list["RecipeStep"]] = relationship(
        order_by="RecipeStep.position", cascade="all, delete-orphan", lazy="raise"
    )


class RecipeStep(UUIDPrimaryKeyMixin, Base):
    __tablename__ = "recipe_steps"
    __table_args__ = (
        CheckConstraint("char_length(text) BETWEEN 1 AND 2000", name="text_length"),
        CheckConstraint("minutes IS NULL OR minutes BETWEEN 1 AND 2880", name="minutes_range"),
        CheckConstraint(
            "time_kind IS NULL OR time_kind IN ('prep', 'cook', 'rest')", name="time_kind_values"
        ),
        CheckConstraint("(minutes IS NULL) = (time_kind IS NULL)", name="time_with_kind"),
    )

    section_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("recipe_step_sections.id", ondelete="CASCADE"), index=True
    )
    position: Mapped[int] = mapped_column(SmallInteger)
    text: Mapped[str] = mapped_column(Text)
    media_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("media.id", ondelete="SET NULL"))
    temperature_c: Mapped[Decimal | None] = mapped_column(Numeric(5, 1))
    # The author's own time for the step, and which recipe time it counts towards.
    minutes: Mapped[int | None] = mapped_column(SmallInteger)
    time_kind: Mapped[str | None] = mapped_column(String(8))

    timers: Mapped[list["StepTimer"]] = relationship(
        order_by="StepTimer.position", cascade="all, delete-orphan", lazy="raise"
    )
    ingredients: Mapped[list[RecipeIngredient]] = relationship(
        secondary=step_ingredient_refs, lazy="raise"
    )


class StepTimer(UUIDPrimaryKeyMixin, Base):
    __tablename__ = "step_timers"
    __table_args__ = (
        CheckConstraint(
            "duration_seconds > 0 AND duration_seconds <= 172800", name="duration_range"
        ),
    )

    step_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("recipe_steps.id", ondelete="CASCADE"), index=True
    )
    label: Mapped[str | None] = mapped_column(String(60))
    duration_seconds: Mapped[int] = mapped_column(Integer)
    position: Mapped[int] = mapped_column(SmallInteger)


class RecipeMedia(Base):
    __tablename__ = "recipe_media"

    recipe_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("recipes.id", ondelete="CASCADE"), primary_key=True
    )
    media_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("media.id", ondelete="CASCADE"), primary_key=True
    )
    position: Mapped[int] = mapped_column(SmallInteger)


class RecipeEquipment(UUIDPrimaryKeyMixin, Base):
    __tablename__ = "recipe_equipment"

    recipe_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("recipes.id", ondelete="CASCADE"), index=True
    )
    equipment_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("equipment.id", ondelete="SET NULL")
    )
    name: Mapped[str] = mapped_column(Text)
    position: Mapped[int] = mapped_column(SmallInteger)


class RecipeRevision(UUIDPrimaryKeyMixin, Base):
    __tablename__ = "recipe_revisions"
    __table_args__ = (UniqueConstraint("recipe_id", "revision_number"),)

    recipe_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("recipes.id", ondelete="CASCADE"))
    revision_number: Mapped[int] = mapped_column(Integer)
    snapshot: Mapped[dict[str, Any]] = mapped_column(JSONB)
    schema_version: Mapped[int] = mapped_column(SmallInteger)
    created_by: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL")
    )
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True))
