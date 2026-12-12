"""Migrations written on parallel branches must join into one history before they ship."""

from alembic.script import ScriptDirectory

from tests.conftest import alembic_config


def test_migrations_have_a_single_head() -> None:
    script = ScriptDirectory.from_config(alembic_config("postgresql+psycopg://unused/unused"))
    heads = script.get_heads()
    assert len(heads) == 1, (
        f"Alembic has {len(heads)} heads ({', '.join(sorted(heads))}). "
        "Add a merge migration whose down_revision lists them all."
    )
