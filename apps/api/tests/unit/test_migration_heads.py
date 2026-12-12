"""Migrations written in parallel can both follow the same revision; deploys then fail."""

from alembic.config import Config
from alembic.script import ScriptDirectory

from tests.conftest import API_ROOT


def test_migrations_have_a_single_head() -> None:
    heads = ScriptDirectory.from_config(Config(str(API_ROOT / "alembic.ini"))).get_heads()
    # More than one: add a merge migration (`alembic merge heads`), never edit a merged one.
    assert len(heads) == 1, heads
