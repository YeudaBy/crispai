"""Default profile picture choice on users.

Revision ID: 0008_default_avatar
Revises: 0007_staff_mfa
Create Date: 2026-12-11 04:30:00+00:00
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0008_default_avatar"
down_revision: str | None = "0007_staff_mfa"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.add_column("users", sa.Column("default_avatar", sa.String(length=32), nullable=True))


def downgrade() -> None:
    op.drop_column("users", "default_avatar")
