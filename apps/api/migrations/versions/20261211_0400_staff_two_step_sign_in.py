"""Two-step sign-in for staff: authenticator secret on users, amr on refresh tokens.

Revision ID: 0007_staff_mfa
Revises: 0006_moderation_audit
Create Date: 2026-12-11 04:00:00+00:00
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0007_staff_mfa"
down_revision: str | None = "0006_moderation_audit"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.add_column("users", sa.Column("mfa_totp_secret_enc", sa.LargeBinary(), nullable=True))
    op.add_column(
        "users", sa.Column("mfa_totp_enabled_at", sa.DateTime(timezone=True), nullable=True)
    )
    op.add_column("users", sa.Column("mfa_totp_last_step", sa.BigInteger(), nullable=True))
    op.add_column(
        "refresh_tokens",
        sa.Column(
            "amr",
            sa.ARRAY(sa.String(length=16)),
            server_default="{pwd}",
            nullable=False,
        ),
    )


def downgrade() -> None:
    op.drop_column("refresh_tokens", "amr")
    op.drop_column("users", "mfa_totp_last_step")
    op.drop_column("users", "mfa_totp_enabled_at")
    op.drop_column("users", "mfa_totp_secret_enc")
