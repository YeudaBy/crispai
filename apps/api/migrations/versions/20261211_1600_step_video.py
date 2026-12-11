"""Short videos on recipe steps: a media kind for video and the clip's length.

Revision ID: 0011_step_video
Revises: 0010_profile_banner
Create Date: 2026-12-11 16:00:00+00:00
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0011_step_video"
down_revision: str | None = "0010_profile_banner"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.drop_constraint("mediakind", "media", type_="check")
    op.create_check_constraint("mediakind", "media", "kind IN ('image', 'video')")
    op.add_column("media", sa.Column("duration_ms", sa.Integer(), nullable=True))


def downgrade() -> None:
    # Videos cannot be photos: remove them (steps that showed one fall back to no media).
    op.execute("DELETE FROM media WHERE kind = 'video'")
    op.drop_column("media", "duration_ms")
    op.drop_constraint("mediakind", "media", type_="check")
    op.create_check_constraint("mediakind", "media", "kind IN ('image')")
