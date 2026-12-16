"""Swipe mode ("מה בא לי?"): the deck, saving and skipping, undo."""

from datetime import timedelta
from typing import Any

from httpx import AsyncClient
from sqlalchemy import update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.clock import now
from app.modules.social.models import RecipeSwipe
from tests.api.test_social import _published, _users
from tests.helpers import bearer


def _ids(deck: dict[str, Any]) -> list[str]:
    return [card["recipe"]["id"] for card in deck["items"]]


async def test_deck_shows_cards_with_their_back(client: AsyncClient, db: AsyncSession) -> None:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])

    r = await client.get("/v1/swipe/deck", headers=bearer(reader["access_token"]))
    assert r.status_code == 200, r.text
    [card] = r.json()["items"]
    assert card["recipe"]["id"] == recipe["id"]
    assert card["ingredient_count"] == 4
    assert card["ingredients"][0].startswith("2 tbsp")
    assert card["step_count"] == 2
    assert card["dietary_flags"] == ["vegetarian", "gluten_free"]

    # Your own recipes never show up in your deck.
    own = await client.get("/v1/swipe/deck", headers=bearer(author["access_token"]))
    assert own.json()["items"] == []


async def test_guests_swipe_with_exclude_and_cannot_decide(
    client: AsyncClient, db: AsyncSession
) -> None:
    author, _ = await _users(client, db)
    a = await _published(client, author["access_token"], title="A")
    b = await _published(client, author["access_token"], title="B")

    deck = (await client.get("/v1/swipe/deck")).json()
    assert sorted(_ids(deck)) == sorted([a["id"], b["id"]])
    deck = (await client.get("/v1/swipe/deck", params={"exclude": [a["id"]]})).json()
    assert _ids(deck) == [b["id"]]

    r = await client.put(f"/v1/swipe/decisions/{a['id']}", json={"action": "save"})
    assert r.status_code == 401


async def test_save_adds_to_collection_and_undo_removes_it(
    client: AsyncClient, db: AsyncSession
) -> None:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    token = reader["access_token"]

    r = await client.put(
        f"/v1/swipe/decisions/{recipe['id']}", json={"action": "save"}, headers=bearer(token)
    )
    assert r.status_code == 200, r.text
    assert r.json() == {
        "recipe_id": recipe["id"],
        "action": "save",
        "saved": True,
        "save_count": 1,
    }
    doc = (await client.get(f"/v1/recipes/{recipe['id']}", headers=bearer(token))).json()
    assert doc["viewer"]["saved"] is True
    assert (await client.get("/v1/swipe/deck", headers=bearer(token))).json()["items"] == []

    r = await client.delete(f"/v1/swipe/decisions/{recipe['id']}", headers=bearer(token))
    assert r.status_code == 204
    doc = (await client.get(f"/v1/recipes/{recipe['id']}", headers=bearer(token))).json()
    assert doc["viewer"]["saved"] is False
    assert _ids((await client.get("/v1/swipe/deck", headers=bearer(token))).json()) == [
        recipe["id"]
    ]

    # Nothing left to undo.
    r = await client.delete(f"/v1/swipe/decisions/{recipe['id']}", headers=bearer(token))
    assert r.status_code == 404


async def test_skip_hides_for_thirty_days(client: AsyncClient, db: AsyncSession) -> None:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    token = reader["access_token"]

    r = await client.put(
        f"/v1/swipe/decisions/{recipe['id']}", json={"action": "skip"}, headers=bearer(token)
    )
    assert r.status_code == 200, r.text
    assert r.json()["saved"] is False
    assert (await client.get("/v1/swipe/deck", headers=bearer(token))).json()["items"] == []

    await db.execute(update(RecipeSwipe).values(created_at=now() - timedelta(days=31)))
    await db.commit()
    assert _ids((await client.get("/v1/swipe/deck", headers=bearer(token))).json()) == [
        recipe["id"]
    ]


async def test_deck_filters(client: AsyncClient, db: AsyncSession) -> None:
    author, reader = await _users(client, db)
    quick = await _published(client, author["access_token"], title="Quick")
    await _published(
        client,
        author["access_token"],
        title="Slow",
        times={"prep_minutes": 90},
        difficulty="hard",
        dietary_flags=[],
    )
    token = reader["access_token"]
    for params in ({"max_minutes": 30}, {"difficulty": "easy"}, {"diet": ["vegetarian"]}):
        deck = (await client.get("/v1/swipe/deck", params=params, headers=bearer(token))).json()
        assert _ids(deck) == [quick["id"]], params


async def test_decide_validation_and_missing_recipe(client: AsyncClient, db: AsyncSession) -> None:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    token = reader["access_token"]
    r = await client.put(
        f"/v1/swipe/decisions/{recipe['id']}", json={"action": "love"}, headers=bearer(token)
    )
    assert r.status_code == 422
    r = await client.put(
        "/v1/swipe/decisions/00000000-0000-0000-0000-000000000000",
        json={"action": "skip"},
        headers=bearer(token),
    )
    assert r.status_code == 404
