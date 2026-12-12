"""Join the two migrations that both followed 0011: activity visibility and push/announcements.

They were written in parallel and touch different tables, so the merge itself changes nothing.

Revision ID: 0013_merge_activity_push
Revises: 0012_activity_visibility, 0012_push_announcements
Create Date: 2026-12-12 03:00:00+00:00
"""

from collections.abc import Sequence

revision: str = "0013_merge_activity_push"
down_revision: str | Sequence[str] | None = ("0012_activity_visibility", "0012_push_announcements")
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    pass


def downgrade() -> None:
    pass
