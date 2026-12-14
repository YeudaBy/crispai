from datetime import UTC, datetime, timedelta
from pathlib import Path

from fastapi import FastAPI
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings
from app.modules.media.models import Media, MediaStatus
from app.modules.recipes.models import RecipeStatus
from app.modules.users.models import UserStatus
from tests.factories import make_recipe, make_user


def _samples(body: str) -> dict[str, str]:
    return {
        line.rsplit(" ", 1)[0]: line.rsplit(" ", 1)[1]
        for line in body.splitlines()
        if line and not line.startswith("#")
    }


async def test_metrics_report_storage_and_media_by_status(
    client: AsyncClient, settings: Settings, db: AsyncSession
) -> None:
    root = Path(settings.storage_local_path)
    (root / "u" / "a").mkdir(parents=True)
    (root / "u" / "a" / "md.webp").write_bytes(b"x" * 1000)
    (root / "u" / "a" / "sm.webp").write_bytes(b"x" * 234)
    (root / "u" / "a" / "upload.part").write_bytes(b"x" * 50)
    owner = await make_user(db)
    for n, status in enumerate((MediaStatus.READY, MediaStatus.READY, MediaStatus.FAILED)):
        db.add(Media(owner_id=owner.id, storage_key=f"u/{owner.id}/{n}/original", status=status))
    await db.commit()

    response = await client.get("/metrics")

    assert response.status_code == 200
    assert response.headers["content-type"].startswith("text/plain; version=0.0.4")
    samples = _samples(response.text)
    assert samples['crispi_storage_info{backend="local",bucket=""}'] == "1"
    assert samples["crispi_storage_objects"] == "2"
    assert samples["crispi_storage_bytes"] == "1234"
    assert samples["crispi_storage_listing_success"] == "1"
    assert samples['crispi_media_items{status="ready"}'] == "2"
    assert samples['crispi_media_items{status="failed"}'] == "1"
    assert samples['crispi_media_items{status="pending"}'] == "0"
    assert "# TYPE crispi_storage_bytes gauge" in response.text


async def test_metrics_count_people_and_recipes(client: AsyncClient, db: AsyncSession) -> None:
    current = datetime.now(UTC)
    fresh = await make_user(db, last_seen_at=current - timedelta(hours=2))
    await make_user(db, last_seen_at=current - timedelta(days=3))
    old = await make_user(db, created_at=current - timedelta(days=40))
    await make_user(db, status=UserStatus.SUSPENDED)
    await make_user(db, deleted_at=current, last_seen_at=current)
    await make_recipe(db, fresh, status=RecipeStatus.PUBLISHED)
    await make_recipe(db, old, status=RecipeStatus.DRAFT, slug="draft-one")
    await make_recipe(db, old, status=RecipeStatus.PUBLISHED, deleted_at=current)
    await db.commit()

    samples = _samples((await client.get("/metrics")).text)

    assert samples['crispi_users{status="active"}'] == "3"
    assert samples['crispi_users{status="suspended"}'] == "1"
    assert samples['crispi_users{status="banned"}'] == "0"
    assert samples['crispi_users_joined{window="1d"}'] == "3"
    assert samples['crispi_users_joined{window="30d"}'] == "3"
    assert samples['crispi_users_seen{window="1d"}'] == "1"
    assert samples['crispi_users_seen{window="7d"}'] == "2"
    assert samples['crispi_recipes{status="published"}'] == "1"
    assert samples['crispi_recipes{status="draft"}'] == "1"
    assert samples['crispi_recipes{status="archived"}'] == "0"


async def test_metrics_are_not_part_of_the_public_api(app: FastAPI) -> None:
    assert "/metrics" not in app.openapi()["paths"]
