from urllib.parse import parse_qs, urlparse

from httpx import ASGITransport, AsyncClient
from pydantic import SecretStr

from app.main import create_app
from tests.conftest import make_settings

OWNER = "0193f1a2-7b4c-7d8e-9f01-23456789abcd"
MEDIA = "0193f1a2-7b4c-7d8e-9f01-23456789abce"


def _client() -> AsyncClient:
    settings = make_settings(
        storage_backend="s3",
        s3_bucket="crispai-media",
        s3_region="auto",
        s3_endpoint_url="https://account.r2.cloudflarestorage.com",
        s3_access_key_id=SecretStr("key-id"),
        s3_secret_access_key=SecretStr("key-secret"),
    )
    app = create_app(settings)
    return AsyncClient(transport=ASGITransport(app=app), base_url="http://testserver")


async def test_variant_redirects_to_a_signed_bucket_link() -> None:
    async with _client() as client:
        response = await client.get(f"/media/u/{OWNER}/{MEDIA}/md.webp")
    assert response.status_code == 302
    assert response.headers["cache-control"] == "public, max-age=86400"
    target = urlparse(response.headers["location"])
    assert target.hostname == "account.r2.cloudflarestorage.com"
    assert target.path == f"/crispai-media/u/{OWNER}/{MEDIA}/md.webp"
    query = parse_qs(target.query)
    assert query["X-Amz-Expires"] == ["604800"]
    assert "X-Amz-Signature" in query


async def test_step_video_redirects_to_a_signed_bucket_link() -> None:
    async with _client() as client:
        response = await client.get(f"/media/u/{OWNER}/{MEDIA}/video.mp4")
    assert response.status_code == 302
    assert urlparse(response.headers["location"]).path.endswith(f"/{MEDIA}/video.mp4")


async def test_original_uploads_and_other_keys_are_not_served() -> None:
    async with _client() as client:
        for key in (
            f"u/{OWNER}/{MEDIA}/original",
            f"u/{OWNER}/{MEDIA}/huge.webp",
            f"u/{OWNER}/{MEDIA}/original.mp4",
            f"u/{OWNER}/{MEDIA}/video.mp4.part",
            f"u/{OWNER}/../{MEDIA}/md.webp",
            "secrets.txt",
        ):
            response = await client.get(f"/media/{key}")
            assert response.status_code == 404, key
