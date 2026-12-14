"""Emoji reactions on recipes, comments, replies and cooked posts (Dec 14 backlog)."""

from typing import Any

from httpx import AsyncClient
from sqlalchemy import update
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.recipes.models import ModerationState
from app.modules.social.models import Comment
from tests.api.test_social import _published, _users
from tests.helpers import bearer, verified_session


async def _react(
    client: AsyncClient, token: str, kind: str, target_id: str, emoji: str
) -> dict[str, Any]:
    r = await client.put(
        f"/v1/reactions/{kind}/{target_id}", json={"emoji": emoji}, headers=bearer(token)
    )
    assert r.status_code == 200, r.text
    result: dict[str, Any] = r.json()
    return result


async def test_one_reaction_per_person_replaced_and_removed(
    client: AsyncClient, db: AsyncSession
) -> None:
    author, reader = await _users(client, db)
    third = await verified_session(client, db, email="third@example.com", display_name="Third")
    recipe = await _published(client, author["access_token"])
    rid = recipe["id"]

    assert await _react(client, reader["access_token"], "recipe", rid, "heart") == {
        "counts": [{"emoji": "heart", "count": 1}],
        "mine": "heart",
    }
    await _react(client, third["access_token"], "recipe", rid, "yum")
    summary = await _react(client, author["access_token"], "recipe", rid, "yum")
    assert summary["counts"] == [{"emoji": "yum", "count": 2}, {"emoji": "heart", "count": 1}]

    # Choosing another emoji replaces yours.
    summary = await _react(client, reader["access_token"], "recipe", rid, "fire")
    assert summary["mine"] == "fire"
    assert {c["emoji"]: c["count"] for c in summary["counts"]} == {"yum": 2, "fire": 1}

    r = await client.delete(f"/v1/reactions/recipe/{rid}", headers=bearer(reader["access_token"]))
    assert r.status_code == 200
    assert r.json() == {"counts": [{"emoji": "yum", "count": 2}], "mine": None}

    doc = (await client.get(f"/v1/recipes/{rid}", headers=bearer(third["access_token"]))).json()
    assert doc["viewer"]["reactions"] == {"counts": [{"emoji": "yum", "count": 2}], "mine": "yum"}
    anon = (await client.get(f"/v1/recipes/{rid}")).json()
    assert anon["viewer"]["reactions"]["mine"] is None
    assert anon["viewer"]["reactions"]["counts"] == [{"emoji": "yum", "count": 2}]


async def test_reactions_show_on_comments_replies_cooked_posts_and_the_feed(
    client: AsyncClient, db: AsyncSession
) -> None:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    rid, token = recipe["id"], reader["access_token"]
    top = (
        await client.post(
            f"/v1/recipes/{rid}/comments", json={"body": "יצא מעולה"}, headers=bearer(token)
        )
    ).json()
    reply = (
        await client.post(
            f"/v1/recipes/{rid}/comments",
            json={"body": "תודה!", "parent_id": top["id"]},
            headers=bearer(author["access_token"]),
        )
    ).json()
    post = (
        await client.post(
            f"/v1/recipes/{rid}/cooked", json={"note": "הכנתי"}, headers=bearer(token)
        )
    ).json()
    assert post["reactions"] == {"counts": [], "mine": None}

    await _react(client, author["access_token"], "comment", top["id"], "clap")
    await _react(client, token, "comment", reply["id"], "heart")
    await _react(client, author["access_token"], "cooked_post", post["id"], "yum")

    comments = (await client.get(f"/v1/recipes/{rid}/comments", headers=bearer(token))).json()
    first = comments["items"][0]
    assert first["reactions"] == {"counts": [{"emoji": "clap", "count": 1}], "mine": None}
    assert first["replies"][0]["reactions"]["mine"] == "heart"

    cooked = (await client.get(f"/v1/recipes/{rid}/cooked", headers=bearer(token))).json()
    assert cooked["items"][0]["reactions"]["counts"] == [{"emoji": "yum", "count": 1}]

    # The reader's own feed holds their cooked post; the author's holds the publish.
    mine = (await client.get("/v1/feed/activity", headers=bearer(token))).json()
    cooked_item = next(item for item in mine["items"] if item["kind"] == "cooked")
    assert cooked_item["target_id"] == post["id"]
    assert cooked_item["reactions"]["counts"] == [{"emoji": "yum", "count": 1}]
    assert cooked_item["reactions"]["mine"] is None
    theirs = (await client.get("/v1/feed/activity", headers=bearer(author["access_token"]))).json()
    published = next(item for item in theirs["items"] if item["kind"] == "published")
    assert published["target_id"] == rid


async def test_reacting_needs_a_visible_target_and_a_known_emoji(
    client: AsyncClient, db: AsyncSession
) -> None:
    author, reader = await _users(client, db)
    recipe = await _published(client, author["access_token"])
    token = reader["access_token"]
    comment = (
        await client.post(
            f"/v1/recipes/{recipe['id']}/comments", json={"body": "hi"}, headers=bearer(token)
        )
    ).json()

    r = await client.put(f"/v1/reactions/recipe/{recipe['id']}", json={"emoji": "heart"})
    assert r.status_code == 401
    r = await client.put(
        f"/v1/reactions/recipe/{recipe['id']}", json={"emoji": "poop"}, headers=bearer(token)
    )
    assert r.status_code == 422
    r = await client.put(
        f"/v1/reactions/recipe/{comment['id']}", json={"emoji": "heart"}, headers=bearer(token)
    )
    assert r.status_code == 404

    await db.execute(
        update(Comment)
        .where(Comment.id == comment["id"])
        .values(moderation_state=ModerationState.HIDDEN)
    )
    await db.flush()
    r = await client.put(
        f"/v1/reactions/comment/{comment['id']}", json={"emoji": "heart"}, headers=bearer(token)
    )
    assert r.status_code == 404
