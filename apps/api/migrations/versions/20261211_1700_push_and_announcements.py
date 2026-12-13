"""Push devices, team announcements and the unsubscribe token for notification emails.

Revision ID: 0012_push_announcements
Revises: 0011_step_video
Create Date: 2026-12-11 17:00:00+00:00
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "0012_push_announcements"
down_revision: str | None = "0011_step_video"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.create_table(
        "push_devices",
        sa.Column("id", sa.Uuid(), nullable=False),
        sa.Column("user_id", sa.Uuid(), nullable=False),
        sa.Column(
            "platform",
            sa.Enum("web", "android", "ios", name="pushplatform", native_enum=False, length=32,
                    create_constraint=True),
            nullable=False,
        ),
        sa.Column("token", sa.Text(), nullable=False),
        sa.Column("p256dh", sa.String(length=128), nullable=True),
        sa.Column("auth", sa.String(length=64), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now(),
                  nullable=False),
        sa.Column("last_used_at", sa.DateTime(timezone=True), server_default=sa.func.now(),
                  nullable=False),
        sa.ForeignKeyConstraint(["user_id"], ["users.id"], name="fk_push_devices_user_id_users",
                                ondelete="CASCADE"),
        sa.PrimaryKeyConstraint("id", name="pk_push_devices"),
        sa.UniqueConstraint("token", name="uq_push_devices_token"),
    )
    op.create_index("ix_push_devices_user_id", "push_devices", ["user_id"])

    op.create_table(
        "announcements",
        sa.Column("id", sa.Uuid(), nullable=False),
        sa.Column("title", sa.Text(), nullable=False),
        sa.Column("body", sa.Text(), nullable=False),
        sa.Column("url", sa.Text(), nullable=True),
        sa.Column("channels", postgresql.JSONB(astext_type=sa.Text()), server_default="{}",
                  nullable=False),
        sa.Column("created_by", sa.Uuid(), nullable=True),
        sa.Column("only_user_id", sa.Uuid(), nullable=True),
        sa.Column("fanout_cursor", sa.Uuid(), nullable=True),
        sa.Column("recipients", sa.Integer(), server_default="0", nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now(),
                  nullable=False),
        sa.Column("sent_at", sa.DateTime(timezone=True), nullable=True),
        sa.CheckConstraint("char_length(title) BETWEEN 1 AND 80",
                           name="ck_announcements_title_length"),
        sa.CheckConstraint("char_length(body) BETWEEN 1 AND 1000",
                           name="ck_announcements_body_length"),
        sa.ForeignKeyConstraint(["created_by"], ["users.id"],
                                name="fk_announcements_created_by_users", ondelete="SET NULL"),
        sa.ForeignKeyConstraint(["only_user_id"], ["users.id"],
                                name="fk_announcements_only_user_id_users", ondelete="CASCADE"),
        sa.PrimaryKeyConstraint("id", name="pk_announcements"),
    )
    op.create_index("ix_announcements_created_at", "announcements", ["created_at"])

    op.add_column(
        "user_preferences",
        sa.Column("email_unsubscribe_token", sa.String(length=64), nullable=True),
    )
    op.create_unique_constraint(
        "uq_user_preferences_email_unsubscribe_token",
        "user_preferences",
        ["email_unsubscribe_token"],
    )


def downgrade() -> None:
    op.drop_constraint(
        "uq_user_preferences_email_unsubscribe_token", "user_preferences", type_="unique"
    )
    op.drop_column("user_preferences", "email_unsubscribe_token")
    op.drop_index("ix_announcements_created_at", table_name="announcements")
    op.drop_table("announcements")
    op.drop_index("ix_push_devices_user_id", table_name="push_devices")
    op.drop_table("push_devices")
