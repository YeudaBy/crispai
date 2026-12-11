from typing import Any

import pytest
from fastapi import FastAPI
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.recipes.share import storage_key
from app.modules.recipes.share_image import RENDER_VERSION
from tests.api.test_recipes import full_recipe
from tests.conftest import RunJobs
from tests.helpers import bearer, verified_session
from tests.images import jpeg_bytes


async def _cover(client: AsyncClient, token: str, run_jobs: RunJobs) -> str:
    data = jpeg_bytes(900, 1200)
    started = await client.post(
        "/v1/media/uploads",
        json={"content_type": "image/jpeg", "size": len(data)},
        headers=bearer(token),
    )
    ticket: dict[str, Any] = started.json()
    upload = ticket["upload"]
    await client.put(
        upload["url"].removeprefix("http://testserver"), content=data, headers=upload["headers"]
    )
    await client.post(f"/v1/media/{ticket['media_id']}/complete", headers=bearer(token))
    await run_jobs()
    return str(ticket["media_id"])


async def _published(client: AsyncClient, token: str, **overrides: Any) -> dict[str, Any]:
    created = await client.post("/v1/recipes", json=full_recipe(**overrides), headers=bearer(token))
    assert created.status_code == 201, created.text
    doc: dict[str, Any] = created.json()
    published = await client.post(f"/v1/recipes/{doc['id']}/publish", headers=bearer(token))
    assert published.status_code == 200, published.text
    return doc


async def test_card_and_crops_for_a_public_recipe(
    client: AsyncClient, db: AsyncSession, run_jobs: RunJobs, app: FastAPI
) -> None:
    token = (await verified_session(client, db))["access_token"]
    media_id = await _cover(client, token, run_jobs)
    doc = await _published(client, token, cover_media_id=media_id)
    base = f"/v1/recipes/{doc['id']}/share-image"

    card = await client.get(f"{base}/card")
    assert card.status_code == 200
    assert card.headers["content-type"] == "image/jpeg"
    assert card.headers["cache-control"] == "public, max-age=86400"
    assert card.content[:2] == b"\xff\xd8"
    for variant in ("16x9", "4x3", "1x1"):
        assert (await client.get(f"{base}/{variant}")).status_code == 200

    # Rendered once, then served from storage.
    stored = [p for p in app.state.storage.root.rglob("*.jpg") if "share" in p.parts]
    assert len(stored) == 4
    again = await client.get(f"{base}/card")
    assert again.content == card.content


async def test_recipe_without_a_photo_has_a_card_but_no_crops(
    client: AsyncClient, db: AsyncSession
) -> None:
    token = (await verified_session(client, db))["access_token"]
    doc = await _published(client, token)
    base = f"/v1/recipes/{doc['id']}/share-image"
    assert (await client.get(f"{base}/card")).status_code == 200
    assert (await client.get(f"{base}/16x9")).status_code == 404


@pytest.mark.parametrize(("visibility", "status"), [
    ("public", 200), ("unlisted", 200), ("private", 404),
])  # fmt: skip
async def test_follows_who_may_open_the_recipe(
    client: AsyncClient, db: AsyncSession, visibility: str, status: int
) -> None:
    token = (await verified_session(client, db))["access_token"]
    doc = await _published(client, token, visibility=visibility)
    response = await client.get(f"/v1/recipes/{doc['id']}/share-image/card")
    assert response.status_code == status


async def test_drafts_unknown_recipes_and_bad_variants(
    client: AsyncClient, db: AsyncSession
) -> None:
    token = (await verified_session(client, db))["access_token"]
    created = await client.post("/v1/recipes", json=full_recipe(), headers=bearer(token))
    draft = created.json()["id"]
    # Not even its author gets a preview of a draft: previews are for shared links.
    assert (
        await client.get(f"/v1/recipes/{draft}/share-image/card", headers=bearer(token))
    ).status_code == 404
    missing = "01a26335-8d29-7438-b2c6-6cbbb71c7a07"
    assert (await client.get(f"/v1/recipes/{missing}/share-image/card")).status_code == 404
    assert (await client.get(f"/v1/recipes/{draft}/share-image/huge")).status_code == 422


def test_storage_key_changes_with_title_cover_and_drawing() -> None:
    import uuid

    rid = uuid.uuid4()
    first = storage_key(rid, "עוגה", "u/1/lg.webp", "card")
    assert first.startswith(f"share/{rid}/")
    assert first.endswith("/card.jpg")
    assert storage_key(rid, "עוגה חדשה", "u/1/lg.webp", "card") != first
    assert storage_key(rid, "עוגה", "u/2/lg.webp", "card") != first
    assert RENDER_VERSION >= 1
