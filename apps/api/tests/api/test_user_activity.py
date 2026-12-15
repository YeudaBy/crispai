"""One member's activity on their profile (users_activity) and who may read it."""

from typing import Any

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from tests.api.test_activity import _cook, _three, _visibility
from tests.api.test_social import _published
from tests.helpers import bearer


async def _activity(
    client: AsyncClient, session: dict[str, Any] | None, user_id: str, *, query: str = ""
) -> Any:
    headers = bearer(session["access_token"]) if session else {}
    return await client.get(f"/v1/users/{user_id}/activity{query}", headers=headers)


async def test_followers_only_profile_activity(client: AsyncClient, db: AsyncSession) -> None:
    chef, sarah, stranger = await _three(client, db)
    recipe = await _published(client, chef["access_token"], title="Yeast cake")
    await _cook(client, sarah, recipe["id"])
    sid = sarah["user"]["id"]

    # Followers only by default: strangers and signed-out visitors get a clear "locked" answer.
    for viewer in (stranger, None):
        r = await _activity(client, viewer, sid)
        assert r.status_code == 403, r.text
        assert r.json()["code"] == "activity_followers_only"

    r = await client.post(f"/v1/users/{sid}/follow", headers=bearer(chef["access_token"]))
    assert r.status_code == 200
    r = await _activity(client, chef, sid)
    assert r.status_code == 200, r.text
    items = r.json()["items"]
    assert [i["kind"] for i in items] == ["cooked"]
    assert items[0]["actor"]["display_name"] == "Sarah"
    assert items[0]["recipe"]["title"] == "Yeast cake"
    assert items[0]["text"] == "יצא מעולה"

    # Only Sarah's own activity: the chef's publish is not in it.
    r = await _activity(client, chef, chef["user"]["id"])
    assert [i["kind"] for i in r.json()["items"]] == ["published"]


async def test_public_profile_activity_is_open(client: AsyncClient, db: AsyncSession) -> None:
    chef, sarah, _ = await _three(client, db)
    recipe = await _published(client, chef["access_token"])
    await _visibility(client, sarah, "public")
    await _cook(client, sarah, recipe["id"])
    r = await _activity(client, None, sarah["user"]["id"])
    assert r.status_code == 200, r.text
    assert [i["actor"]["display_name"] for i in r.json()["items"]] == ["Sarah"]
    # The profile says which rule applies, so clients can show the tab or a locked card.
    r = await client.get(f"/v1/users/{sarah['user']['handle']}")
    assert r.json()["activity_visibility"] == "public"


async def test_anonymous_profile_activity_only_for_the_member(
    client: AsyncClient, db: AsyncSession
) -> None:
    chef, sarah, _ = await _three(client, db)
    recipe = await _published(client, chef["access_token"])
    await client.post(
        f"/v1/users/{sarah['user']['id']}/follow", headers=bearer(chef["access_token"])
    )
    await _visibility(client, sarah, "anonymous")
    await _cook(client, sarah, recipe["id"])
    # Listing it under her name would undo the anonymity, even for followers.
    for viewer in (chef, None):
        r = await _activity(client, viewer, sarah["user"]["id"])
        assert r.status_code == 403, r.text
        assert r.json()["code"] == "activity_anonymous"
    r = await _activity(client, sarah, sarah["user"]["id"])
    assert r.status_code == 200
    assert [i["actor"]["display_name"] for i in r.json()["items"]] == ["Sarah"]


async def test_blocked_profile_activity_reads_as_missing(
    client: AsyncClient, db: AsyncSession
) -> None:
    chef, sarah, _ = await _three(client, db)
    await _visibility(client, sarah, "public")
    recipe = await _published(client, chef["access_token"])
    await _cook(client, sarah, recipe["id"])
    r = await client.post(
        f"/v1/users/{sarah['user']['id']}/block", headers=bearer(chef["access_token"])
    )
    assert r.status_code == 200
    r = await _activity(client, chef, sarah["user"]["id"])
    assert r.status_code == 404
    r = await _activity(client, sarah, chef["user"]["id"])
    assert r.status_code == 404
    # Sarah's own cook of the chef's recipe drops out of her own list too, as in the feed.
    r = await _activity(client, sarah, sarah["user"]["id"])
    assert r.json()["items"] == []


async def test_profile_activity_pages_and_validates(client: AsyncClient, db: AsyncSession) -> None:
    chef, sarah, _ = await _three(client, db)
    await _visibility(client, sarah, "public")
    recipe = await _published(client, chef["access_token"])
    for _ in range(3):
        await _cook(client, sarah, recipe["id"])
    sid = sarah["user"]["id"]
    r = await _activity(client, None, sid, query="?limit=2")
    first = r.json()
    assert len(first["items"]) == 2
    assert first["next_cursor"]
    r = await _activity(client, None, sid, query=f"?limit=2&cursor={first['next_cursor']}")
    second = r.json()
    assert len(second["items"]) == 1
    assert second["next_cursor"] is None
    assert not {i["id"] for i in first["items"]} & {i["id"] for i in second["items"]}

    r = await _activity(client, None, sid, query="?cursor=nope")
    assert r.status_code == 400
    r = await _activity(client, None, "00000000-0000-0000-0000-000000000000")
    assert r.status_code == 404
