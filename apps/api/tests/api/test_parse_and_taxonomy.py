from httpx import AsyncClient

from tests.helpers import bearer, register


async def test_parse_ingredients(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    response = await client.post(
        "/v1/parse/ingredients",
        json={"text": "2 cups flour, sifted\n\n3 ביצים\nsalt to taste"},
        headers=bearer(token),
    )
    assert response.status_code == 200
    parsed = response.json()
    assert [(p["name"], p["unit_code"]) for p in parsed] == [
        ("flour", "cup"),
        ("ביצים", None),
        ("salt", None),
    ]
    assert parsed[0]["quantity"] == {"min": "2", "max": None}
    assert parsed[0]["note"] == "sifted"


async def test_parse_timers(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    response = await client.post(
        "/v1/parse/timers", json={"text": "Bake 25–30 minutes."}, headers=bearer(token)
    )
    assert response.json() == [
        {
            "duration_seconds": 1500,
            "max_seconds": 1800,
            "start": 5,
            "end": 18,
            "text": "25–30 minutes",
        }
    ]


async def test_parsing_requires_auth(client: AsyncClient) -> None:
    assert (await client.post("/v1/parse/timers", json={"text": "x"})).status_code == 401


async def test_taxonomy_lists_are_public_and_localized(client: AsyncClient) -> None:
    units = (await client.get("/v1/units", params={"locale": "en"})).json()
    cup = next(u for u in units if u["code"] == "cup")
    assert (cup["name"], cup["name_plural"], cup["dimension"]) == ("cup", "cups", "volume")

    categories = await client.get("/v1/categories", params={"locale": "he"})
    assert categories.headers["cache-control"] == "public, max-age=300"
    assert categories.json()[0] == {
        "id": categories.json()[0]["id"],
        "slug": "breakfast",
        "name": "ארוחת בוקר",
    }
    flags = (await client.get("/v1/dietary-flags", params={"locale": "en"})).json()
    assert {"code": "vegan", "name": "Vegan"} in flags
    cuisines = (await client.get("/v1/cuisines")).json()
    assert any(c["slug"] == "israeli" for c in cuisines)


async def test_tag_autocomplete(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    await client.post(
        "/v1/recipes", json={"title": "x", "tags": ["Breakfast", "bread"]}, headers=bearer(token)
    )
    tags = (await client.get("/v1/tags", params={"q": "BRE"})).json()
    assert {t["slug"] for t in tags} == {"breakfast", "bread"}
    assert (await client.get("/v1/tags", params={"q": "zzz"})).json() == []


async def test_parse_ingredients_with_sections(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    response = await client.post(
        "/v1/parse/ingredients",
        json={"text": "200 גרם קמח\nלציפוי:\n100 גרם שוקולד מריר"},
        headers=bearer(token),
    )
    assert [(p["section"], p["name"]) for p in response.json()] == [
        (None, "קמח"),
        ("לציפוי", "שוקולד מריר"),
    ]
