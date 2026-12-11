"""A wide banner photo on the profile page.

Revision ID: 0010_profile_banner
Revises: 0009_step_times
Create Date: 2026-12-11 14:30:00+00:00
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0010_profile_banner"
down_revision: str | None = "0009_step_times"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.add_column("users", sa.Column("banner_media_id", sa.Uuid(), nullable=True))
    op.create_foreign_key(
        op.f("fk_users_banner_media_id_media"),
        "users",
        "media",
        ["banner_media_id"],
        ["id"],
        ondelete="SET NULL",
    )


def downgrade() -> None:
    op.drop_constraint(op.f("fk_users_banner_media_id_media"), "users", type_="foreignkey")
    op.drop_column("users", "banner_media_id")
