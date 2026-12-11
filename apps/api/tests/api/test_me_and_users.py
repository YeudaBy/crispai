import uuid

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.recipes.models import RecipeStatus, Visibility
from app.modules.users.default_avatars import assigned_avatar
from app.modules.users.models import User
from tests.factories import make_recipe
from tests.helpers import bearer, register


async def test_update_profile(client: AsyncClient) -> None:
    session = await register(client)
    headers = bearer(session["access_token"])
    response = await client.patch(
        "/v1/me",
        json={
            "display_name": "  Dana L.  ",
            "bio": "Home cook from Haifa",
            "links": [{"label": "Blog", "url": "https://dana.example.com"}],
            "locale": "en",
            "measurement_system": "imperial",
            "handle": "@DanaCooks",
        },
        headers=headers,
    )
    assert response.status_code == 200, response.text
    me = response.json()
    assert me["display_name"] == "Dana L."
    assert me["handle"] == "danacooks"
    assert me["links"] == [{"label": "Blog", "url": "https://dana.example.com/"}]
    assert me["measurement_system"] == "imperial"
    assert me["sign_in_methods"] == ["password"]

    profile = await client.get("/v1/users/DanaCooks")
    assert profile.status_code == 200
    assert profile.json()["bio"] == "Home cook from Haifa"
    assert "email" not in profile.json()


async def test_patch_is_partial_and_can_clear_bio(client: AsyncClient) -> None:
    headers = bearer((await register(client))["access_token"])
    await client.patch("/v1/me", json={"bio": "hello"}, headers=headers)
    response = await client.patch("/v1/me", json={"bio": ""}, headers=headers)
    assert response.json()["bio"] is None
    assert response.json()["display_name"] == "Dana Levi"


async def test_handle_conflict(client: AsyncClient) -> None:
    await register(client, email="a@example.com", handle="taken")
    headers = bearer((await register(client, email="b@example.com"))["access_token"])
    response = await client.patch("/v1/me", json={"handle": "taken"}, headers=headers)
    assert response.status_code == 409
    assert response.json()["code"] == "handle_taken"


async def test_reserved_handles_cannot_be_taken(client: AsyncClient) -> None:
    body = await register(client)
    response = await client.patch(
        "/v1/me", json={"handle": "@Support"}, headers=bearer(body["access_token"])
    )
    assert response.status_code == 409
    assert response.json()["code"] == "handle_taken"


async def test_handle_format_is_validated(client: AsyncClient) -> None:
    body = await register(client)
    for bad in ("ab", "דנה_כהן", "dana-levi", "x" * 31):
        response = await client.patch(
            "/v1/me", json={"handle": bad}, headers=bearer(body["access_token"])
        )
        assert response.status_code == 422, bad


async def test_profile_links_are_validated(client: AsyncClient) -> None:
    headers = bearer((await register(client))["access_token"])
    bad_scheme = await client.patch(
        "/v1/me", json={"links": [{"label": "x", "url": "javascript:alert(1)"}]}, headers=headers
    )
    assert bad_scheme.status_code == 422
    too_many = await client.patch(
        "/v1/me",
        json={"links": [{"label": str(i), "url": f"https://e{i}.com"} for i in range(6)]},
        headers=headers,
    )
    assert too_many.status_code == 422


async def test_delete_account(client: AsyncClient) -> None:
    session = await register(client)
    headers = bearer(session["access_token"])
    assert (await client.delete("/v1/me", headers=headers)).status_code == 204
    assert (await client.get("/v1/me", headers=headers)).status_code == 401
    assert (await client.get("/v1/users/dana_levi")).status_code == 404
    refresh = await client.post(
        "/v1/auth/refresh", json={"refresh_token": session["refresh_token"]}
    )
    assert refresh.status_code == 401
    login = await client.post(
        "/v1/auth/login",
        json={"email": "dana@example.com", "password": "correct horse battery staple"},
    )
    assert login.status_code == 401


async def test_deleted_account_content_disappears_at_once(
    client: AsyncClient, db: AsyncSession
) -> None:
    session = await register(client)
    author = await db.get(User, uuid.UUID(session["user"]["id"]))
    assert author is not None
    recipe = await make_recipe(
        db, author, status=RecipeStatus.PUBLISHED, visibility=Visibility.PUBLIC
    )
    await db.commit()
    assert (await client.get(f"/v1/recipes/{recipe.id}")).status_code == 200

    headers = bearer(session["access_token"])
    assert (await client.delete("/v1/me", headers=headers)).status_code == 204

    assert (await client.get(f"/v1/recipes/{recipe.id}")).status_code == 404
    listing = await client.get("/v1/recipes", params={"sort": "new"})
    assert str(recipe.id) not in listing.text


async def test_unknown_profile(client: AsyncClient) -> None:
    response = await client.get("/v1/users/nobody_here")
    assert response.status_code == 404


async def test_default_avatar_is_assigned_and_can_be_picked(client: AsyncClient) -> None:
    session = await register(client)
    headers = bearer(session["access_token"])
    me = (await client.get("/v1/me", headers=headers)).json()
    assigned = me["default_avatar"]
    assert assigned == assigned_avatar(uuid.UUID(me["id"])).value
    # The same drawing everywhere the user appears.
    profile = (await client.get(f"/v1/users/{me['handle']}")).json()
    assert profile["default_avatar"] == assigned

    picked = "whisk" if assigned != "whisk" else "egg"
    response = await client.patch("/v1/me", json={"default_avatar": picked}, headers=headers)
    assert response.status_code == 200, response.text
    assert response.json()["default_avatar"] == picked
    profile = (await client.get(f"/v1/users/{me['handle']}")).json()
    assert profile["default_avatar"] == picked

    # Other fields leave the pick alone; null goes back to the assigned drawing.
    response = await client.patch("/v1/me", json={"bio": "Hi"}, headers=headers)
    assert response.json()["default_avatar"] == picked
    response = await client.patch("/v1/me", json={"default_avatar": None}, headers=headers)
    assert response.json()["default_avatar"] == assigned


async def test_default_avatar_must_be_a_known_drawing(client: AsyncClient) -> None:
    session = await register(client)
    response = await client.patch(
        "/v1/me", json={"default_avatar": "toaster"}, headers=bearer(session["access_token"])
    )
    assert response.status_code == 422


async def test_default_avatar_needs_sign_in(client: AsyncClient) -> None:
    response = await client.patch("/v1/me", json={"default_avatar": "egg"})
    assert response.status_code == 401
