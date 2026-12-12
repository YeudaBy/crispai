"""Anonymous recipe pages and public lists are kept in Valkey, and never served once stale."""

from pathlib import Path
from typing import Any

from fastapi import FastAPI
from httpx import ASGITransport, AsyncClient
from redis.asyncio import Redis
from sqlalchemy import update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.cache import ResponseCache
from app.main import create_app
from app.modules.media.public import IMMUTABLE
from app.modules.recipes.models import ModerationState, Recipe
from tests.api.test_recipes import full_recipe
from tests.conftest import make_settings
from tests.helpers import bearer, register, verified_session

OWNER = "0193f1a2-7b4c-7d8e-9f01-23456789abcd"
MEDIA = "0193f1a2-7b4c-7d8e-9f01-23456789abce"


async def _published(client: AsyncClient, token: str, **overrides: Any) -> dict[str, Any]:
    created = await client.post("/v1/recipes", json=full_recipe(**overrides), headers=bearer(token))
    assert created.status_code == 201, created.text
    doc: dict[str, Any] = created.json()
    published = await client.post(f"/v1/recipes/{doc['id']}/publish", headers=bearer(token))
    assert published.status_code == 200, published.text
    result: dict[str, Any] = published.json()
    return result


async def _keys(redis: Redis, pattern: str) -> list[bytes]:
    return [key async for key in redis.scan_iter(match=pattern)]


async def _rename_quietly(db: AsyncSession, recipe_id: str, title: str) -> None:
    """Change a row behind the API's back (same version and timestamp): a cache hit won't see it."""
    await db.execute(
        update(Recipe)
        .where(Recipe.id == recipe_id)
        .values(title=title, updated_at=Recipe.updated_at)
    )
    await db.flush()


async def test_anonymous_recipe_page_is_cached_until_the_recipe_changes(
    client: AsyncClient, db: AsyncSession, redis: Redis
) -> None:
    token = (await verified_session(client, db))["access_token"]
    doc = await _published(client, token)
    url = f"/v1/recipes/{doc['id']}"

    first = await client.get(url)
    assert first.status_code == 200
    assert first.headers["etag"] == f'"{doc["version"]}"'
    assert len(await _keys(redis, f"rc:*:recipe:{doc['id']}")) == 1

    await _rename_quietly(db, doc["id"], "Changed in the database")
    cached = await client.get(url)
    assert cached.json() == first.json()

    # A real edit bumps the version, so the next visitor gets the new page at once.
    edited = await client.put(
        url,
        json=full_recipe(title="Green shakshuka"),
        headers={**bearer(token), "If-Match": f'"{doc["version"]}"'},
    )
    assert edited.status_code == 200, edited.text
    fresh = await client.get(url)
    assert fresh.json()["title"] == "Green shakshuka"


async def test_hidden_archived_and_deleted_recipes_are_never_served_from_the_cache(
    client: AsyncClient, db: AsyncSession
) -> None:
    token = (await verified_session(client, db))["access_token"]
    hidden, archived, deleted = [await _published(client, token) for _ in range(3)]
    for doc in (hidden, archived, deleted):
        assert (await client.get(f"/v1/recipes/{doc['id']}")).status_code == 200

    # Moderation changes the row directly (no new version, no cache call).
    await db.execute(
        update(Recipe)
        .where(Recipe.id == hidden["id"])
        .values(moderation_state=ModerationState.HIDDEN)
    )
    await db.flush()
    await client.post(f"/v1/recipes/{archived['id']}/archive", headers=bearer(token))
    await client.delete(f"/v1/recipes/{deleted['id']}", headers=bearer(token))

    for doc in (hidden, archived, deleted):
        assert (await client.get(f"/v1/recipes/{doc['id']}")).status_code == 404


async def test_signed_in_viewers_and_scaled_pages_skip_the_cache(
    client: AsyncClient, db: AsyncSession, redis: Redis
) -> None:
    token = (await verified_session(client, db))["access_token"]
    doc = await _published(client, token)
    url = f"/v1/recipes/{doc['id']}"
    reader = (await register(client, email="reader@example.com"))["access_token"]
    await client.post(f"{url}/like", headers=bearer(reader))

    mine = await client.get(url, headers=bearer(reader))
    assert mine.json()["viewer"]["liked"] is True
    assert (await client.get(url, params={"servings": 8})).json()["servings"]["amount"] == "8"
    assert await _keys(redis, "rc:*:recipe:*") == []

    anonymous = await client.get(url)
    assert anonymous.json()["viewer"]["liked"] is False


async def test_public_lists_are_cached_and_refreshed_when_a_recipe_is_published(
    client: AsyncClient, db: AsyncSession, redis: Redis
) -> None:
    token = (await verified_session(client, db))["access_token"]
    first = await _published(client, token, title="First")

    before = (await client.get("/v1/feed/discover")).json()
    assert [r["id"] for r in before["items"]] == [first["id"]]
    assert len(await _keys(redis, "rc:*:list:*")) == 1

    await _rename_quietly(db, first["id"], "Renamed quietly")
    assert (await client.get("/v1/feed/discover")).json() == before

    second = await _published(client, token, title="Second")
    after = (await client.get("/v1/feed/discover")).json()
    assert [r["id"] for r in after["items"]] == [second["id"], first["id"]]


async def test_cache_can_be_turned_off(
    tmp_path: Path, test_sessionmaker: Any, db: AsyncSession, redis: Redis
) -> None:
    app: FastAPI = create_app(
        make_settings(storage_local_path=tmp_path / "media", response_cache_seconds=0)
    )
    async with app.router.lifespan_context(app):
        app.state.sessionmaker = test_sessionmaker
        async with AsyncClient(transport=ASGITransport(app=app), base_url="http://testserver") as c:
            token = (await verified_session(c, db))["access_token"]
            doc = await _published(c, token)
            assert (await c.get(f"/v1/recipes/{doc['id']}")).status_code == 200
            assert (await c.get("/v1/feed/discover")).status_code == 200
    assert await _keys(redis, "rc:*") == []


async def test_cache_fails_open_when_valkey_is_unreachable() -> None:
    down = Redis.from_url("redis://127.0.0.1:1/0", socket_connect_timeout=0.2)
    cache = ResponseCache(down, ttl_seconds=60)
    try:
        assert await cache.get("rc:x") is None
        assert await cache.lists_generation() is None
        await cache.set("rc:x", b"1")
        await cache.delete("rc:x")
        await cache.bump_lists()
    finally:
        await down.aclose()


async def test_finished_media_sizes_are_cached_for_a_year(
    app: FastAPI, client: AsyncClient
) -> None:
    root: Path = app.state.storage.root
    (root / "u" / OWNER / MEDIA).mkdir(parents=True)
    (root / "u" / OWNER / MEDIA / "md.webp").write_bytes(b"RIFF....WEBP")
    (root / "notes.txt").write_text("hello")

    photo = await client.get(f"/media/u/{OWNER}/{MEDIA}/md.webp")
    assert photo.status_code == 200
    assert photo.headers["cache-control"] == IMMUTABLE

    again = await client.get(
        f"/media/u/{OWNER}/{MEDIA}/md.webp", headers={"If-None-Match": photo.headers["etag"]}
    )
    assert again.status_code == 304
    assert again.headers["cache-control"] == IMMUTABLE

    other = await client.get("/media/notes.txt")
    assert other.status_code == 200
    assert "cache-control" not in other.headers
