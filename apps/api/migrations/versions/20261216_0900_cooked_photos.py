"""An "I made this" post can carry up to four photos.

The first photo stays in media_id; the rest go in a new array column with an empty default, so
the previous app version keeps working and sees the first photo as before.

Revision ID: 0017_cooked_photos
Revises: 0016_reactions
Create Date: 2026-12-16 09:00:00+00:00
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "0017_cooked_photos"
down_revision: str | None = "0016_reactions"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.add_column(
        "cooked_posts",
        sa.Column(
            "extra_media_ids",
            postgresql.ARRAY(sa.Uuid()),
            server_default="{}",
            nullable=False,
        ),
    )


def downgrade() -> None:
    op.drop_column("cooked_posts", "extra_media_ids")
