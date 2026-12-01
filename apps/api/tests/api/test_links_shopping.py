"""Recipe links, shopping list and search by ingredients."""

from typing import Any

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from tests.api.test_recipes import full_recipe
from tests.api.test_social import _published, _users
from tests.helpers import bearer


async def test_recipe_links_are_classified(client: AsyncClient, db: AsyncSession) -> None:
    author, _ = await _users(client, db)
    recipe = await _published(
        client,
        author["access_token"],
        links=[
            "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
            "https://www.instagram.com/p/C1abcDEF/",
            "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
        ],
    )
    assert [(link["platform"], link["kind"]) for link in recipe["links"]] == [
        ("youtube", "video"),
        ("instagram", "post"),
    ]
    assert recipe["links"][0]["embed_url"].endswith("/embed/dQw4w9WgXcQ")
    r = await client.post(
        "/v1/recipes",
        json=full_recipe(links=["not a url"]),
        headers=bearer(author["access_token"]),
    )
    assert r.status_code == 422


async def test_shopping_list_flow(client: AsyncClient, db: AsyncSession) -> None:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    token = reader["access_token"]
    body: dict[str, Any] = {
        "items": [
            {"text": "800 g tomatoes", "recipe_id": recipe["id"]},
            {"text": "4 eggs", "recipe_id": recipe["id"]},
            {"text": "4 eggs", "recipe_id": recipe["id"]},
            {"text": "bread"},
        ]
    }
    r = await client.post("/v1/shopping-list/items", json=body, headers=bearer(token))
    assert r.status_code == 201, r.text
    added = r.json()
    assert [i["text"] for i in added] == ["800 g tomatoes", "4 eggs", "bread"]
    assert added[0]["recipe_title"] == recipe["title"]
    # Adding the same recipe's lines again does not duplicate them.
    again = await client.post("/v1/shopping-list/items", json=body, headers=bearer(token))
    assert again.json() == []

    item = added[0]["id"]
    r = await client.patch(
        f"/v1/shopping-list/items/{item}", json={"checked": True}, headers=bearer(token)
    )
    assert r.json()["checked"] is True
    listing = (await client.get("/v1/shopping-list", headers=bearer(token))).json()
    assert listing[-1]["id"] == item  # ticked items sink to the bottom

    # Other users cannot touch it.
    r = await client.patch(
        f"/v1/shopping-list/items/{item}",
        json={"checked": False},
        headers=bearer(author["access_token"]),
    )
    assert r.status_code == 404

    assert (await client.delete("/v1/shopping-list", headers=bearer(token))).status_code == 204
    assert len((await client.get("/v1/shopping-list", headers=bearer(token))).json()) == 2
    r = await client.delete("/v1/shopping-list?checked_only=false", headers=bearer(token))
    assert r.status_code == 204
    assert (await client.get("/v1/shopping-list", headers=bearer(token))).json() == []
    assert (await client.get("/v1/shopping-list")).status_code == 401


async def test_search_by_ingredients(client: AsyncClient, db: AsyncSession) -> None:
    author, _ = await _users(client, db)
    shakshuka = await _published(client, author["access_token"])  # oil, tomatoes, eggs, salt
    pasta = await _published(
        client,
        author["access_token"],
        title="Pasta pomodoro",
        ingredient_sections=[
            {
                "items": [
                    {"name": "pasta", "quantity": {"min": 500}, "unit_code": "g"},
                    {"name": "tomatoes", "quantity": {"min": 400}, "unit_code": "g"},
                    {"name": "basil", "optional": True},
                ]
            }
        ],
        step_sections=[{"steps": [{"text": "Boil the pasta."}]}],
    )
    r = await client.get("/v1/recipes/by-ingredients?have=Pasta&have=tomatoes&have=rice")
    assert r.status_code == 200, r.text
    items = r.json()["items"]
    assert [i["recipe"]["id"] for i in items] == [pasta["id"], shakshuka["id"]]
    assert items[0]["matched"] == ["pasta", "tomatoes"]
    assert items[0]["missing_count"] == 0
    assert items[0]["total_count"] == 2  # basil is optional
    assert items[1]["matched"] == ["tomatoes"]
    assert items[1]["missing_count"] == 3

    r = await client.get("/v1/recipes/by-ingredients?have=chocolate")
    assert r.json()["items"] == []
    assert (await client.get("/v1/recipes/by-ingredients")).status_code == 422
