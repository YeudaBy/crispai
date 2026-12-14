"""Emoji reactions on recipes, comments (and replies) and cooked posts.

A new table only, so the previous app version keeps working.

Revision ID: 0016_reactions
Revises: 0015_report_urgent
Create Date: 2026-12-14 19:00:00+00:00
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0016_reactions"
down_revision: str | None = "0015_report_urgent"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.create_table(
        "reactions",
        sa.Column("user_id", sa.Uuid(), nullable=False),
        sa.Column(
            "target_type",
            sa.Enum(
                "recipe",
                "comment",
                "cooked_post",
                name="reactiontarget",
                native_enum=False,
                create_constraint=True,
                length=32,
            ),
            nullable=False,
        ),
        sa.Column("target_id", sa.Uuid(), nullable=False),
        sa.Column(
            "emoji",
            sa.Enum(
                "heart",
                "yum",
                "fire",
                "clap",
                "laugh",
                "wow",
                name="reactionemoji",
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
            ["user_id"],
            ["users.id"],
            name=op.f("fk_reactions_user_id_users"),
            ondelete="CASCADE",
        ),
        sa.PrimaryKeyConstraint("user_id", "target_type", "target_id", name=op.f("pk_reactions")),
    )
    op.create_index(
        op.f("ix_reactions_target_type_target_id"),
        "reactions",
        ["target_type", "target_id"],
        unique=False,
    )


def downgrade() -> None:
    op.drop_index(op.f("ix_reactions_target_type_target_id"), table_name="reactions")
    op.drop_table("reactions")
