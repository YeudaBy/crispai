"""The Android client writes a missing optional query parameter as `name=` (Dec 14 Saved bug)."""

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from tests.api.test_social import _published, _users
from tests.helpers import bearer


async def test_saved_tab_requests_from_the_android_app_succeed(
    client: AsyncClient, db: AsyncSession
) -> None:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    token = bearer(reader["access_token"])
    await client.post(f"/v1/recipes/{recipe['id']}/save", headers=token)

    # Exactly what the generated Dart client sends for collectionsListMine().
    mine = await client.get("/v1/collections?recipe_id=", headers=token)
    assert mine.status_code == 200, mine.text
    saved = next(c for c in mine.json() if c["is_default"])
    assert saved["contains_recipe"] is None

    recs = await client.get(f"/v1/collections/{saved['id']}/recipes?cursor=", headers=token)
    assert recs.status_code == 200, recs.text
    assert [r["id"] for r in recs.json()["items"]] == [recipe["id"]]


async def test_filled_values_still_count_and_bad_ones_still_fail(
    client: AsyncClient, db: AsyncSession
) -> None:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    token = bearer(reader["access_token"])
    await client.post(f"/v1/recipes/{recipe['id']}/save", headers=token)

    r = await client.get(f"/v1/collections?cursor=&recipe_id={recipe['id']}", headers=token)
    assert r.status_code == 200
    assert next(c for c in r.json() if c["is_default"])["contains_recipe"] is True

    r = await client.get("/v1/collections?recipe_id=not-a-uuid", headers=token)
    assert r.status_code == 422

    found = await client.get("/v1/recipes?q=%D7%A9%D7%A7%D7%A9%D7%95%D7%A7%D7%94&difficulty=")
    assert found.status_code == 200, found.text
