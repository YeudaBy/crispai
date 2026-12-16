"""Requests for a verified badge, the badge kind on users, and an impersonation report reason.

Expand only: a new table, a nullable column and one more allowed report reason, so the previous
app version keeps working. `users.is_verified_creator` stays and is kept in step with
`users.verification_kind`; accounts that already had it become `creator`.

Revision ID: 0018_creator_verification
Revises: 0017_cooked_photos
Create Date: 2026-12-16 04:15:13.755823+00:00
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "0018_creator_verification"
down_revision: str | None = "0017_cooked_photos"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None

_REASONS = ("spam", "abuse", "copyright", "dangerous", "nsfw", "other")


def _reasons(values: tuple[str, ...]) -> str:
    return ", ".join(f"'{v}'" for v in values)


def upgrade() -> None:
    op.create_table(
        "creator_verifications",
        sa.Column("user_id", sa.Uuid(), nullable=False),
        sa.Column(
            "kind",
            sa.Enum(
                "chef",
                "creator",
                name="verificationkind",
                native_enum=False,
                create_constraint=True,
                length=32,
            ),
            nullable=False,
        ),
        sa.Column(
            "status",
            sa.Enum(
                "pending",
                "approved",
                "rejected",
                "withdrawn",
                "revoked",
                name="verificationstatus",
                native_enum=False,
                create_constraint=True,
                length=32,
            ),
            nullable=False,
        ),
        sa.Column(
            "links", postgresql.JSONB(astext_type=sa.Text()), server_default="[]", nullable=False
        ),
        sa.Column("statement", sa.Text(), nullable=True),
        sa.Column("proof_code", sa.String(length=16), nullable=False),
        sa.Column("reviewer_id", sa.Uuid(), nullable=True),
        sa.Column("review_note", sa.Text(), nullable=True),
        sa.Column("decided_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.Column(
            "updated_at",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.Column("id", sa.Uuid(), nullable=False),
        sa.CheckConstraint(
            "char_length(statement) <= 1000", name=op.f("ck_creator_verifications_statement_length")
        ),
        sa.ForeignKeyConstraint(
            ["reviewer_id"],
            ["users.id"],
            name=op.f("fk_creator_verifications_reviewer_id_users"),
            ondelete="SET NULL",
        ),
        sa.ForeignKeyConstraint(
            ["user_id"],
            ["users.id"],
            name=op.f("fk_creator_verifications_user_id_users"),
            ondelete="CASCADE",
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_creator_verifications")),
    )
    op.create_index(
        op.f("ix_creator_verifications_status_created_at"),
        "creator_verifications",
        ["status", "created_at"],
        unique=False,
    )
    op.create_index(
        op.f("ix_creator_verifications_user_id_created_at"),
        "creator_verifications",
        ["user_id", "created_at"],
        unique=False,
    )
    op.create_index(
        "uq_creator_verifications_pending",
        "creator_verifications",
        ["user_id"],
        unique=True,
        postgresql_where="status = 'pending'",
    )
    op.add_column(
        "users",
        sa.Column(
            "verification_kind",
            sa.Enum(
                "chef",
                "creator",
                name="verificationkind",
                native_enum=False,
                create_constraint=True,
                length=32,
            ),
            nullable=True,
        ),
    )
    op.execute(
        "UPDATE users SET verification_kind = 'creator' "
        "WHERE is_verified_creator AND verification_kind IS NULL"
    )
    op.drop_constraint("reportreason", "reports", type_="check")
    op.create_check_constraint(
        "reportreason", "reports", f"reason IN ({_reasons(_REASONS + ('impersonation',))})"
    )


def downgrade() -> None:
    op.execute("UPDATE reports SET reason = 'other' WHERE reason = 'impersonation'")
    op.drop_constraint("reportreason", "reports", type_="check")
    op.create_check_constraint("reportreason", "reports", f"reason IN ({_reasons(_REASONS)})")
    op.drop_column("users", "verification_kind")
    op.drop_index(
        "uq_creator_verifications_pending",
        table_name="creator_verifications",
        postgresql_where="status = 'pending'",
    )
    op.drop_index(
        op.f("ix_creator_verifications_user_id_created_at"), table_name="creator_verifications"
    )
    op.drop_index(
        op.f("ix_creator_verifications_status_created_at"), table_name="creator_verifications"
    )
    op.drop_table("creator_verifications")
