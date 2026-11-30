"""Operational commands: `uv run python -m app.cli --help`."""

import asyncio
import json
from pathlib import Path
from typing import Annotated

import typer

from app.core.config import Environment, Settings, get_settings
from app.db.session import create_engine, create_sessionmaker
from app.main import create_app
from app.modules.taxonomy.reference_data import sync_reference_data

cli = typer.Typer(no_args_is_help=True, add_completion=False)


@cli.callback()
def main() -> None:
    """CrispAI API management commands."""


@cli.command("export-openapi")
def export_openapi(
    out: Annotated[Path, typer.Option(help="Output file.")] = Path("openapi.json"),
) -> None:
    """Write the OpenAPI schema (the client contract) to a file."""
    app = create_app(Settings(app_env=Environment.TEST))
    schema = app.openapi()
    out.write_text(json.dumps(schema, indent=2, ensure_ascii=False, sort_keys=False) + "\n")
    typer.echo(f"wrote {out}")


@cli.command("sync-reference-data")
def sync_reference_data_command() -> None:
    """Insert/refresh units, dietary flags, categories and cuisines (idempotent)."""

    async def run() -> None:
        engine = create_engine(get_settings())
        try:
            async with create_sessionmaker(engine)() as session, session.begin():
                result = await sync_reference_data(session)
        finally:
            await engine.dispose()
        typer.echo(
            f"units={result.units} dietary_flags={result.dietary_flags} "
            f"categories={result.categories} cuisines={result.cuisines}"
        )

    asyncio.run(run())


@cli.command("seed")
def seed_command() -> None:
    """Create demo users and recipes (local/test only; safe to re-run)."""
    from app.seed.seed import DEMO_PASSWORD, DEMO_USERS, seed

    async def run() -> None:
        settings = get_settings()
        engine = create_engine(settings)
        try:
            result = await seed(create_sessionmaker(engine), settings)
        finally:
            await engine.dispose()
        typer.echo(f"users created: {result.users_created}, recipes: {result.recipes_created}")
        typer.echo(f"sign in as any of {[u[0] for u in DEMO_USERS]} / {DEMO_PASSWORD}")

    asyncio.run(run())


if __name__ == "__main__":
    cli()
