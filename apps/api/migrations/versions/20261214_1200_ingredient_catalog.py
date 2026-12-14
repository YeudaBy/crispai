"""Ingredient catalog: families, categories, allergens, outside ids, and how a recipe
line got its catalog link.

Only adds columns (all nullable or with defaults), so the previous app version keeps
working. The rows themselves come from `sync-reference-data`.

Revision ID: 0014_ingredient_catalog
Revises: 0013_merge_activity_push
Create Date: 2026-12-14 12:00:00+00:00
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "0014_ingredient_catalog"
down_revision: str | None = "0013_merge_activity_push"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.add_column(
        "ingredients",
        sa.Column(
            "plural_names",
            postgresql.JSONB(astext_type=sa.Text()),
            server_default="{}",
            nullable=False,
        ),
    )
    op.add_column("ingredients", sa.Column("parent_id", sa.Uuid(), nullable=True))
    op.add_column("ingredients", sa.Column("category", sa.String(length=32), nullable=True))
    op.add_column(
        "ingredients", sa.Column("default_unit_code", sa.String(length=16), nullable=True)
    )
    op.add_column(
        "ingredients",
        sa.Column("allergens", sa.ARRAY(sa.Text()), server_default="{}", nullable=False),
    )
    op.add_column(
        "ingredients",
        sa.Column(
            "external_refs",
            postgresql.JSONB(astext_type=sa.Text()),
            server_default="{}",
            nullable=False,
        ),
    )
    op.add_column(
        "ingredients",
        sa.Column("status", sa.String(length=16), server_default="active", nullable=False),
    )
    op.add_column("ingredients", sa.Column("created_by_id", sa.Uuid(), nullable=True))
    op.create_foreign_key(
        op.f("fk_ingredients_parent_id_ingredients"),
        "ingredients",
        "ingredients",
        ["parent_id"],
        ["id"],
        ondelete="SET NULL",
    )
    op.create_foreign_key(
        op.f("fk_ingredients_default_unit_code_units"),
        "ingredients",
        "units",
        ["default_unit_code"],
        ["code"],
        ondelete="SET NULL",
    )
    op.create_foreign_key(
        op.f("fk_ingredients_created_by_id_users"),
        "ingredients",
        "users",
        ["created_by_id"],
        ["id"],
        ondelete="SET NULL",
    )
    op.create_index(op.f("ix_ingredients_parent_id"), "ingredients", ["parent_id"])
    op.create_check_constraint(
        "ingredient_status_values", "ingredients", "status IN ('active', 'pending', 'rejected')"
    )

    op.add_column("recipe_ingredients", sa.Column("match_source", sa.String(length=8), nullable=True))
    op.create_check_constraint(
        "match_source_values",
        "recipe_ingredients",
        "match_source IS NULL OR match_source IN ('author', 'auto', 'none')",
    )
    op.create_index(
        op.f("ix_recipe_ingredients_ingredient_id"), "recipe_ingredients", ["ingredient_id"]
    )


def downgrade() -> None:
    op.drop_index(op.f("ix_recipe_ingredients_ingredient_id"), table_name="recipe_ingredients")
    op.drop_constraint("match_source_values", "recipe_ingredients", type_="check")
    op.drop_column("recipe_ingredients", "match_source")

    op.drop_constraint("ingredient_status_values", "ingredients", type_="check")
    op.drop_index(op.f("ix_ingredients_parent_id"), table_name="ingredients")
    op.drop_constraint(
        op.f("fk_ingredients_created_by_id_users"), "ingredients", type_="foreignkey"
    )
    op.drop_constraint(
        op.f("fk_ingredients_default_unit_code_units"), "ingredients", type_="foreignkey"
    )
    op.drop_constraint(
        op.f("fk_ingredients_parent_id_ingredients"), "ingredients", type_="foreignkey"
    )
    for column in (
        "created_by_id",
        "status",
        "external_refs",
        "allergens",
        "default_unit_code",
        "category",
        "parent_id",
        "plural_names",
    ):
        op.drop_column("ingredients", column)
