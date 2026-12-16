"""Food preferences (diet, kosher, allergens) and what each recipe's ingredients say.

Adds a new table and nullable/defaulted columns only, so the previous app version keeps
working. The recipe columns are filled by `sync-reference-data`, which runs right after
migrations on deploy.

Revision ID: 0017_food_preferences
Revises: 0016_reactions
Create Date: 2026-12-16 10:00:00+00:00
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0017_food_preferences"
down_revision: str | None = "0016_reactions"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.create_table(
        "user_food_preferences",
        sa.Column("user_id", sa.Uuid(), nullable=False),
        sa.Column("diet", sa.String(length=16), server_default="omnivore", nullable=False),
        sa.Column("kosher", sa.String(length=16), server_default="none", nullable=False),
        sa.Column("allergens", sa.ARRAY(sa.Text()), server_default="{}", nullable=False),
        sa.Column("hide_unsuitable", sa.Boolean(), server_default="false", nullable=False),
        sa.Column("asked_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column(
            "created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False
        ),
        sa.Column(
            "updated_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False
        ),
        sa.CheckConstraint(
            "diet IN ('omnivore', 'pescatarian', 'vegetarian', 'vegan')",
            name=op.f("ck_user_food_preferences_diet_values"),
        ),
        sa.CheckConstraint(
            "kosher IN ('none', 'kosher', 'kosher_separate')",
            name=op.f("ck_user_food_preferences_kosher_values"),
        ),
        sa.ForeignKeyConstraint(
            ["user_id"],
            ["users.id"],
            name=op.f("fk_user_food_preferences_user_id_users"),
            ondelete="CASCADE",
        ),
        sa.PrimaryKeyConstraint("user_id", name=op.f("pk_user_food_preferences")),
    )
    op.add_column(
        "recipes",
        sa.Column("allergens", sa.ARRAY(sa.String(length=32)), server_default="{}", nullable=False),
    )
    op.add_column("recipes", sa.Column("diet_level", sa.String(length=16), nullable=True))
    op.add_column("recipes", sa.Column("kosher_class", sa.String(length=16), nullable=True))
    op.create_index(
        "ix_recipes_allergens", "recipes", ["allergens"], unique=False, postgresql_using="gin"
    )


def downgrade() -> None:
    op.drop_index("ix_recipes_allergens", table_name="recipes", postgresql_using="gin")
    op.drop_column("recipes", "kosher_class")
    op.drop_column("recipes", "diet_level")
    op.drop_column("recipes", "allergens")
    op.drop_table("user_food_preferences")
