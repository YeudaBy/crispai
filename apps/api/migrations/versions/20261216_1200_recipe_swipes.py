"""Swipe decisions for "מה בא לי?": one save or skip per person per recipe.

A new table only, so the previous app version keeps working.

Revision ID: 0017_recipe_swipes
Revises: 0016_reactions
Create Date: 2026-12-16 12:00:00+00:00
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0017_recipe_swipes"
down_revision: str | None = "0016_reactions"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.create_table(
        "recipe_swipes",
        sa.Column("user_id", sa.Uuid(), nullable=False),
        sa.Column("recipe_id", sa.Uuid(), nullable=False),
        sa.Column(
            "action",
            sa.Enum(
                "save",
                "skip",
                name="swipeaction",
                native_enum=False,
                create_constraint=True,
                length=32,
            ),
            nullable=False,
        ),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.ForeignKeyConstraint(
            ["recipe_id"],
            ["recipes.id"],
            name=op.f("fk_recipe_swipes_recipe_id_recipes"),
            ondelete="CASCADE",
        ),
        sa.ForeignKeyConstraint(
            ["user_id"],
            ["users.id"],
            name=op.f("fk_recipe_swipes_user_id_users"),
            ondelete="CASCADE",
        ),
        sa.PrimaryKeyConstraint("user_id", "recipe_id", name=op.f("pk_recipe_swipes")),
    )
    op.create_index(
        op.f("ix_recipe_swipes_user_id_created_at"),
        "recipe_swipes",
        ["user_id", "created_at"],
        unique=False,
    )


def downgrade() -> None:
    op.drop_index(op.f("ix_recipe_swipes_user_id_created_at"), table_name="recipe_swipes")
    op.drop_table("recipe_swipes")
