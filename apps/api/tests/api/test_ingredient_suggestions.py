"""Authors add ingredients the catalog lacks; staff approve or turn them down."""

from typing import Any

from fastapi import FastAPI
from httpx import AsyncClient
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.ingredients.service import invalidate_catalog
from app.modules.moderation.models import AuditLog
from app.modules.recipes.models import RecipeIngredient
from app.modules.users.models import Role
from tests.api.test_ingredients import lines, recipe
from tests.api.test_moderation import _staff
from tests.helpers import bearer, register, verified_session


async def _suggest(client: AsyncClient, token: str, name: str, **extra: Any) -> dict[str, Any]:
    response = await client.post(
        "/v1/ingredients", json={"name": name, **extra}, headers=bearer(token)
    )
    assert response.status_code in (200, 201), response.text
    body: dict[str, Any] = response.json()
    return body


async def _recipe_with(client: AsyncClient, token: str, ingredient_id: str) -> dict[str, Any]:
    body = recipe(
        [
            {
                "name": "זעתר טרי",
                "raw_text": "חופן זעתר טרי",
                "ingredient_id": ingredient_id,
            }
        ]
    )
    body["step_sections"] = [{"steps": [{"text": "מפזרים מעל."}]}]
    body["visibility"] = "public"
    response = await client.post("/v1/recipes", json=body, headers=bearer(token))
    assert response.status_code == 201, response.text
    doc: dict[str, Any] = response.json()
    return doc


async def test_an_author_adds_an_ingredient_and_only_they_see_it(
    client: AsyncClient, db: AsyncSession
) -> None:
    invalidate_catalog()
    dana = (await verified_session(client, db))["access_token"]
    other = (await register(client, email="omer@example.com", display_name="Omer"))["access_token"]

    added = await client.post(
        "/v1/ingredients", json={"name": "  זעתר טרי ", "category": "herbs"}, headers=bearer(dana)
    )
    assert added.status_code == 201, added.text
    item = added.json()
    assert item["name"] == "זעתר טרי"
    assert item["pending"] is True
    assert item["category"] == "herbs"
    assert "category-herbs.svg" in item["image_url"]

    # Asking again with the same name gives back the same ingredient.
    again = await _suggest(client, dana, "זעתר  טרי")
    assert again["id"] == item["id"]

    mine = await client.get("/v1/ingredients", params={"q": "זעתר"}, headers=bearer(dana))
    assert mine.headers["cache-control"] == "private, no-store"
    assert mine.json()[0]["id"] == item["id"]
    theirs = (
        await client.get("/v1/ingredients", params={"q": "זעתר"}, headers=bearer(other))
    ).json()
    anonymous = (await client.get("/v1/ingredients", params={"q": "זעתר"})).json()
    assert item["id"] not in {i["id"] for i in theirs + anonymous}
    assert (await client.get(f"/v1/ingredients/{item['slug']}")).status_code == 404

    doc = await _recipe_with(client, dana, item["id"])
    line = lines(doc)[0]
    assert line["ingredient"]["id"] == item["id"]
    assert line["ingredient"]["pending"] is True
    assert line["match_source"] == "author"

    published = await client.post(f"/v1/recipes/{doc['id']}/publish", headers=bearer(dana))
    assert published.status_code == 200, published.text
    seen = (await client.get(f"/v1/recipes/{doc['id']}", headers=bearer(other))).json()
    assert lines(seen)[0]["ingredient"] is None

    # Someone else can't link their lines to it.
    body = recipe([{"name": "זעתר", "raw_text": "זעתר", "ingredient_id": item["id"]}])
    refused = await client.post("/v1/recipes", json=body, headers=bearer(other))
    assert refused.status_code == 422
    assert refused.json()["errors"][0]["code"] == "unknown_ingredient"


async def test_a_name_the_catalog_has_returns_the_catalog_item(client: AsyncClient) -> None:
    dana = (await register(client))["access_token"]
    response = await client.post("/v1/ingredients", json={"name": "קמח"}, headers=bearer(dana))
    assert response.status_code == 200
    assert response.json()["slug"] == "flour"
    assert response.json()["pending"] is False


async def test_adding_needs_a_name_a_known_category_and_a_sign_in(client: AsyncClient) -> None:
    anonymous = await client.post("/v1/ingredients", json={"name": "x"})
    assert anonymous.status_code == 401
    dana = (await register(client))["access_token"]
    blank = await client.post("/v1/ingredients", json={"name": "   "}, headers=bearer(dana))
    assert blank.status_code == 422
    symbols = await client.post("/v1/ingredients", json={"name": "!!!"}, headers=bearer(dana))
    assert symbols.status_code == 422
    unknown = await client.post(
        "/v1/ingredients", json={"name": "יוזו", "category": "nope"}, headers=bearer(dana)
    )
    assert unknown.status_code == 422
    assert unknown.json()["errors"][0]["code"] == "unknown_category"


async def test_staff_approve_with_better_names_and_everyone_sees_it(
    app: FastAPI, client: AsyncClient, db: AsyncSession
) -> None:
    invalidate_catalog()
    author = await verified_session(client, db, email="cook@example.com", display_name="Cook")
    token = author["access_token"]
    item = await _suggest(client, token, "זעתר טרי")
    doc = await _recipe_with(client, token, item["id"])
    staff = await _staff(app, client, db)

    member = await client.get("/v1/admin/ingredients", headers=bearer(token))
    assert member.status_code == 403
    queue = (await client.get("/v1/admin/ingredients", headers=staff)).json()
    assert [q["id"] for q in queue] == [item["id"]]
    assert queue[0]["lines"] == 1
    assert queue[0]["created_by"]["handle"] == author["user"]["handle"]
    assert queue[0]["names"] == {"he": "זעתר טרי"}

    oil = (await client.get("/v1/ingredients", params={"q": "שמן זית"})).json()[0]
    bad_parent = await client.post(
        f"/v1/admin/ingredients/{item['id']}/approve",
        json={"parent_id": item["id"]},
        headers=staff,
    )
    assert bad_parent.status_code == 422
    approved = await client.post(
        f"/v1/admin/ingredients/{item['id']}/approve",
        json={"name_en": "fresh za'atar", "parent_id": oil["id"]},
        headers=staff,
    )
    assert approved.status_code == 200, approved.text
    assert approved.json()["status"] == "active"
    assert approved.json()["names"] == {"he": "זעתר טרי", "en": "fresh za'atar"}

    twice = await client.post(f"/v1/admin/ingredients/{item['id']}/approve", json={}, headers=staff)
    assert twice.status_code == 409

    found = (await client.get("/v1/ingredients", params={"q": "fresh za", "locale": "en"})).json()
    assert found[0]["id"] == item["id"]
    assert found[0]["pending"] is False
    seen = (await client.get(f"/v1/recipes/{doc['id']}", headers=bearer(token))).json()
    assert lines(seen)[0]["ingredient"]["pending"] is False

    audit = (
        await db.execute(select(AuditLog).where(AuditLog.action == "ingredient.approve"))
    ).scalar_one()
    assert audit.after is not None
    assert audit.after["status"] == "active"
    done = (
        await client.get("/v1/admin/ingredients", params={"status": "active"}, headers=staff)
    ).json()
    assert [d["id"] for d in done] == [item["id"]]


async def test_staff_turn_down_and_move_lines_to_an_existing_ingredient(
    app: FastAPI, client: AsyncClient, db: AsyncSession
) -> None:
    invalidate_catalog()
    author = await verified_session(client, db, email="cook@example.com", display_name="Cook")
    token = author["access_token"]
    first = await _suggest(client, token, "קמח כוסמין מלא מאוד")
    second = await _suggest(client, token, "משהו מוזר")
    doc_one = await _recipe_with(client, token, first["id"])
    doc_two = await _recipe_with(client, token, second["id"])
    staff = await _staff(app, client, db, role=Role.MODERATOR)

    queue = (await client.get("/v1/admin/ingredients", headers=staff)).json()
    similar = queue[0]["similar"]
    assert similar
    assert all("קמח" in s["name"] for s in similar)
    flour = similar[0]

    merged = await client.post(
        f"/v1/admin/ingredients/{first['id']}/reject",
        json={"merge_into_id": flour["id"]},
        headers=staff,
    )
    assert merged.status_code == 200, merged.text
    assert merged.json()["status"] == "rejected"
    dropped = await client.post(
        f"/v1/admin/ingredients/{second['id']}/reject", json={}, headers=staff
    )
    assert dropped.status_code == 200

    rows = {
        r.ingredient_id: r.match_source
        for r in (await db.execute(select(RecipeIngredient))).scalars()
    }
    assert rows.get(first["id"]) is None
    one = (await client.get(f"/v1/recipes/{doc_one['id']}", headers=bearer(token))).json()
    assert lines(one)[0]["ingredient"]["id"] == flour["id"]
    assert lines(one)[0]["match_source"] == "author"
    two = (await client.get(f"/v1/recipes/{doc_two['id']}", headers=bearer(token))).json()
    assert lines(two)[0]["ingredient"] is None

    # A turned-down ingredient no longer shows to its author either.
    mine = (await client.get("/v1/ingredients", params={"q": "מוזר"}, headers=bearer(token))).json()
    assert second["id"] not in {i["id"] for i in mine}
    missing = await client.post(
        "/v1/admin/ingredients/0193f1a2-7b4c-7d8e-9f01-23456789abcd/reject",
        json={},
        headers=staff,
    )
    assert missing.status_code == 404
