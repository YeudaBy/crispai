"""Who sees a member's activity in the activity feed (public, followers only, anonymous).

Revision ID: 0012_activity_visibility
Revises: 0011_step_video
Create Date: 2026-12-11 17:00:00+00:00
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0012_activity_visibility"
down_revision: str | None = "0011_step_video"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    # Followers only by default: nobody's name reaches strangers until they choose so.
    op.add_column(
        "users",
        sa.Column(
            "activity_visibility",
            sa.Enum(
                "public",
                "followers",
                "anonymous",
                name="activityvisibility",
                native_enum=False,
                create_constraint=True,
                length=32,
            ),
            server_default="followers",
            nullable=False,
        ),
    )


def downgrade() -> None:
    op.drop_column("users", "activity_visibility")
