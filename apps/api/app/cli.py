"""Operational commands: `uv run python -m app.cli --help`."""

import json
from pathlib import Path
from typing import Annotated

import typer

from app.core.config import Environment, Settings
from app.main import create_app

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


if __name__ == "__main__":
    cli()
