"""The author's own time on each step, and which recipe time it counts towards.

Revision ID: 0009_step_times
Revises: 0008_default_avatar
Create Date: 2026-12-11 13:00:00+00:00
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0009_step_times"
down_revision: str | None = "0008_default_avatar"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.add_column("recipe_steps", sa.Column("minutes", sa.SmallInteger(), nullable=True))
    op.add_column("recipe_steps", sa.Column("time_kind", sa.String(length=8), nullable=True))
    op.create_check_constraint(
        "minutes_range", "recipe_steps", "minutes IS NULL OR minutes BETWEEN 1 AND 2880"
    )
    op.create_check_constraint(
        "time_kind_values",
        "recipe_steps",
        "time_kind IS NULL OR time_kind IN ('prep', 'cook', 'rest')",
    )
    op.create_check_constraint(
        "time_with_kind", "recipe_steps", "(minutes IS NULL) = (time_kind IS NULL)"
    )


def downgrade() -> None:
    op.drop_constraint("time_with_kind", "recipe_steps", type_="check")
    op.drop_constraint("time_kind_values", "recipe_steps", type_="check")
    op.drop_constraint("minutes_range", "recipe_steps", type_="check")
    op.drop_column("recipe_steps", "time_kind")
    op.drop_column("recipe_steps", "minutes")
