from typing import Any

from httpx import AsyncClient
from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.ingredients.sync import link_unmatched_lines
from app.modules.recipes.models import RecipeIngredient
from app.modules.taxonomy.models import IngredientCatalog
from tests.helpers import bearer, register


def recipe(items: list[dict[str, Any]], language: str = "he") -> dict[str, Any]:
    return {
        "title": "Test",
        "language": language,
        "servings": {"amount": 2},
        "ingredient_sections": [{"items": items}],
    }


def lines(doc: dict[str, Any]) -> list[dict[str, Any]]:
    return [i for s in doc["ingredient_sections"] for i in s["items"]]


async def _create(client: AsyncClient, token: str, body: dict[str, Any]) -> dict[str, Any]:
    response = await client.post("/v1/recipes", json=body, headers=bearer(token))
    assert response.status_code == 201, response.text
    result: dict[str, Any] = response.json()
    return result


async def test_catalog_is_listed_by_category(client: AsyncClient) -> None:
    response = await client.get("/v1/ingredients")
    assert response.status_code == 200
    assert response.headers["cache-control"] == "public, max-age=300"
    items = response.json()
    assert len(items) > 250
    assert items[0]["category"] == "vegetables"
    flour = next(i for i in items if i["slug"] == "flour")
    assert flour["name"] == "קמח"
    assert set(flour) == {"id", "slug", "name", "name_plural", "category", "image_url", "pending"}

    english = (await client.get("/v1/ingredients", params={"locale": "en", "limit": 3})).json()
    assert len(english) == 3


async def test_search_finds_by_start_of_name_in_any_language(client: AsyncClient) -> None:
    hebrew = (await client.get("/v1/ingredients", params={"q": "קמ"})).json()
    assert hebrew[0]["slug"] == "flour"
    english = (await client.get("/v1/ingredients", params={"q": "olive o", "locale": "en"})).json()
    assert english[0]["slug"] == "olive_oil"
    assert english[0]["name"] == "olive oil"


async def test_categories_and_detail(client: AsyncClient) -> None:
    categories = (await client.get("/v1/ingredients/categories", params={"locale": "en"})).json()
    assert categories[0]["code"] == "vegetables"
    assert categories[0]["name"] == "Vegetables"
    assert "/v1/ingredients/images/category-vegetables.svg?v=" in categories[0]["image_url"]

    detail = (await client.get("/v1/ingredients/bread_flour")).json()
    assert detail["parent"]["slug"] == "flour"
    assert {"code": "gluten", "name": "גלוטן"} in detail["allergens"]
    family = (await client.get("/v1/ingredients/flour")).json()
    assert "bread_flour" in [c["slug"] for c in family["children"]]
    assert (await client.get("/v1/ingredients/no_such_thing")).status_code == 404


async def test_images_only_serve_shipped_drawings(client: AsyncClient) -> None:
    assert (await client.get("/v1/ingredients/images/nope.svg")).status_code == 404
    assert (await client.get("/v1/ingredients/images/..%2Fcatalog.svg")).status_code == 404


async def test_match_names(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    response = await client.post(
        "/v1/ingredients/match",
        json={"names": ["קמח לבן", "olive oil", "משהו אחר"]},
        headers=bearer(token),
    )
    assert response.status_code == 200
    flour, oil, other = response.json()
    assert (flour["ingredient"]["slug"], flour["ingredient"]["name"]) == ("flour", "קמח")
    assert (oil["ingredient"]["slug"], oil["ingredient"]["name"]) == ("olive_oil", "olive oil")
    assert other == {"text": "משהו אחר", "ingredient": None, "confidence": None}
    unauthenticated = await client.post("/v1/ingredients/match", json={"names": ["x"]})
    assert unauthenticated.status_code == 401


async def test_parse_links_catalog_items(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    parsed = (
        await client.post(
            "/v1/parse/ingredients",
            json={"text": "2 כוסות קמח\nמלח ופלפל לפי הטעם"},
            headers=bearer(token),
        )
    ).json()
    assert parsed[0]["ingredient"]["slug"] == "flour"
    assert parsed[1]["ingredient"] is None


async def test_saving_a_recipe_links_lines_by_name(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    doc = await _create(
        client,
        token,
        recipe([{"name": "קמח"}, {"name": "בצל גדול"}, {"name": "קסם סודי"}]),
    )
    flour, onion, secret = lines(doc)
    assert flour["ingredient"]["slug"] == "flour"
    assert flour["ingredient_id"] == flour["ingredient"]["id"]
    assert flour["match_source"] == "auto"
    assert onion["ingredient"]["name"] == "בצל"
    assert (secret["ingredient"], secret["match_source"]) == (None, None)

    english = await _create(client, token, recipe([{"name": "flour"}], language="en"))
    assert lines(english)[0]["ingredient"]["name"] == "flour"


async def test_author_choice_and_unlink_are_kept(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    catalog = (await client.get("/v1/ingredients", params={"q": "שמן זית"})).json()
    olive = catalog[0]
    doc = await _create(
        client,
        token,
        recipe(
            [
                {"name": "שמן", "ingredient_id": olive["id"]},
                {"name": "קמח", "unlinked": True},
                {"name": "שמן זית", "ingredient_id": olive["id"]},
            ]
        ),
    )
    picked, unlinked, same_as_auto = lines(doc)
    assert (picked["ingredient"]["slug"], picked["match_source"]) == ("olive_oil", "author")
    assert (unlinked["ingredient"], unlinked["match_source"]) == (None, "none")
    assert same_as_auto["match_source"] == "auto"


async def test_unknown_catalog_id_is_a_field_error(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    response = await client.post(
        "/v1/recipes",
        json=recipe([{"name": "x", "ingredient_id": "00000000-0000-7000-8000-000000000000"}]),
        headers=bearer(token),
    )
    assert response.status_code == 422
    error = response.json()["errors"][0]
    assert error["code"] == "unknown_ingredient"
    assert error["loc"] == ["body", "ingredient_sections", 0, "items", 0, "ingredient_id"]


async def test_backfill_links_old_lines_once(client: AsyncClient, db: AsyncSession) -> None:
    token = (await register(client))["access_token"]
    doc = await _create(client, token, recipe([{"name": "קמח"}, {"name": "סוכר"}]))
    ids = [line["id"] for line in lines(doc)]
    # Lines saved before the catalog existed: no link and never looked up.
    await db.execute(
        update(RecipeIngredient)
        .where(RecipeIngredient.id.in_(ids))
        .values(ingredient_id=None, match_source=None)
    )
    assert await link_unmatched_lines(db) >= 2
    rows = (
        await db.execute(
            select(RecipeIngredient.match_source, IngredientCatalog.slug)
            .join(IngredientCatalog, IngredientCatalog.id == RecipeIngredient.ingredient_id)
            .where(RecipeIngredient.id.in_(ids))
            .order_by(RecipeIngredient.position)
        )
    ).all()
    assert [tuple(r) for r in rows] == [("auto", "flour"), ("auto", "sugar")]


async def test_images_serve_a_drawing_with_a_long_cache(client: AsyncClient) -> None:
    listed = (await client.get("/v1/ingredients", params={"q": "עגבנייה"})).json()
    url = listed[0]["image_url"]
    assert "/v1/ingredients/images/tomato.svg?v=" in url
    res = await client.get(url[url.index("/v1/") :])
    assert res.status_code == 200
    assert res.headers["content-type"].startswith("image/svg+xml")
    assert "immutable" in res.headers["cache-control"]
    assert res.text.startswith("<svg")
