from typing import Any

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from tests.helpers import bearer, register, verified_session

URL = "/v1/me/food-preferences"


async def _publish(client: AsyncClient, token: str, title: str, names: list[str]) -> str:
    body = {
        "title": title,
        "language": "he",
        "visibility": "public",
        "ingredient_sections": [{"items": [{"name": n} for n in names]}],
        "step_sections": [{"steps": [{"text": "מבשלים."}]}],
    }
    created = await client.post("/v1/recipes", json=body, headers=bearer(token))
    assert created.status_code == 201, created.text
    recipe_id: str = created.json()["id"]
    published = await client.post(f"/v1/recipes/{recipe_id}/publish", headers=bearer(token))
    assert published.status_code == 200, published.text
    return recipe_id


def _titles(page: dict[str, Any]) -> set[str]:
    return {item["title"] for item in page["items"]}


async def test_defaults_before_anything_is_saved(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    response = await client.get(URL, headers=bearer(token))
    assert response.status_code == 200
    assert response.headers["cache-control"] == "private, no-store"
    assert response.json() == {
        "diet": "omnivore",
        "kosher": "none",
        "allergens": [],
        "hide_unsuitable": False,
        "asked_at": None,
    }


async def test_needs_sign_in(client: AsyncClient) -> None:
    assert (await client.get(URL)).status_code == 401
    assert (await client.put(URL, json={})).status_code == 401
    assert (await client.post(f"{URL}/asked")).status_code == 401
    assert (await client.delete(URL)).status_code == 401


async def test_save_replace_and_delete(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    saved = await client.put(
        URL,
        json={
            "diet": "pescatarian",
            "kosher": "none",
            "allergens": ["sesame", "peanuts", "shellfish", "fava"],
            "hide_unsuitable": True,
        },
        headers=bearer(token),
    )
    assert saved.status_code == 200, saved.text
    body = saved.json()
    # Returned in the catalog's order, not the order sent.
    assert body["allergens"] == ["peanuts", "sesame", "shellfish", "fava"]
    assert body["diet"] == "pescatarian"
    assert body["hide_unsuitable"] is True
    assert body["asked_at"] is not None
    assert (await client.get(URL, headers=bearer(token))).json() == body

    replaced = (
        await client.put(URL, json={"kosher": "kosher_separate"}, headers=bearer(token))
    ).json()
    assert (replaced["diet"], replaced["kosher"], replaced["allergens"]) == (
        "omnivore",
        "kosher_separate",
        [],
    )

    assert (await client.delete(URL, headers=bearer(token))).status_code == 204
    assert (await client.get(URL, headers=bearer(token))).json()["asked_at"] is None


async def test_kosher_drops_shellfish(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    body = (
        await client.put(
            URL, json={"kosher": "kosher", "allergens": ["shellfish", "egg"]}, headers=bearer(token)
        )
    ).json()
    assert body["allergens"] == ["egg"]


async def test_validation(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    unknown = await client.put(URL, json={"allergens": ["gluten", "kryptonite"]}, headers=bearer(token))
    assert unknown.status_code == 422
    assert unknown.json()["errors"][0]["loc"] == ["allergens", 1]
    assert unknown.json()["errors"][0]["code"] == "unknown_allergen"
    bad_diet = await client.put(URL, json={"diet": "carnivore"}, headers=bearer(token))
    assert bad_diet.status_code == 422
    extra = await client.put(URL, json={"spicy": True}, headers=bearer(token))
    assert extra.status_code == 422


async def test_skip_records_the_question_only(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    skipped = await client.post(f"{URL}/asked", headers=bearer(token))
    assert skipped.status_code == 200
    first = skipped.json()
    assert first["asked_at"] is not None
    assert first["allergens"] == []

    await client.put(URL, json={"allergens": ["egg"]}, headers=bearer(token))
    again = (await client.post(f"{URL}/asked", headers=bearer(token))).json()
    assert again["allergens"] == ["egg"]


async def test_allergen_list(client: AsyncClient) -> None:
    response = await client.get("/v1/allergens")
    assert response.status_code == 200
    items = response.json()
    codes = [i["code"] for i in items]
    assert codes[:3] == ["gluten", "dairy", "egg"]
    assert {"sulphites", "lupin", "fava"} <= set(codes)
    fava = next(i for i in items if i["code"] == "fava")
    assert fava == {"code": "fava", "name": "פול (פביזם)", "kind": "sensitivity"}
    english = (await client.get("/v1/allergens", params={"locale": "en"})).json()
    assert english[0] == {"code": "gluten", "name": "Gluten", "kind": "allergen"}


async def test_recipe_carries_food_facts(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    body = {
        "title": "עוגה",
        "ingredient_sections": [{"items": [{"name": "קמח"}, {"name": "חמאה"}, {"name": "ביצה"}]}],
    }
    created = (await client.post("/v1/recipes", json=body, headers=bearer(token))).json()
    assert created["food"] == {
        "allergens": ["dairy", "egg", "gluten"],
        "diet_level": "vegetarian",
        "kosher_class": "dairy",
    }
    body["ingredient_sections"][0]["items"] = [{"name": "עגבנייה"}]  # type: ignore[index]
    replaced = await client.put(
        f"/v1/recipes/{created['id']}",
        json=body,
        headers={**bearer(token), "If-Match": str(created["version"])},
    )
    assert replaced.status_code == 200, replaced.text
    assert replaced.json()["food"] == {
        "allergens": [],
        "diet_level": "vegan",
        "kosher_class": "parve",
    }


async def test_lists_for_me(client: AsyncClient, db: AsyncSession) -> None:
    author = (await verified_session(client, db))["access_token"]
    await _publish(client, author, "סלט", ["עגבנייה"])
    await _publish(client, author, "שרימפס", ["שרימפס"])
    await _publish(client, author, "עוף בחמאה", ["עוף", "חמאה"])
    await _publish(client, author, "חמאת בוטנים", ["חמאת בוטנים"])
    await _publish(client, author, "סלמון", ["סלמון"])
    everything = {"סלט", "שרימפס", "עוף בחמאה", "חמאת בוטנים", "סלמון"}

    viewer = (await register(client, email="v@example.com"))["access_token"]
    # Nothing saved: for_me changes nothing.
    page = (await client.get("/v1/recipes", params={"for_me": True}, headers=bearer(viewer))).json()
    assert _titles(page) == everything

    await client.put(
        URL,
        json={"kosher": "kosher_separate", "allergens": ["peanuts"]},
        headers=bearer(viewer),
    )
    assert _titles((await client.get("/v1/recipes", headers=bearer(viewer))).json()) == everything
    for_me = (
        await client.get("/v1/recipes", params={"for_me": True}, headers=bearer(viewer))
    ).json()
    assert _titles(for_me) == {"סלט", "סלמון"}
    discover = (
        await client.get("/v1/feed/discover", params={"for_me": True}, headers=bearer(viewer))
    ).json()
    assert _titles(discover) == {"סלט", "סלמון"}

    # Vegetarian and hiding everywhere: no fish either, and no need to ask.
    await client.put(
        URL,
        json={"diet": "vegetarian", "kosher": "kosher_separate", "hide_unsuitable": True},
        headers=bearer(viewer),
    )
    assert _titles((await client.get("/v1/recipes", headers=bearer(viewer))).json()) == {
        "סלט",
        "חמאת בוטנים",
    }

    # Signed out: for_me has no one to fit.
    signed_out = (await client.get("/v1/recipes", params={"for_me": True})).json()
    assert _titles(signed_out) == everything
