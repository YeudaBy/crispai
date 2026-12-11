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


@cli.command("create-review-account")
def create_review_account_command(
    email: Annotated[str, typer.Option(help="Sign-in email for store reviewers.")],
    handle: Annotated[str, typer.Option(help="Public handle.")] = "store_reviewer",
    display_name: Annotated[str, typer.Option(help="Display name.")] = "App Review",
    reset_password: Annotated[
        bool, typer.Option(help="Give an existing account a new password and sign it out.")
    ] = False,
) -> None:
    """Create the pre-verified account that app store reviewers sign in with (safe to re-run).

    The password is printed once and never stored in plain text. Re-run with
    --reset-password if it is lost.
    """
    from app.modules.auth.review_account import ensure_review_account

    async def run() -> None:
        engine = create_engine(get_settings())
        try:
            result = await ensure_review_account(
                create_sessionmaker(engine),
                email=email,
                handle=handle,
                display_name=display_name,
                reset_password=reset_password,
            )
        finally:
            await engine.dispose()
        state = "created" if result.created else "exists"
        typer.echo(f"review account {state}: {result.email} (@{result.handle})")
        if result.password is not None:
            typer.echo(f"password: {result.password}")
            typer.echo("Copy it into the store console now; it is not shown again.")
        else:
            typer.echo("Password unchanged. Use --reset-password to set a new one.")

    try:
        asyncio.run(run())
    except ValueError as exc:
        typer.echo(f"error: {exc}", err=True)
        raise typer.Exit(code=1) from exc


if __name__ == "__main__":
    cli()
