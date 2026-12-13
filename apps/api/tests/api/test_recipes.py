from typing import Any

import pytest
from httpx import AsyncClient
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.taxonomy.models import Category
from tests.helpers import bearer, register, verified_session


def full_recipe(**overrides: Any) -> dict[str, Any]:
    body: dict[str, Any] = {
        "title": "Shakshuka",
        "description": "Eggs poached in spiced tomato sauce.",
        "language": "en",
        "servings": {"amount": 4, "unit": "servings"},
        "times": {"prep_minutes": 10, "cook_minutes": 25},
        "difficulty": "easy",
        "tags": ["Eggs", "one pan", "eggs"],
        "dietary_flags": ["vegetarian", "gluten_free"],
        "ingredient_sections": [
            {
                "id": "tmp_main",
                "items": [
                    {"id": "tmp_oil", "quantity": {"min": 2}, "unit_code": "tbsp", "name": "olive oil"},
                    {"id": "tmp_tom", "quantity": {"min": 800}, "unit_code": "g", "name": "tomatoes",
                     "note": "crushed"},
                    {"id": "tmp_eggs", "quantity": {"min": 4, "max": 6}, "name": "eggs"},
                    {"id": "tmp_salt", "name": "salt", "note": "to taste"},
                ],
            }
        ],
        "step_sections": [
            {
                "steps": [
                    {"id": "tmp_s1", "text": "Heat the oil and simmer the tomatoes 10 minutes.",
                     "timers": [{"label": "Simmer", "duration_seconds": 600}],
                     "ingredient_ids": ["tmp_oil", "tmp_tom"]},
                    {"id": "tmp_s2", "text": "Crack in the eggs, cover, cook 6 minutes.",
                     "timers": [{"duration_seconds": 360}], "ingredient_ids": ["tmp_eggs", "tmp_salt"]},
                ]
            }
        ],
        "equipment": [{"name": "Large skillet"}],
        "visibility": "public",
    }  # fmt: skip
    body.update(overrides)
    return body


async def _create(client: AsyncClient, token: str, body: dict[str, Any]) -> dict[str, Any]:
    response = await client.post("/v1/recipes", json=body, headers=bearer(token))
    assert response.status_code == 201, response.text
    result: dict[str, Any] = response.json()
    return result


def _put(client: AsyncClient, token: str, doc: dict[str, Any], body: dict[str, Any]) -> Any:
    headers = {**bearer(token), "If-Match": f'"{doc["version"]}"'}
    return client.put(f"/v1/recipes/{doc['id']}", json=body, headers=headers)


def _items(doc: dict[str, Any]) -> list[dict[str, Any]]:
    return [i for s in doc["ingredient_sections"] for i in s["items"]]


def _steps(doc: dict[str, Any]) -> list[dict[str, Any]]:
    return [st for s in doc["step_sections"] for st in s["steps"]]


# ── Create ─────────────────────────────────────────────────────────────────


async def test_create_minimal_draft(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    response = await client.post("/v1/recipes", json={"title": "My idea"}, headers=bearer(token))
    assert response.status_code == 201
    doc = response.json()
    assert response.headers["location"] == f"/v1/recipes/{doc['id']}"
    assert response.headers["etag"] == '"1"'
    assert (doc["status"], doc["visibility"], doc["version"]) == ("draft", "private", 1)
    assert doc["viewer"]["can_edit"] is True
    assert doc["ingredient_sections"] == []
    assert doc["step_sections"] == []
    assert doc["author"]["handle"] == "dana_levi"


async def test_create_full_document_maps_temporary_ids(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    doc = await _create(client, token, full_recipe())

    assert set(doc["id_map"]) == {
        "tmp_main",
        "tmp_oil",
        "tmp_tom",
        "tmp_eggs",
        "tmp_salt",
        "tmp_s1",
        "tmp_s2",
    }
    items = _items(doc)
    assert [i["display"] for i in items] == [
        "2 tbsp olive oil",
        "800 g tomatoes, crushed",
        "4–6 eggs",
        "salt, to taste",
    ]
    assert items[0]["id"] == doc["id_map"]["tmp_oil"]
    assert items[1]["raw_text"] == "800 g tomatoes, crushed"
    steps = _steps(doc)
    assert steps[0]["ingredient_ids"] == [doc["id_map"]["tmp_oil"], doc["id_map"]["tmp_tom"]]
    assert steps[0]["timers"][0] == {
        "id": steps[0]["timers"][0]["id"],
        "label": "Simmer",
        "duration_seconds": 600,
    }
    assert doc["tags"] == ["Eggs", "one pan"]  # deduplicated, case-insensitive
    assert doc["dietary_flags"] == ["vegetarian", "gluten_free"]
    assert doc["times"]["total_minutes"] == 35
    assert doc["slug"] == "shakshuka"
    assert doc["equipment"] == [{"name": "Large skillet", "equipment_id": None}]


async def test_create_with_categories_and_hebrew_names(
    client: AsyncClient, db: AsyncSession
) -> None:
    token = (await register(client, locale="he"))["access_token"]
    breakfast = await db.scalar(select(Category).where(Category.slug == "breakfast"))
    assert breakfast is not None
    doc = await _create(
        client, token, full_recipe(title="שקשוקה", language="he", category_ids=[str(breakfast.id)])
    )
    assert doc["categories"] == [
        {"id": str(breakfast.id), "slug": "breakfast", "name": "ארוחת בוקר"}
    ]
    assert (
        doc["slug"] == "recipe"
    )  # non-latin titles fall back to a generic slug; the id is canonical
    assert _items(doc)[0]["display"] == "2 כפות olive oil"  # content language: he
    assert _items(doc)[2]["display"] == "4–6 eggs"


@pytest.mark.parametrize(
    ("patch", "loc", "code"),
    [
        ({"category_ids": ["00000000-0000-7000-8000-000000000000"]}, ["body", "category_ids", 0], "unknown_category"),
        ({"dietary_flags": ["carnivore"]}, ["body", "dietary_flags", 0], "unknown_dietary_flag"),
        ({"cover_media_id": "00000000-0000-7000-8000-000000000000"}, ["body", "cover_media_id"], "unknown_media"),
        (
            {"ingredient_sections": [{"items": [{"name": "x", "unit_code": "smidgen"}]}]},
            ["body", "ingredient_sections", 0, "items", 0, "unit_code"],
            "unknown_unit",
        ),
        (
            {"step_sections": [{"steps": [{"text": "Mix", "ingredient_ids": ["tmp_nope"]}]}]},
            ["body", "step_sections", 0, "steps", 0, "ingredient_ids", 0],
            "unknown_ingredient_ref",
        ),
        (
            {"ingredient_sections": [{"items": [{"id": "tmp_a", "name": "a"}, {"id": "tmp_a", "name": "b"}]}]},
            ["body", "ingredient_sections", 0, "items", 1, "id"],
            "duplicate_id",
        ),
        (
            {"ingredient_sections": [{"items": [{"id": "00000000-0000-7000-8000-000000000001", "name": "a"}]}]},
            ["body", "ingredient_sections", 0, "items", 0, "id"],
            "unknown_id",
        ),
    ],
)  # fmt: skip
async def test_create_reference_validation(
    client: AsyncClient, patch: dict[str, Any], loc: list[object], code: str
) -> None:
    token = (await register(client))["access_token"]
    response = await client.post("/v1/recipes", json={"title": "T", **patch}, headers=bearer(token))
    assert response.status_code == 422, response.text
    errors = response.json()["errors"]
    assert {"loc": loc, "code": code} in [{"loc": e["loc"], "code": e["code"]} for e in errors]


@pytest.mark.parametrize(
    "patch",
    [
        {"title": ""},
        {"tags": [f"t{i}" for i in range(11)]},
        {"ingredient_sections": [{"items": [{"name": "x", "quantity": {"min": 3, "max": 2}}]}]},
        {"ingredient_sections": [{"items": [{"name": "x", "quantity": {"min": 0}}]}]},
        {"step_sections": [{"steps": [{"text": "x", "timers": [{"duration_seconds": 0}]}]}]},
        {"step_sections": [{"steps": [{"text": "x", "minutes": 10}]}]},  # minutes without a kind
        {"step_sections": [{"steps": [{"text": "x", "time_kind": "rest"}]}]},  # a kind alone
        {"step_sections": [{"steps": [{"text": "x", "minutes": 0, "time_kind": "prep"}]}]},
        {"step_sections": [{"steps": [{"text": "x", "minutes": 2881, "time_kind": "rest"}]}]},
        {"step_sections": [{"steps": [{"text": "x", "minutes": 5, "time_kind": "chill"}]}]},
        {"servings": {"amount": -1}},
        {"language": "fr"},
        {"source": {"type": "url", "url": "javascript:alert(1)"}},
        {"surprise": True},
    ],
)
async def test_create_schema_validation(client: AsyncClient, patch: dict[str, Any]) -> None:
    token = (await register(client))["access_token"]
    response = await client.post("/v1/recipes", json={"title": "T", **patch}, headers=bearer(token))
    assert response.status_code == 422


async def test_create_requires_auth(client: AsyncClient) -> None:
    assert (await client.post("/v1/recipes", json={"title": "x"})).status_code == 401


# ── Replace (PUT) ──────────────────────────────────────────────────────────


async def test_replace_keeps_ids_moves_items_and_removes_orphans(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    doc = await _create(client, token, full_recipe())
    oil, tomatoes, eggs, salt = (i["id"] for i in _items(doc))
    section_id = doc["ingredient_sections"][0]["id"]
    s1, s2 = (st["id"] for st in _steps(doc))

    body = full_recipe(
        ingredient_sections=[
            {"id": section_id, "title": "Sauce", "items": [
                {"id": tomatoes, "quantity": {"min": 1}, "unit_code": "kg", "name": "tomatoes"},
                {"id": oil, "quantity": {"min": 3}, "unit_code": "tbsp", "name": "olive oil"},
            ]},
            {"id": "tmp_top", "title": "To finish", "items": [
                {"id": eggs, "quantity": {"min": 6}, "name": "eggs"},
                {"id": "tmp_feta", "quantity": {"min": 100}, "unit_code": "g", "name": "feta"},
            ]},
        ],
        step_sections=[{"steps": [
            {"id": s1, "text": "Simmer the sauce.", "ingredient_ids": [oil, tomatoes]},
            {"id": "tmp_s3", "text": "Add eggs and feta.", "ingredient_ids": [eggs, "tmp_feta"]},
        ]}],
    )  # fmt: skip
    response = await _put(client, token, doc, body)
    assert response.status_code == 200, response.text
    new = response.json()
    assert new["version"] == 2
    assert response.headers["etag"] == '"2"'

    sections = new["ingredient_sections"]
    assert sections[0]["id"] == section_id
    assert sections[0]["title"] == "Sauce"
    assert [i["id"] for i in sections[0]["items"]] == [tomatoes, oil]  # reordered, same ids
    assert sections[1]["items"][0]["id"] == eggs  # moved to another section, same id
    feta = new["id_map"]["tmp_feta"]
    assert sections[1]["items"][1]["id"] == feta
    assert salt not in {i["id"] for i in _items(new)}  # removed
    steps = _steps(new)
    assert steps[0]["id"] == s1
    assert steps[0]["timers"] == []
    assert s2 not in {st["id"] for st in steps}
    assert steps[1]["ingredient_ids"] == [eggs, feta]


async def test_replace_requires_and_checks_if_match(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    doc = await _create(client, token, full_recipe())
    url = f"/v1/recipes/{doc['id']}"
    missing = await client.put(url, json=full_recipe(), headers=bearer(token))
    assert missing.status_code == 428

    assert (await _put(client, token, doc, full_recipe(title="First save"))).status_code == 200
    stale = await _put(client, token, doc, full_recipe(title="Second tab"))  # still version 1
    assert stale.status_code == 412
    assert stale.json()["code"] == "version_conflict"
    assert stale.json()["current_version"] == 2


async def test_only_the_author_can_edit(client: AsyncClient) -> None:
    owner = (await register(client, email="a@example.com"))["access_token"]
    other = (await register(client, email="b@example.com"))["access_token"]
    doc = await _create(client, owner, full_recipe())
    assert (await _put(client, other, doc, full_recipe())).status_code == 404
    assert (
        await client.delete(f"/v1/recipes/{doc['id']}", headers=bearer(other))
    ).status_code == 404


async def test_ids_from_another_recipe_are_rejected(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    first = await _create(client, token, full_recipe())
    second = await _create(client, token, full_recipe())
    stolen = _items(first)[0]["id"]
    body = full_recipe(
        ingredient_sections=[{"items": [{"id": stolen, "name": "x"}]}], step_sections=[]
    )
    response = await _put(client, token, second, body)
    assert response.status_code == 422
    assert response.json()["errors"][0]["code"] == "unknown_id"


# ── Visibility & publishing ────────────────────────────────────────────────


async def test_drafts_are_private_until_published(client: AsyncClient, db: AsyncSession) -> None:
    author = await verified_session(client, db)
    token = author["access_token"]
    stranger = (await register(client, email="s@example.com"))["access_token"]
    doc = await _create(client, token, full_recipe())
    url = f"/v1/recipes/{doc['id']}"

    assert (await client.get(url, headers=bearer(token))).status_code == 200
    assert (await client.get(url)).status_code == 404
    assert (await client.get(url, headers=bearer(stranger))).status_code == 404

    published = await client.post(f"{url}/publish", headers=bearer(token))
    assert published.status_code == 200, published.text
    body = published.json()
    assert body["status"] == "published"
    assert body["published_at"] is not None

    public_view = await client.get(url)
    assert public_view.status_code == 200
    assert public_view.json()["viewer"]["can_edit"] is False

    profile = await client.get("/v1/users/dana_levi")
    assert profile.json()["recipe_count"] == 1


@pytest.mark.parametrize(("visibility", "visible", "listed"), [
    ("public", True, True), ("unlisted", True, False), ("private", False, False),
])  # fmt: skip
async def test_visibility_rules(
    client: AsyncClient, db: AsyncSession, visibility: str, visible: bool, listed: bool
) -> None:
    token = (await verified_session(client, db))["access_token"]
    doc = await _create(client, token, full_recipe(visibility=visibility))
    await client.post(f"/v1/recipes/{doc['id']}/publish", headers=bearer(token))
    view = await client.get(f"/v1/recipes/{doc['id']}")
    assert (view.status_code == 200) is visible
    listing = (await client.get("/v1/users/dana_levi/recipes")).json()
    assert (doc["id"] in [r["id"] for r in listing["items"]]) is listed


async def test_publish_requires_verified_email(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    doc = await _create(client, token, full_recipe())
    response = await client.post(f"/v1/recipes/{doc['id']}/publish", headers=bearer(token))
    assert response.status_code == 403
    assert response.json()["code"] == "email_not_verified"


async def test_publish_without_verification_when_allowed(client: AsyncClient, app: Any) -> None:
    app.state.settings = app.state.settings.model_copy(
        update={"publish_requires_verified_email": False}
    )
    token = (await register(client))["access_token"]
    doc = await _create(client, token, full_recipe())
    response = await client.post(f"/v1/recipes/{doc['id']}/publish", headers=bearer(token))
    assert response.status_code == 200, response.text
    assert response.json()["status"] == "published"


async def test_publish_requires_ingredients_and_steps(
    client: AsyncClient, db: AsyncSession
) -> None:
    token = (await verified_session(client, db))["access_token"]
    doc = await _create(client, token, {"title": "Empty"})
    response = await client.post(f"/v1/recipes/{doc['id']}/publish", headers=bearer(token))
    assert response.status_code == 422
    assert {e["code"] for e in response.json()["errors"]} == {
        "missing_ingredients",
        "missing_steps",
    }


async def test_publish_writes_revisions(client: AsyncClient, db: AsyncSession) -> None:
    token = (await verified_session(client, db))["access_token"]
    doc = await _create(client, token, full_recipe())
    url = f"/v1/recipes/{doc['id']}"
    first = (await client.post(f"{url}/publish", headers=bearer(token))).json()
    edited = (await _put(client, token, first, full_recipe(title="Better shakshuka"))).json()
    await client.post(f"{url}/publish", headers=bearer(token))

    revisions = (await client.get(f"{url}/revisions", headers=bearer(token))).json()
    assert [r["revision_number"] for r in revisions] == [2, 1]
    old = (await client.get(f"{url}/revisions/1", headers=bearer(token))).json()
    assert old["snapshot"]["title"] == "Shakshuka"
    assert edited["title"] == "Better shakshuka"
    assert (await client.get(f"{url}/revisions/9", headers=bearer(token))).status_code == 404
    other = (await register(client, email="o@example.com"))["access_token"]
    assert (await client.get(f"{url}/revisions", headers=bearer(other))).status_code == 404


async def test_archive_and_delete(client: AsyncClient, db: AsyncSession) -> None:
    token = (await verified_session(client, db))["access_token"]
    doc = await _create(client, token, full_recipe())
    url = f"/v1/recipes/{doc['id']}"
    await client.post(f"{url}/publish", headers=bearer(token))

    archived = await client.post(f"{url}/archive", headers=bearer(token))
    assert archived.json()["status"] == "archived"
    assert (await client.get(url)).status_code == 404
    assert (await client.get("/v1/users/dana_levi")).json()["recipe_count"] == 0

    assert (await client.delete(url, headers=bearer(token))).status_code == 204
    assert (await client.get(url, headers=bearer(token))).status_code == 404


async def test_set_visibility(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    doc = await _create(client, token, full_recipe())
    response = await client.put(
        f"/v1/recipes/{doc['id']}/visibility",
        json={"visibility": "unlisted"},
        headers={**bearer(token), "If-Match": '"1"'},
    )
    assert response.status_code == 200
    assert (response.json()["visibility"], response.json()["version"]) == ("unlisted", 2)


# ── Scaling ────────────────────────────────────────────────────────────────


async def test_scaled_view(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    body = full_recipe()
    body["step_sections"][0]["steps"][0]["temperature_c"] = 180
    doc = await _create(client, token, body)
    url = f"/v1/recipes/{doc['id']}"

    doubled = (await client.get(url, params={"servings": 8}, headers=bearer(token))).json()
    assert doubled["scaling"] == {
        "servings": "8",
        "factor": "2",
        "system": "metric",
    }  # author setting
    assert doubled["servings"]["amount"] == "8"
    assert [i["display"] for i in _items(doubled)] == [
        "0.25 cup olive oil",  # 4 tbsp is a clean quarter cup
        "1.6 kg tomatoes, crushed",
        "8–12 eggs",
        "salt, to taste",
    ]
    imperial = (await client.get(url, params={"system": "imperial"}, headers=bearer(token))).json()
    assert _items(imperial)[1]["display"] == "1.75 lb tomatoes, crushed"
    assert _steps(imperial)[0]["temperature_f"] == "355"
    bad = await client.get(url, params={"servings": 0}, headers=bearer(token))
    assert bad.status_code == 422


async def test_step_times_are_saved_and_kept_on_edit(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    body = full_recipe()
    first, second = body["step_sections"][0]["steps"]
    first.update(minutes=15, time_kind="prep")
    second.update(minutes=90, time_kind="rest")
    doc = await _create(client, token, body)
    steps = _steps(doc)
    assert [(s["minutes"], s["time_kind"]) for s in steps] == [(15, "prep"), (90, "rest")]

    # Clearing one step's time and changing the other's kind.
    first.update(id=steps[0]["id"], minutes=None, time_kind=None)
    second.update(id=steps[1]["id"], time_kind="cook")
    response = await _put(client, token, doc, body)
    assert response.status_code == 200, response.text
    assert [(s["minutes"], s["time_kind"]) for s in _steps(response.json())] == [
        (None, None),
        (90, "cook"),
    ]


# ── Lists ──────────────────────────────────────────────────────────────────


async def test_my_recipes_with_status_filter_and_pagination(
    client: AsyncClient, db: AsyncSession
) -> None:
    token = (await verified_session(client, db))["access_token"]
    ids = [(await _create(client, token, full_recipe(title=f"R{i}")))["id"] for i in range(5)]
    await client.post(f"/v1/recipes/{ids[0]}/publish", headers=bearer(token))

    page1 = (await client.get("/v1/me/recipes", params={"limit": 2}, headers=bearer(token))).json()
    assert len(page1["items"]) == 2
    assert page1["next_cursor"]
    page2 = (
        await client.get(
            "/v1/me/recipes",
            params={"limit": 2, "cursor": page1["next_cursor"]},
            headers=bearer(token),
        )
    ).json()
    page3 = (
        await client.get(
            "/v1/me/recipes",
            params={"limit": 2, "cursor": page2["next_cursor"]},
            headers=bearer(token),
        )
    ).json()
    seen = [r["id"] for p in (page1, page2, page3) for r in p["items"]]
    assert sorted(seen) == sorted(ids)
    assert page3["next_cursor"] is None

    drafts = (
        await client.get("/v1/me/recipes", params={"status": "draft"}, headers=bearer(token))
    ).json()
    assert len(drafts["items"]) == 4
    bad = await client.get("/v1/me/recipes", params={"cursor": "%%%"}, headers=bearer(token))
    assert bad.status_code == 400


async def test_unknown_user_recipes(client: AsyncClient) -> None:
    assert (await client.get("/v1/users/ghost/recipes")).status_code == 404


async def test_units_follow_the_viewers_settings(client: AsyncClient, db: AsyncSession) -> None:
    author = (await verified_session(client, db, email="a@example.com"))["access_token"]
    doc = await _create(client, author, full_recipe())
    await client.post(f"/v1/recipes/{doc['id']}/publish", headers=bearer(author))
    url = f"/v1/recipes/{doc['id']}"

    reader = (await register(client, email="r@example.com"))["access_token"]
    await client.patch("/v1/me", json={"measurement_system": "imperial"}, headers=bearer(reader))

    as_reader = (await client.get(url, headers=bearer(reader))).json()
    assert _items(as_reader)[1]["display"] == "1.75 lb tomatoes, crushed"
    assert as_reader["scaling"]["system"] == "imperial"

    anonymous = (await client.get(url)).json()
    assert _items(anonymous)[1]["display"] == "800 g tomatoes, crushed"  # as written
    assert anonymous["scaling"] is None

    author_view = (await client.get(url, headers=bearer(author))).json()  # metric default
    assert _items(author_view)[1]["display"] == "800 g tomatoes, crushed"

    explicit = (await client.get(url, params={"system": "metric"}, headers=bearer(reader))).json()
    assert _items(explicit)[1]["display"] == "800 g tomatoes, crushed"


async def test_lines_moved_into_new_sections_survive(client: AsyncClient, db: AsyncSession) -> None:
    """Regression: the web editor keeps line ids but sends id-less sections on every save.

    Saving twice like that used to delete every ingredient line (the dropped section took its
    old lines with it through the delete-orphan cascade).
    """
    session = await register(client)
    token = session["access_token"]
    doc = await _create(client, token, {"title": "Pasta"})

    def body(items: list[dict[str, Any]], steps: list[dict[str, Any]]) -> dict[str, Any]:
        return {
            "title": "Pasta",
            "ingredient_sections": [
                {"title": None, "items": items[:2]},
                {"title": "To serve", "items": items[2:]},
            ],
            "step_sections": [{"title": None, "steps": steps}],
        }

    first = body(
        [{"id": f"tmp_{n}", "name": n} for n in ("pasta", "oil", "basil")],
        [{"text": "Boil 10 minutes"}],
    )
    response = await _put(client, token, doc, first)
    assert response.status_code == 200, response.text
    doc = response.json()
    ids = [i["id"] for s in doc["ingredient_sections"] for i in s["items"]]
    step_ids = [st["id"] for s in doc["step_sections"] for st in s["steps"]]

    second = body(
        [{"id": i, "name": n} for i, n in zip(ids, ("pasta", "oil", "basil"), strict=True)],
        [{"id": step_ids[0], "text": "Boil 10 minutes"}],
    )
    response = await _put(client, token, doc, second)
    assert response.status_code == 200, response.text
    again = (await client.get(f"/v1/recipes/{doc['id']}", headers=bearer(token))).json()
    assert [i["id"] for s in again["ingredient_sections"] for i in s["items"]] == ids
    assert [st["id"] for s in again["step_sections"] for st in s["steps"]] == step_ids
