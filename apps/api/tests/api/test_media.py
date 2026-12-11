from typing import Any

from httpx import AsyncClient

from tests.conftest import RunJobs
from tests.helpers import bearer, register
from tests.images import jpeg_bytes


async def _start(
    client: AsyncClient, token: str, data: bytes, content_type: str = "image/jpeg"
) -> dict[str, Any]:
    response = await client.post(
        "/v1/media/uploads",
        json={"content_type": content_type, "size": len(data), "alt_text": "Shakshuka in a pan"},
        headers=bearer(token),
    )
    assert response.status_code == 201, response.text
    ticket: dict[str, Any] = response.json()
    return ticket


async def _put(client: AsyncClient, ticket: dict[str, Any], data: bytes, **headers: str) -> int:
    upload = ticket["upload"]
    url = upload["url"].removeprefix("http://testserver")
    response = await client.put(url, content=data, headers={**upload["headers"], **headers})
    return response.status_code


async def test_upload_complete_process_and_serve(client: AsyncClient, run_jobs: RunJobs) -> None:
    token = (await register(client))["access_token"]
    data = jpeg_bytes(2000, 1500, with_gps=True)
    ticket = await _start(client, token, data)
    assert ticket["upload"]["method"] == "PUT"
    assert await _put(client, ticket, data) == 204

    media_id = ticket["media_id"]
    completed = await client.post(f"/v1/media/{media_id}/complete", headers=bearer(token))
    assert completed.status_code == 200
    assert completed.json()["status"] == "processing"

    assert await run_jobs() == 2  # the verification email and the image
    media = (await client.get(f"/v1/media/{media_id}", headers=bearer(token))).json()
    assert media["status"] == "ready"
    assert (media["width"], media["height"]) == (2000, 1500)
    assert media["blurhash"]
    assert media["alt_text"] == "Shakshuka in a pan"
    assert set(media["urls"]) == {"thumb", "md", "lg"}

    served = await client.get(media["urls"]["md"].removeprefix("http://testserver"))
    assert served.status_code == 200
    assert served.content[:4] == b"RIFF"  # WebP
    original = await client.get(f"/media/u/{media['id']}/original")
    assert original.status_code == 404  # the original (with GPS data) is deleted


async def test_attach_processed_image_as_recipe_cover(
    client: AsyncClient, run_jobs: RunJobs
) -> None:
    token = (await register(client))["access_token"]
    data = jpeg_bytes()
    ticket = await _start(client, token, data)
    await _put(client, ticket, data)
    await client.post(f"/v1/media/{ticket['media_id']}/complete", headers=bearer(token))
    await run_jobs()
    recipe = await client.post(
        "/v1/recipes",
        json={"title": "With photo", "cover_media_id": ticket["media_id"]},
        headers=bearer(token),
    )
    cover = recipe.json()["cover"]
    assert cover["media_id"] == ticket["media_id"]
    assert cover["url"].endswith("/lg.webp")
    assert cover["width"] == 640
    assert set(cover["urls"]) == {"thumb", "md", "lg"}
    assert cover["urls"]["md"].endswith("/md.webp")
    assert cover["urls"]["lg"] == cover["url"]


async def test_non_images_are_rejected_after_upload(client: AsyncClient, run_jobs: RunJobs) -> None:
    token = (await register(client))["access_token"]
    data = b"<?php echo 'not a picture'; ?>" * 10
    ticket = await _start(client, token, data)
    await _put(client, ticket, data)
    await client.post(f"/v1/media/{ticket['media_id']}/complete", headers=bearer(token))
    await run_jobs()
    media = (await client.get(f"/v1/media/{ticket['media_id']}", headers=bearer(token))).json()
    assert media["status"] == "rejected"
    assert media["urls"] == {}


async def test_complete_requires_an_uploaded_file_and_runs_once(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    data = jpeg_bytes()
    ticket = await _start(client, token, data)
    url = f"/v1/media/{ticket['media_id']}/complete"
    missing = await client.post(url, headers=bearer(token))
    assert missing.status_code == 422
    assert missing.json()["errors"][0]["code"] == "upload_missing"
    await _put(client, ticket, data)
    assert (await client.post(url, headers=bearer(token))).status_code == 200
    again = await client.post(url, headers=bearer(token))
    assert again.status_code == 409


async def test_upload_request_validation(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    too_big = await client.post(
        "/v1/media/uploads",
        json={"content_type": "image/jpeg", "size": 16 * 1024 * 1024},
        headers=bearer(token),
    )
    assert too_big.status_code == 413
    svg = await client.post(
        "/v1/media/uploads",
        json={"content_type": "image/svg+xml", "size": 10},
        headers=bearer(token),
    )
    assert svg.status_code == 422


async def test_local_upload_link_is_tamper_proof(client: AsyncClient) -> None:
    token = (await register(client))["access_token"]
    data = jpeg_bytes()
    ticket = await _start(client, token, data)
    assert await _put(client, ticket, data, **{"Content-Type": "text/html"}) == 403
    tampered = dict(
        ticket, upload=dict(ticket["upload"], url=ticket["upload"]["url"].replace("sig=", "sig=0"))
    )
    assert await _put(client, tampered, data) == 403
    assert await _put(client, ticket, data + b"extra bytes") == 413


async def test_media_is_private_to_its_owner(client: AsyncClient) -> None:
    owner = (await register(client, email="a@example.com"))["access_token"]
    other = (await register(client, email="b@example.com"))["access_token"]
    data = jpeg_bytes()
    ticket = await _start(client, owner, data)
    await _put(client, ticket, data)
    for method, path in (("get", ""), ("post", "/complete")):
        response = await client.request(
            method.upper(), f"/v1/media/{ticket['media_id']}{path}", headers=bearer(other)
        )
        assert response.status_code == 404
    # and someone else's image cannot be attached to your recipe
    recipe = await client.post(
        "/v1/recipes",
        json={"title": "x", "cover_media_id": ticket["media_id"]},
        headers=bearer(other),
    )
    assert recipe.status_code == 422


async def test_set_avatar(client: AsyncClient, run_jobs: RunJobs) -> None:
    token = (await register(client))["access_token"]
    data = jpeg_bytes()
    ticket = await _start(client, token, data)
    early = await client.patch(
        "/v1/me", json={"avatar_media_id": ticket["media_id"]}, headers=bearer(token)
    )
    assert early.status_code == 422  # not processed yet
    await _put(client, ticket, data)
    await client.post(f"/v1/media/{ticket['media_id']}/complete", headers=bearer(token))
    await run_jobs()

    me = await client.patch(
        "/v1/me", json={"avatar_media_id": ticket["media_id"]}, headers=bearer(token)
    )
    assert me.status_code == 200
    assert me.json()["avatar_url"].endswith("/thumb.webp")
    profile = (await client.get("/v1/users/dana_levi")).json()
    assert profile["avatar_url"] == me.json()["avatar_url"]
    recipe = await client.post("/v1/recipes", json={"title": "x"}, headers=bearer(token))
    assert recipe.json()["author"]["avatar_url"] == me.json()["avatar_url"]

    cleared = await client.patch("/v1/me", json={"avatar_media_id": None}, headers=bearer(token))
    assert cleared.json()["avatar_url"] is None


async def test_set_profile_banner(client: AsyncClient, run_jobs: RunJobs) -> None:
    token = (await register(client))["access_token"]
    assert (await client.get("/v1/me", headers=bearer(token))).json()["banner_url"] is None
    data = jpeg_bytes(1800, 600)
    ticket = await _start(client, token, data)
    await _put(client, ticket, data)
    await client.post(f"/v1/media/{ticket['media_id']}/complete", headers=bearer(token))
    await run_jobs()

    me = await client.patch(
        "/v1/me", json={"banner_media_id": ticket["media_id"]}, headers=bearer(token)
    )
    assert me.status_code == 200
    assert me.json()["banner_url"].endswith("/lg.webp")
    assert me.json()["avatar_url"] is None
    profile = (await client.get("/v1/users/dana_levi")).json()
    assert profile["banner_url"] == me.json()["banner_url"]

    other = (await register(client, email="noa@example.com", handle="noa"))["access_token"]
    stolen = await client.patch(
        "/v1/me", json={"banner_media_id": ticket["media_id"]}, headers=bearer(other)
    )
    assert stolen.status_code == 422
    assert stolen.json()["errors"][0]["loc"] == ["body", "banner_media_id"]

    cleared = await client.patch("/v1/me", json={"banner_media_id": None}, headers=bearer(token))
    assert cleared.json()["banner_url"] is None
