"""Activity feed and who sees whose activity (feed_activity, me.activity_visibility)."""

from typing import Any

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from tests.api.test_social import _published
from tests.helpers import bearer, verified_session


async def _three(client: AsyncClient, db: AsyncSession) -> tuple[dict[str, Any], ...]:
    chef = await verified_session(client, db, email="chef@example.com", display_name="Chef")
    sarah = await verified_session(client, db, email="sarah@example.com", display_name="Sarah")
    stranger = await verified_session(client, db, email="x@example.com", display_name="Stranger")
    return chef, sarah, stranger


async def _visibility(client: AsyncClient, session: dict[str, Any], value: str) -> None:
    r = await client.patch(
        "/v1/me", json={"activity_visibility": value}, headers=bearer(session["access_token"])
    )
    assert r.status_code == 200, r.text
    assert r.json()["activity_visibility"] == value


async def _feed(
    client: AsyncClient, session: dict[str, Any] | None, scope: str
) -> list[dict[str, Any]]:
    headers = bearer(session["access_token"]) if session else {}
    r = await client.get(f"/v1/feed/activity?scope={scope}", headers=headers)
    assert r.status_code == 200, r.text
    items: list[dict[str, Any]] = r.json()["items"]
    return items


async def _cook(client: AsyncClient, session: dict[str, Any], recipe_id: str) -> dict[str, Any]:
    r = await client.post(
        f"/v1/recipes/{recipe_id}/cooked",
        json={"note": "  יצא   מעולה  "},
        headers=bearer(session["access_token"]),
    )
    assert r.status_code == 201, r.text
    result: dict[str, Any] = r.json()
    return result


async def test_visibility_defaults_to_followers_and_validates(
    client: AsyncClient, db: AsyncSession
) -> None:
    me = await verified_session(client, db)
    r = await client.get("/v1/me", headers=bearer(me["access_token"]))
    assert r.json()["activity_visibility"] == "followers"
    r = await client.patch(
        "/v1/me", json={"activity_visibility": "friends"}, headers=bearer(me["access_token"])
    )
    assert r.status_code == 422


async def test_followers_only_activity_reaches_followers_and_nobody_else(
    client: AsyncClient, db: AsyncSession
) -> None:
    chef, sarah, stranger = await _three(client, db)
    recipe = await _published(client, chef["access_token"], title="Yeast cake")
    r = await client.post(
        f"/v1/users/{sarah['user']['id']}/follow", headers=bearer(chef["access_token"])
    )
    assert r.status_code == 200
    post = await _cook(client, sarah, recipe["id"])

    following = await _feed(client, chef, "following")
    cooked = [i for i in following if i["kind"] == "cooked"]
    assert len(cooked) == 1
    item = cooked[0]
    assert item["id"] == f"cooked:{post['id']}"
    assert item["actor"]["display_name"] == "Sarah"
    assert item["recipe"]["title"] == "Yeast cake"
    assert item["recipe"]["author"]["display_name"] == "Chef"
    assert item["text"] == "יצא מעולה"
    # The chef's own publish shows in their own following feed.
    assert any(i["kind"] == "published" for i in following)

    # Strangers and signed-out visitors see nothing of Sarah's.
    for viewer in (stranger, None):
        assert not [i for i in await _feed(client, viewer, "everyone") if i["kind"] == "cooked"]
    # Sarah sees her own.
    mine = await _feed(client, sarah, "everyone")
    assert [i["actor"]["display_name"] for i in mine if i["kind"] == "cooked"] == ["Sarah"]


async def test_public_and_anonymous_activity(client: AsyncClient, db: AsyncSession) -> None:
    chef, sarah, stranger = await _three(client, db)
    recipe = await _published(client, chef["access_token"])
    await client.post(
        f"/v1/users/{sarah['user']['id']}/follow", headers=bearer(stranger["access_token"])
    )

    await _visibility(client, sarah, "public")
    await _cook(client, sarah, recipe["id"])
    everyone = await _feed(client, None, "everyone")
    assert [i["actor"]["display_name"] for i in everyone if i["kind"] == "cooked"] == ["Sarah"]

    await _visibility(client, sarah, "anonymous")
    # Applies to past activity too: the rule is read when the feed is built.
    everyone = await _feed(client, None, "everyone")
    cooked = [i for i in everyone if i["kind"] == "cooked"]
    assert len(cooked) == 1
    assert cooked[0]["actor"] is None
    # Followers do not get anonymous activity in their following feed, where it would be obvious.
    assert not [i for i in await _feed(client, stranger, "following") if i["kind"] == "cooked"]
    # Sarah still sees her own with her name.
    mine = await _feed(client, sarah, "everyone")
    assert [i["actor"]["display_name"] for i in mine if i["kind"] == "cooked"] == ["Sarah"]


async def test_comments_and_publishes_follow_the_same_rules(
    client: AsyncClient, db: AsyncSession
) -> None:
    chef, sarah, _ = await _three(client, db)
    await _visibility(client, chef, "public")
    await _visibility(client, sarah, "public")
    recipe = await _published(client, chef["access_token"])
    r = await client.post(
        f"/v1/recipes/{recipe['id']}/comments",
        json={"body": "איזה יופי"},
        headers=bearer(sarah["access_token"]),
    )
    assert r.status_code == 201, r.text
    # The author answering on their own recipe is not news.
    r = await client.post(
        f"/v1/recipes/{recipe['id']}/comments",
        json={"body": "תודה!"},
        headers=bearer(chef["access_token"]),
    )
    assert r.status_code == 201, r.text

    items = await _feed(client, None, "everyone")
    assert [(i["kind"], i["actor"]["display_name"]) for i in items] == [
        ("commented", "Sarah"),
        ("published", "Chef"),
    ]
    assert items[0]["text"] == "איזה יופי"


async def test_blocks_hide_activity_both_ways(client: AsyncClient, db: AsyncSession) -> None:
    chef, sarah, _ = await _three(client, db)
    await _visibility(client, sarah, "public")
    recipe = await _published(client, chef["access_token"])
    await _cook(client, sarah, recipe["id"])
    r = await client.post(
        f"/v1/users/{sarah['user']['id']}/block", headers=bearer(chef["access_token"])
    )
    assert r.status_code == 200
    assert not [i for i in await _feed(client, chef, "everyone") if i["kind"] == "cooked"]
    # Sarah no longer sees the chef's recipe either, even her own cook of it.
    assert await _feed(client, sarah, "everyone") == []


async def test_private_recipes_and_deleted_posts_stay_out(
    client: AsyncClient, db: AsyncSession
) -> None:
    chef, sarah, _ = await _three(client, db)
    await _visibility(client, sarah, "public")
    await _visibility(client, chef, "public")
    recipe = await _published(client, chef["access_token"])
    post = await _cook(client, sarah, recipe["id"])
    r = await client.delete(f"/v1/cooked/{post['id']}", headers=bearer(sarah["access_token"]))
    assert r.status_code == 204
    assert [i["kind"] for i in await _feed(client, None, "everyone")] == ["published"]

    r = await client.put(
        f"/v1/recipes/{recipe['id']}/visibility",
        json={"visibility": "private"},
        headers={**bearer(chef["access_token"]), "If-Match": f'"{recipe["version"]}"'},
    )
    assert r.status_code == 200, r.text
    assert await _feed(client, None, "everyone") == []


async def test_following_needs_sign_in_and_pages(client: AsyncClient, db: AsyncSession) -> None:
    r = await client.get("/v1/feed/activity?scope=following")
    assert r.status_code == 401
    r = await client.get("/v1/feed/activity?cursor=nope")
    assert r.status_code == 400

    chef = await verified_session(client, db)
    await _visibility(client, chef, "public")
    for n in range(3):
        await _published(client, chef["access_token"], title=f"Recipe {n}")
    seen: list[str] = []
    cursor = None
    while True:
        url = "/v1/feed/activity?limit=2" + (f"&cursor={cursor}" if cursor else "")
        page = (await client.get(url)).json()
        seen += [i["recipe"]["title"] for i in page["items"]]
        cursor = page["next_cursor"]
        if not cursor:
            break
    assert seen == ["Recipe 2", "Recipe 1", "Recipe 0"]
