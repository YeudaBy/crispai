"""Reports can be marked urgent by the reporter.

Only adds a column with a default, so the previous app version keeps working.

Revision ID: 0015_report_urgent
Revises: 0014_ingredient_catalog
Create Date: 2026-12-14 18:00:00+00:00
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0015_report_urgent"
down_revision: str | None = "0014_ingredient_catalog"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.add_column(
        "reports",
        sa.Column("urgent", sa.Boolean(), server_default=sa.false(), nullable=False),
    )


def downgrade() -> None:
    op.drop_column("reports", "urgent")
