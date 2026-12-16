"""Social layer, discovery and cooking sessions (PLAN 2.5, 3.x)."""

import uuid
from typing import Any

from httpx import AsyncClient
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.media.models import Media, MediaStatus
from app.modules.social.models import Notification, Report
from tests.api.test_recipes import full_recipe
from tests.helpers import bearer, verified_session


async def _users(client: AsyncClient, db: AsyncSession) -> tuple[dict[str, Any], dict[str, Any]]:
    author = await verified_session(client, db, email="chef@example.com", display_name="Chef")
    reader = await verified_session(client, db, email="reader@example.com", display_name="Reader")
    return author, reader


async def _published(client: AsyncClient, token: str, **overrides: Any) -> dict[str, Any]:
    created = await client.post("/v1/recipes", json=full_recipe(**overrides), headers=bearer(token))
    assert created.status_code == 201, created.text
    doc = created.json()
    published = await client.post(
        f"/v1/recipes/{doc['id']}/publish",
        headers={**bearer(token), "If-Match": f'"{doc["version"]}"'},
    )
    assert published.status_code == 200, published.text
    result: dict[str, Any] = published.json()
    return result


# ── Follows and blocks ─────────────────────────────────────────────────────


async def test_follow_unfollow_updates_counts_and_notifies(
    client: AsyncClient, db: AsyncSession
) -> None:
    author, reader = await _users(client, db)
    aid, token = author["user"]["id"], reader["access_token"]

    r = await client.post(f"/v1/users/{aid}/follow", headers=bearer(token))
    assert r.status_code == 200, r.text
    assert r.json() == {"following": True, "followed_by": False, "blocked": False}
    # Idempotent.
    assert (await client.post(f"/v1/users/{aid}/follow", headers=bearer(token))).status_code == 200

    profile = (await client.get(f"/v1/users/{author['user']['handle']}")).json()
    assert profile["follower_count"] == 1
    followers = (await client.get(f"/v1/users/{aid}/followers")).json()
    assert [u["id"] for u in followers["items"]] == [reader["user"]["id"]]

    notes = (await client.get("/v1/notifications", headers=bearer(author["access_token"]))).json()
    assert [n["type"] for n in notes["items"]] == ["follow"]
    assert notes["items"][0]["actor"]["id"] == reader["user"]["id"]

    r = await client.delete(f"/v1/users/{aid}/follow", headers=bearer(token))
    assert r.json()["following"] is False
    profile = (await client.get(f"/v1/users/{author['user']['handle']}")).json()
    assert profile["follower_count"] == 0


async def test_cannot_follow_self_or_unknown(client: AsyncClient, db: AsyncSession) -> None:
    author, _ = await _users(client, db)
    token = author["access_token"]
    r = await client.post(f"/v1/users/{author['user']['id']}/follow", headers=bearer(token))
    assert r.status_code == 400
    assert r.json()["code"] == "cannot_follow_self"
    r = await client.post(
        "/v1/users/00000000-0000-7000-8000-000000000000/follow", headers=bearer(token)
    )
    assert r.status_code == 404
    r = await client.post(f"/v1/users/{author['user']['id']}/follow")
    assert r.status_code == 401


async def test_block_hides_recipes_and_removes_follows(
    client: AsyncClient, db: AsyncSession
) -> None:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    aid, rtoken = author["user"]["id"], reader["access_token"]
    await client.post(f"/v1/users/{aid}/follow", headers=bearer(rtoken))

    r = await client.post(
        f"/v1/users/{reader['user']['id']}/block", headers=bearer(author["access_token"])
    )
    assert r.json()["blocked"] is True
    rel = (await client.get(f"/v1/users/{aid}/relationship", headers=bearer(rtoken))).json()
    assert rel["following"] is False

    assert (
        await client.get(f"/v1/recipes/{recipe['id']}", headers=bearer(rtoken))
    ).status_code == 404
    found = (await client.get("/v1/recipes", headers=bearer(rtoken))).json()
    assert recipe["id"] not in [i["id"] for i in found["items"]]
    r = await client.post(f"/v1/users/{aid}/follow", headers=bearer(rtoken))
    assert r.status_code == 403

    await client.delete(
        f"/v1/users/{reader['user']['id']}/block", headers=bearer(author["access_token"])
    )
    assert (
        await client.get(f"/v1/recipes/{recipe['id']}", headers=bearer(rtoken))
    ).status_code == 200


# ── Likes, saves, ratings ──────────────────────────────────────────────────


async def test_like_save_and_rate(client: AsyncClient, db: AsyncSession) -> None:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    rid, token = recipe["id"], reader["access_token"]

    assert (await client.post(f"/v1/recipes/{rid}/like", headers=bearer(token))).json() == {
        "liked": True,
        "like_count": 1,
    }
    assert (await client.post(f"/v1/recipes/{rid}/save", headers=bearer(token))).json() == {
        "saved": True,
        "save_count": 1,
    }
    r = await client.put(f"/v1/recipes/{rid}/rating", json={"stars": 4}, headers=bearer(token))
    assert r.json() == {"rating": 4, "rating_avg": "4.00", "rating_count": 1}

    doc = (await client.get(f"/v1/recipes/{rid}", headers=bearer(token))).json()
    assert doc["viewer"] == {
        "can_edit": False,
        "liked": True,
        "saved": True,
        "rating": 4,
        "reactions": {"counts": [], "mine": None},
    }
    assert doc["stats"]["likes"] == 1
    assert doc["stats"]["saves"] == 1

    collections = (
        await client.get(f"/v1/collections?recipe_id={rid}", headers=bearer(token))
    ).json()
    assert len(collections) == 1
    assert collections[0]["is_default"] is True
    assert collections[0]["contains_recipe"] is True
    items = (
        await client.get(f"/v1/collections/{collections[0]['id']}/recipes", headers=bearer(token))
    ).json()
    assert [i["id"] for i in items["items"]] == [rid]

    await client.delete(f"/v1/recipes/{rid}/like", headers=bearer(token))
    await client.delete(f"/v1/recipes/{rid}/save", headers=bearer(token))
    await client.delete(f"/v1/recipes/{rid}/rating", headers=bearer(token))
    doc = (await client.get(f"/v1/recipes/{rid}", headers=bearer(token))).json()
    assert doc["viewer"] == {
        "can_edit": False,
        "liked": False,
        "saved": False,
        "rating": None,
        "reactions": {"counts": [], "mine": None},
    }
    assert doc["stats"]["rating_count"] == 0


async def test_author_cannot_rate_own_recipe(client: AsyncClient, db: AsyncSession) -> None:
    author, _ = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    r = await client.put(
        f"/v1/recipes/{recipe['id']}/rating",
        json={"stars": 5},
        headers=bearer(author["access_token"]),
    )
    assert r.status_code == 403
    r = await client.put(
        f"/v1/recipes/{recipe['id']}/rating",
        json={"stars": 6},
        headers=bearer(author["access_token"]),
    )
    assert r.status_code == 422


async def test_cannot_like_private_recipe(client: AsyncClient, db: AsyncSession) -> None:
    author, reader = await _users(client, db)
    created = await client.post(
        "/v1/recipes",
        json=full_recipe(visibility="private"),
        headers=bearer(author["access_token"]),
    )
    r = await client.post(
        f"/v1/recipes/{created.json()['id']}/like", headers=bearer(reader["access_token"])
    )
    assert r.status_code == 404


# ── Collections ────────────────────────────────────────────────────────────


async def test_collection_crud_and_privacy(client: AsyncClient, db: AsyncSession) -> None:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    token = reader["access_token"]

    r = await client.post("/v1/collections", json={"name": "ערב שישי"}, headers=bearer(token))
    assert r.status_code == 201, r.text
    cid = r.json()["id"]
    r = await client.post(f"/v1/collections/{cid}/items/{recipe['id']}", headers=bearer(token))
    assert r.json()["item_count"] == 1

    # Private: invisible to others.
    assert (await client.get(f"/v1/collections/{cid}")).status_code == 404
    r = await client.patch(
        f"/v1/collections/{cid}", json={"visibility": "public"}, headers=bearer(token)
    )
    assert r.json()["visibility"] == "public"
    assert (await client.get(f"/v1/collections/{cid}")).status_code == 200
    public = (await client.get(f"/v1/users/{reader['user']['id']}/collections")).json()
    assert [c["id"] for c in public] == [cid]

    # Only the owner edits.
    r = await client.patch(
        f"/v1/collections/{cid}", json={"name": "x"}, headers=bearer(author["access_token"])
    )
    assert r.status_code == 404

    assert (await client.delete(f"/v1/collections/{cid}", headers=bearer(token))).status_code == 204
    doc = (await client.get(f"/v1/recipes/{recipe['id']}")).json()
    assert doc["stats"]["saves"] == 0

    mine = (await client.get("/v1/collections", headers=bearer(token))).json()
    default = next(c for c in mine if c["is_default"])
    r = await client.delete(f"/v1/collections/{default['id']}", headers=bearer(token))
    assert r.status_code == 409


# ── Comments ───────────────────────────────────────────────────────────────


async def test_comments_replies_pin_and_delete(client: AsyncClient, db: AsyncSession) -> None:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    rid = recipe["id"]

    r = await client.post(
        f"/v1/recipes/{rid}/comments",
        json={"body": "יצא מעולה!"},
        headers=bearer(reader["access_token"]),
    )
    assert r.status_code == 201, r.text
    top = r.json()
    assert top["can_edit"] is True
    r = await client.post(
        f"/v1/recipes/{rid}/comments",
        json={"body": "תודה!", "parent_id": top["id"]},
        headers=bearer(author["access_token"]),
    )
    reply = r.json()
    assert reply["is_recipe_author"] is True
    # A reply to a reply attaches to the thread.
    r = await client.post(
        f"/v1/recipes/{rid}/comments",
        json={"body": "בכיף", "parent_id": reply["id"]},
        headers=bearer(reader["access_token"]),
    )
    assert r.json()["parent_id"] == top["id"]

    page = (await client.get(f"/v1/recipes/{rid}/comments")).json()
    assert len(page["items"]) == 1
    assert [c["body"] for c in page["items"][0]["replies"]] == ["תודה!", "בכיף"]
    assert (await client.get(f"/v1/recipes/{rid}")).json()["stats"]["comments"] == 3

    # Pinning: author only.
    r = await client.post(
        f"/v1/comments/{top['id']}/pin",
        json={"pinned": True},
        headers=bearer(reader["access_token"]),
    )
    assert r.status_code == 403
    r = await client.post(
        f"/v1/comments/{top['id']}/pin",
        json={"pinned": True},
        headers=bearer(author["access_token"]),
    )
    assert r.json()["is_pinned"] is True

    # Edit: own only.
    r = await client.patch(
        f"/v1/comments/{top['id']}", json={"body": "x"}, headers=bearer(author["access_token"])
    )
    assert r.status_code == 404
    r = await client.patch(
        f"/v1/comments/{top['id']}",
        json={"body": "יצא מושלם!"},
        headers=bearer(reader["access_token"]),
    )
    assert r.json()["edited_at"] is not None

    # The recipe author can delete any comment on their recipe; replies go with it.
    r = await client.delete(f"/v1/comments/{top['id']}", headers=bearer(author["access_token"]))
    assert r.status_code == 204
    assert (await client.get(f"/v1/recipes/{rid}/comments")).json()["items"] == []
    assert (await client.get(f"/v1/recipes/{rid}")).json()["stats"]["comments"] == 0

    notes = (await client.get("/v1/notifications", headers=bearer(author["access_token"]))).json()
    assert "comment" in [n["type"] for n in notes["items"]]


async def test_comment_validation(client: AsyncClient, db: AsyncSession) -> None:
    author, _ = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    r = await client.post(
        f"/v1/recipes/{recipe['id']}/comments",
        json={"body": ""},
        headers=bearer(author["access_token"]),
    )
    assert r.status_code == 422
    r = await client.post(f"/v1/recipes/{recipe['id']}/comments", json={"body": "hi"})
    assert r.status_code == 401


# ── Cooked posts, forks ────────────────────────────────────────────────────


async def test_cooked_posts(client: AsyncClient, db: AsyncSession) -> None:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    r = await client.post(
        f"/v1/recipes/{recipe['id']}/cooked",
        json={"note": "הוספתי חריף"},
        headers=bearer(reader["access_token"]),
    )
    assert r.status_code == 201, r.text
    post = r.json()
    listing = (await client.get(f"/v1/recipes/{recipe['id']}/cooked")).json()
    assert [p["id"] for p in listing["items"]] == [post["id"]]
    assert (await client.get(f"/v1/recipes/{recipe['id']}")).json()["stats"]["cooked"] == 1

    r = await client.delete(f"/v1/cooked/{post['id']}", headers=bearer(author["access_token"]))
    assert r.status_code == 404
    r = await client.delete(f"/v1/cooked/{post['id']}", headers=bearer(reader["access_token"]))
    assert r.status_code == 204
    assert (await client.get(f"/v1/recipes/{recipe['id']}")).json()["stats"]["cooked"] == 0


async def _photos(db: AsyncSession, owner_id: str, n: int) -> list[str]:
    rows = [
        Media(
            owner_id=uuid.UUID(owner_id),
            storage_key=f"media/{owner_id}/{uuid.uuid4()}/original",
            variants={"w640": {"key": f"media/{owner_id}/w640.webp", "w": 640, "h": 480}},
            status=MediaStatus.READY,
        )
        for _ in range(n)
    ]
    db.add_all(rows)
    await db.commit()
    return [str(m.id) for m in rows]


async def test_cooked_post_with_photos_and_stars(client: AsyncClient, db: AsyncSession) -> None:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    url = f"/v1/recipes/{recipe['id']}/cooked"
    photos = await _photos(db, reader["user"]["id"], 5)

    r = await client.post(
        url,
        json={"note": "יצא מעולה", "media_ids": photos[:3], "stars": 4},
        headers=bearer(reader["access_token"]),
    )
    assert r.status_code == 201, r.text
    post = r.json()
    assert [p["media_id"] for p in post["photos"]] == photos[:3]
    assert post["photo"]["media_id"] == photos[0]
    assert post["stars"] == 4
    stats = (await client.get(f"/v1/recipes/{recipe['id']}")).json()["stats"]
    assert (stats["rating_avg"], stats["rating_count"]) == ("4.00", 1)
    listing = (await client.get(url)).json()["items"]
    assert [p["media_id"] for p in listing[0]["photos"]] == photos[:3]

    # Too many photos, a photo twice, someone else's photo, rating your own recipe.
    tok = bearer(reader["access_token"])
    assert (await client.post(url, json={"media_ids": photos}, headers=tok)).status_code == 422
    dup = {"media_ids": [photos[0], photos[0]]}
    assert (await client.post(url, json=dup, headers=tok)).status_code == 422
    theirs = {"media_ids": photos[:1]}
    r = await client.post(url, json=theirs, headers=bearer(author["access_token"]))
    assert r.status_code == 400
    r = await client.post(url, json={"stars": 5}, headers=bearer(author["access_token"]))
    assert r.status_code == 403
    # An older client still sends one photo as media_id.
    r = await client.post(url, json={"media_id": photos[4]}, headers=tok)
    assert r.status_code == 201
    assert [p["media_id"] for p in r.json()["photos"]] == [photos[4]]


async def test_fork_copies_recipe_as_private_draft(client: AsyncClient, db: AsyncSession) -> None:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    r = await client.post(
        f"/v1/recipes/{recipe['id']}/fork", headers=bearer(reader["access_token"])
    )
    assert r.status_code == 201, r.text
    fork = r.json()
    assert fork["forked_from_id"] == recipe["id"]
    assert fork["status"] == "draft"
    assert fork["visibility"] == "private"
    assert fork["author"]["id"] == reader["user"]["id"]
    assert [i["name"] for i in fork["ingredient_sections"][0]["items"]] == [
        i["name"] for i in recipe["ingredient_sections"][0]["items"]
    ]
    # Step → ingredient links point at the copy's own ingredients.
    copy_ids = {i["id"] for i in fork["ingredient_sections"][0]["items"]}
    assert set(fork["step_sections"][0]["steps"][0]["ingredient_ids"]) <= copy_ids
    assert (await client.get(f"/v1/recipes/{recipe['id']}")).json()["stats"]["forks"] == 1

    # Drafts cannot be forked.
    r = await client.post(f"/v1/recipes/{fork['id']}/fork", headers=bearer(author["access_token"]))
    assert r.status_code == 404


async def test_fork_keeps_step_times(client: AsyncClient, db: AsyncSession) -> None:
    author, reader = await _users(client, db)
    steps = [{"text": "Knead.", "minutes": 10, "time_kind": "prep"}]
    recipe = await _published(client, author["access_token"], step_sections=[{"steps": steps}])
    r = await client.post(
        f"/v1/recipes/{recipe['id']}/fork", headers=bearer(reader["access_token"])
    )
    assert r.status_code == 201, r.text
    step = r.json()["step_sections"][0]["steps"][0]
    assert (step["minutes"], step["time_kind"]) == (10, "prep")


# ── Search and feeds ───────────────────────────────────────────────────────


async def test_search_filters_and_feeds(client: AsyncClient, db: AsyncSession) -> None:
    author, reader = await _users(client, db)
    shakshuka = await _published(client, author["access_token"])
    soup = await _published(
        client,
        author["access_token"],
        title="מרק עדשים",
        description="מרק חורפי",
        language="he",
        difficulty="medium",
        dietary_flags=["vegan"],
        times={"prep_minutes": 20, "cook_minutes": 120},
    )

    async def ids(url: str, **kw: Any) -> list[str]:
        r = await client.get(url, **kw)
        assert r.status_code == 200, r.text
        return [i["id"] for i in r.json()["items"]]

    # Both recipes share the ingredient list; titles differ.
    assert set(await ids("/v1/recipes?q=tomatoes")) == {shakshuka["id"], soup["id"]}
    assert await ids("/v1/recipes?q=spiced") == [shakshuka["id"]]
    assert await ids("/v1/recipes?q=עדשים") == [soup["id"]]
    assert await ids("/v1/recipes?q=EGGS%20shakshuka") == [shakshuka["id"]]
    assert await ids("/v1/recipes?diet=vegan") == [soup["id"]]
    assert await ids("/v1/recipes?difficulty=easy") == [shakshuka["id"]]
    # The time filter counts hands-on (prep) time, not the two hours the soup simmers.
    assert set(await ids("/v1/recipes?max_minutes=30")) == {shakshuka["id"], soup["id"]}
    assert await ids("/v1/recipes?max_minutes=15") == [shakshuka["id"]]
    assert set(await ids("/v1/recipes?sort=trending")) == {shakshuka["id"], soup["id"]}
    assert await ids("/v1/feed/discover") == [soup["id"], shakshuka["id"]]
    assert set(await ids("/v1/feed/trending")) == {shakshuka["id"], soup["id"]}

    token = reader["access_token"]
    assert await ids("/v1/feed/following", headers=bearer(token)) == []
    await client.post(f"/v1/users/{author['user']['id']}/follow", headers=bearer(token))
    assert await ids("/v1/feed/following", headers=bearer(token)) == [soup["id"], shakshuka["id"]]
    assert (await client.get("/v1/feed/following")).status_code == 401

    page = (await client.get("/v1/recipes?sort=new&limit=1")).json()
    assert page["next_cursor"]
    nxt = await ids(f"/v1/recipes?sort=new&limit=1&cursor={page['next_cursor']}")
    assert nxt == [shakshuka["id"]]
    assert (await client.get("/v1/recipes?sort=nope")).status_code == 422

    # Quickest first: the soup simmers for two hours.
    assert await ids("/v1/recipes?sort=quick") == [shakshuka["id"], soup["id"]]
    # Best rated first; a recipe nobody rated comes last.
    r = await client.put(
        f"/v1/recipes/{soup['id']}/rating", json={"stars": 5}, headers=bearer(token)
    )
    assert r.status_code in (200, 201), r.text
    assert await ids("/v1/recipes?sort=rating") == [soup["id"], shakshuka["id"]]


# ── Cooking sessions ───────────────────────────────────────────────────────


async def test_cooking_session_roundtrip(client: AsyncClient, db: AsyncSession) -> None:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    rid, token = recipe["id"], reader["access_token"]
    step = recipe["step_sections"][0]["steps"][1]
    timer = step["timers"][0]["id"]

    assert (
        await client.get(f"/v1/cooking-sessions/{rid}", headers=bearer(token))
    ).status_code == 404
    body = {
        "servings": "6",
        "current_step_id": step["id"],
        "checked_ingredient_ids": [recipe["ingredient_sections"][0]["items"][0]["id"]],
        "completed_step_ids": [recipe["step_sections"][0]["steps"][0]["id"]],
        "timers": [{"timer_id": timer, "started_at": "2026-11-30T20:00:00Z"}],
    }
    r = await client.put(f"/v1/cooking-sessions/{rid}", json=body, headers=bearer(token))
    assert r.status_code == 200, r.text
    got = (await client.get(f"/v1/cooking-sessions/{rid}", headers=bearer(token))).json()
    assert got["current_step_id"] == step["id"]
    assert got["servings"] == "6.000"
    assert got["timers"][0]["timer_id"] == timer

    r = await client.delete(f"/v1/cooking-sessions/{rid}", headers=bearer(token))
    assert r.status_code == 204
    assert (
        await client.get(f"/v1/cooking-sessions/{rid}", headers=bearer(token))
    ).status_code == 404
    assert (await client.put(f"/v1/cooking-sessions/{rid}", json=body)).status_code == 401


# ── Notifications and reports ──────────────────────────────────────────────


async def test_notifications_read_and_unread_count(client: AsyncClient, db: AsyncSession) -> None:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    await client.post(f"/v1/recipes/{recipe['id']}/like", headers=bearer(reader["access_token"]))
    await client.post(
        f"/v1/users/{author['user']['id']}/follow", headers=bearer(reader["access_token"])
    )
    atoken = author["access_token"]
    assert (await client.get("/v1/notifications/unread-count", headers=bearer(atoken))).json() == {
        "unread": 2
    }
    notes = (await client.get("/v1/notifications", headers=bearer(atoken))).json()["items"]
    like = next(n for n in notes if n["type"] == "like")
    assert like["data"]["recipe_title"] == recipe["title"]
    r = await client.post(
        "/v1/notifications/read", json={"ids": [like["id"]]}, headers=bearer(atoken)
    )
    assert r.json() == {"unread": 1}
    r = await client.post("/v1/notifications/read", json={}, headers=bearer(atoken))
    assert r.json() == {"unread": 0}

    # Liking your own recipe does not notify you.
    await client.post(f"/v1/recipes/{recipe['id']}/like", headers=bearer(atoken))
    count = len(list((await db.execute(select(Notification))).scalars()))
    assert count == 2


async def test_notification_settings_default_to_everything_on(
    client: AsyncClient, db: AsyncSession
) -> None:
    author, _ = await _users(client, db)
    r = await client.get("/v1/notifications/settings", headers=bearer(author["access_token"]))
    assert r.status_code == 200, r.text
    assert set(r.json()["in_app"].values()) == {True}
    assert (await client.get("/v1/notifications/settings")).status_code == 401


async def test_turning_a_type_off_stops_those_notifications(
    client: AsyncClient, db: AsyncSession
) -> None:
    author, reader = await _users(client, db)
    atoken, rtoken = author["access_token"], reader["access_token"]
    recipe = await _published(client, atoken)

    r = await client.put(
        "/v1/notifications/settings", json={"in_app": {"like": False}}, headers=bearer(atoken)
    )
    assert r.status_code == 200, r.text
    assert r.json()["in_app"]["like"] is False
    assert r.json()["in_app"]["follow"] is True  # omitted types stay on
    stored = (await client.get("/v1/notifications/settings", headers=bearer(atoken))).json()
    assert stored == r.json()

    await client.post(f"/v1/recipes/{recipe['id']}/like", headers=bearer(rtoken))
    await client.post(f"/v1/users/{author['user']['id']}/follow", headers=bearer(rtoken))
    notes = (await client.get("/v1/notifications", headers=bearer(atoken))).json()["items"]
    assert [n["type"] for n in notes] == ["follow"]

    # Turning it back on applies to new likes only. Sending a group replaces that group.
    await client.put("/v1/notifications/settings", json={"in_app": {}}, headers=bearer(atoken))
    await client.delete(f"/v1/recipes/{recipe['id']}/like", headers=bearer(rtoken))
    await client.post(f"/v1/recipes/{recipe['id']}/like", headers=bearer(rtoken))
    notes = (await client.get("/v1/notifications", headers=bearer(atoken))).json()["items"]
    assert sorted(n["type"] for n in notes) == ["follow", "like"]


async def test_notification_settings_are_per_user(client: AsyncClient, db: AsyncSession) -> None:
    author, reader = await _users(client, db)
    await client.put(
        "/v1/notifications/settings",
        json={"in_app": {"follow": False}},
        headers=bearer(author["access_token"]),
    )
    theirs = await client.get("/v1/notifications/settings", headers=bearer(reader["access_token"]))
    assert theirs.json()["in_app"]["follow"] is True


async def test_notification_settings_validation(client: AsyncClient, db: AsyncSession) -> None:
    author, _ = await _users(client, db)
    headers = bearer(author["access_token"])
    bodies: list[dict[str, Any]] = [
        {"in_app": {"likes": False}},  # unknown type
        {"in_app": {"like": "nope"}},
        {"sms": {}},  # no such channel
    ]
    for body in bodies:
        r = await client.put("/v1/notifications/settings", json=body, headers=headers)
        assert r.status_code == 422, body
    assert (await client.put("/v1/notifications/settings", json={})).status_code == 401


async def test_reports_are_deduplicated(client: AsyncClient, db: AsyncSession) -> None:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    body = {"target_type": "recipe", "target_id": recipe["id"], "reason": "spam"}
    first = await client.post("/v1/reports", json=body, headers=bearer(reader["access_token"]))
    assert first.status_code == 201, first.text
    again = await client.post("/v1/reports", json=body, headers=bearer(reader["access_token"]))
    assert again.json()["id"] == first.json()["id"]
    assert len(list((await db.execute(select(Report))).scalars())) == 1

    missing = {**body, "target_id": "00000000-0000-7000-8000-000000000000"}
    r = await client.post("/v1/reports", json=missing, headers=bearer(reader["access_token"]))
    assert r.status_code == 404
    assert (await client.post("/v1/reports", json=body)).status_code == 401
