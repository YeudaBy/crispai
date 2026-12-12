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


@cli.command("generate-vapid-key")
def generate_vapid_key() -> None:
    """Print a new web push key pair. Put the private key in WEB_PUSH_VAPID_PRIVATE_KEY."""
    from app.modules.notifications.webpush import VapidKey

    private = VapidKey.generate_private_b64()
    typer.echo(f"WEB_PUSH_VAPID_PRIVATE_KEY={private}")
    public = VapidKey.from_private_b64(private).public_key_b64
    typer.echo(f"# public key (served by /v1/push/config): {public}")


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


@cli.command("seed-staging")
def seed_staging_command(
    reset_passwords: Annotated[
        bool, typer.Option(help="Give every test account a new password and sign it out.")
    ] = False,
) -> None:
    """Fill a staging server with test people who post, comment, like and report (safe to re-run).

    The accounts use reserved example.com addresses, so no mail reaches anyone. Passwords are
    printed once, here, and never stored in plain text. Refuses to run in production.
    """
    from app.seed.staging import seed_staging

    async def run() -> None:
        engine = create_engine(get_settings())
        try:
            r = await seed_staging(
                create_sessionmaker(engine), get_settings(), reset_passwords=reset_passwords
            )
        finally:
            await engine.dispose()
        typer.echo(
            f"users created: {r.users_created}, recipes: {r.recipes_created}, "
            f"forks: {r.forks_created}, photos added: {r.photos}"
        )
        if r.activity_ran:
            typer.echo(
                f"follows: {r.follows}, likes: {r.likes}, saves: {r.saves}, "
                f"ratings: {r.ratings}, comments: {r.comments}, replies: {r.replies}, "
                f"cooked posts: {r.cooked_posts}, reports: {r.reports}"
            )
        else:
            typer.echo("activity already seeded; left as is")
        if r.passwords:
            typer.echo("test accounts (shown once):")
            for email, password in r.passwords.items():
                typer.echo(f"  {email}  {password}")
        else:
            typer.echo("passwords unchanged. Use --reset-passwords to set new ones.")

    try:
        asyncio.run(run())
    except (RuntimeError, ValueError) as exc:
        typer.echo(f"error: {exc}", err=True)
        raise typer.Exit(code=1) from exc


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


@cli.command("set-role")
def set_role_command(
    email: Annotated[str, typer.Option(help="The account's email.")],
    role: Annotated[str, typer.Option(help="member, moderator, admin or super_admin.")],
) -> None:
    """Give an account a staff role (or take it away). Signs the account out everywhere.

    Staff then set up two-step sign-in on the website before they can use staff tools.
    """
    from app.modules.moderation.operator import set_role
    from app.modules.users.models import Role

    try:
        new_role = Role(role)
    except ValueError as exc:
        typer.echo(f"error: unknown role {role!r}", err=True)
        raise typer.Exit(code=1) from exc

    async def run() -> None:
        engine = create_engine(get_settings())
        try:
            before = await set_role(create_sessionmaker(engine), email, new_role)
        finally:
            await engine.dispose()
        typer.echo(f"{email}: {before.value} -> {new_role.value}")

    try:
        asyncio.run(run())
    except ValueError as exc:
        typer.echo(f"error: {exc}", err=True)
        raise typer.Exit(code=1) from exc


@cli.command("reset-mfa")
def reset_mfa_command(
    email: Annotated[str, typer.Option(help="The account's email.")],
) -> None:
    """Turn two-step sign-in off for an account (lost phone). Signs it out everywhere."""
    from app.modules.moderation.operator import reset_mfa

    async def run() -> None:
        engine = create_engine(get_settings())
        try:
            was_on = await reset_mfa(create_sessionmaker(engine), email)
        finally:
            await engine.dispose()
        state = "turned off" if was_on else "was already off"
        typer.echo(f"{email}: two-step sign-in {state}; set it up again on the website")

    try:
        asyncio.run(run())
    except ValueError as exc:
        typer.echo(f"error: {exc}", err=True)
        raise typer.Exit(code=1) from exc


@cli.command("send-test-email")
def send_test_email_command(
    to: Annotated[str, typer.Option(help="Address to send the test email to.")],
    locale: Annotated[str, typer.Option(help="he or en.")] = "he",
    name: Annotated[
        str | None, typer.Option(help="Name in the greeting (default: the part before @).")
    ] = None,
) -> None:
    """Send one test email right now through the configured SMTP server (no worker, no queue).

    Use it after setting SMTP_* and EMAIL_FROM to check that mail goes out and lands in the inbox.
    """
    from app.modules.emails.sender import SmtpEmailSender
    from app.modules.emails.templates import render

    settings = get_settings()
    greeting = name or to.partition("@")[0]
    email = render("test", locale, to=to, params={"name": greeting, "link": settings.web_base_url})
    try:
        asyncio.run(SmtpEmailSender(settings).send(email))
    except Exception as exc:  # report any SMTP or network failure plainly; secrets are not in it
        typer.echo(f"error: {type(exc).__name__}: {exc}", err=True)
        raise typer.Exit(code=1) from exc
    typer.echo(f"sent to {to} from {settings.email_from} via {settings.smtp_host}")


@cli.command("media-copy-to-storage")
def media_copy_to_storage_command(
    source: Annotated[
        Path, typer.Option("--from", help="Local media directory (the old STORAGE_LOCAL_PATH).")
    ],
    dry_run: Annotated[bool, typer.Option(help="Only count what would be copied.")] = False,
) -> None:
    """Copy local media files into the S3/R2 bucket under the same keys (safe to re-run).

    Run it with STORAGE_BACKEND=s3 and the S3_* settings pointing at the bucket. Files already in
    the bucket with the same size are skipped.
    """
    from app.modules.media.copy import copy_local_to_storage
    from app.modules.media.storage import S3Storage

    settings = get_settings()
    if settings.storage_backend != "s3":
        typer.echo("error: set STORAGE_BACKEND=s3 and the S3_* settings first", err=True)
        raise typer.Exit(code=1)
    if not source.is_dir():
        typer.echo(f"error: {source} is not a directory", err=True)
        raise typer.Exit(code=1)
    result = asyncio.run(copy_local_to_storage(source, S3Storage(settings), dry_run=dry_run))
    verb = "would copy" if dry_run else "copied"
    typer.echo(
        f"{verb} {result.copied} files ({result.bytes_copied} bytes), "
        f"skipped {result.skipped} already in {settings.s3_bucket}"
    )


if __name__ == "__main__":
    cli()
