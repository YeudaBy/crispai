from collections.abc import AsyncIterator
from pathlib import Path
from urllib.parse import parse_qs, urlparse

import boto3
import pytest

from app.modules.media.storage import LocalStorage, ObjectNotFoundError, S3Storage
from tests.conftest import make_settings


def test_s3_presigned_put_is_scoped_to_key_type_and_size() -> None:
    client = boto3.client(
        "s3",
        region_name="eu-central-1",
        aws_access_key_id="AKIAEXAMPLE",
        aws_secret_access_key="secret",
    )
    storage = S3Storage(make_settings(s3_bucket="crispai-media"), client=client)
    target = storage.upload_target(
        "u/1/2/original", content_type="image/png", size=1234, expires_in=600
    )
    url = urlparse(target.url)
    query = parse_qs(url.query)
    assert target.method == "PUT"
    assert target.headers == {"Content-Type": "image/png"}
    assert "crispai-media" in url.netloc + url.path
    assert url.path.endswith("/u/1/2/original")
    assert query["X-Amz-Expires"] == ["600"]
    assert "content-length" in query["X-Amz-SignedHeaders"][0]
    assert "content-type" in query["X-Amz-SignedHeaders"][0]


def test_s3_client_uses_explicit_keys_and_r2_friendly_checksums() -> None:
    from typing import Any

    from pydantic import SecretStr

    settings = make_settings(
        storage_backend="s3",
        s3_bucket="crispai-media",
        s3_region="auto",
        s3_endpoint_url="https://example.r2.cloudflarestorage.com",
        s3_access_key_id=SecretStr("key-id"),
        s3_secret_access_key=SecretStr("key-secret"),
    )
    # botocore's stubs don't type the signer or these config fields, so read them untyped.
    client: Any = S3Storage(settings)._client
    credentials = client._request_signer._credentials
    assert credentials.access_key == "key-id"
    assert credentials.secret_key == "key-secret"
    assert client.meta.endpoint_url == "https://example.r2.cloudflarestorage.com"
    assert client.meta.config.request_checksum_calculation == "when_required"
    assert client.meta.config.response_checksum_validation == "when_required"
    assert client.meta.config.signature_version == "s3v4"


async def _chunks(*parts: bytes) -> AsyncIterator[bytes]:
    for part in parts:
        yield part


async def test_local_storage_streams_uploads_and_downloads_to_a_file(tmp_path: Path) -> None:
    storage = LocalStorage(make_settings(storage_local_path=tmp_path / "media"))
    assert await storage.write_stream("u/a/b/original", _chunks(b"abc", b"def"), max_bytes=6)
    dest = tmp_path / "copy"
    await storage.download("u/a/b/original", dest)
    assert dest.read_bytes() == b"abcdef"

    assert not await storage.write_stream("u/a/c/original", _chunks(b"abc", b"def"), max_bytes=5)
    assert await storage.size("u/a/c/original") is None
    assert not list((tmp_path / "media" / "u" / "a" / "c").iterdir())
    with pytest.raises(ObjectNotFoundError):
        await storage.download("u/a/c/original", dest)


async def test_s3_stats_count_every_page_of_the_bucket() -> None:
    from botocore.stub import Stubber

    client = boto3.client(
        "s3",
        region_name="auto",
        endpoint_url="https://account.r2.cloudflarestorage.com",
        aws_access_key_id="key-id",
        aws_secret_access_key="key-secret",
    )
    storage = S3Storage(make_settings(s3_bucket="crispi-media"), client=client)
    with Stubber(client) as stub:
        stub.add_response(
            "list_objects_v2",
            {
                "IsTruncated": True,
                "NextContinuationToken": "next",
                "Contents": [{"Key": "u/1/a/md.webp", "Size": 10_000_000_000}],
            },
            {"Bucket": "crispi-media"},
        )
        stub.add_response(
            "list_objects_v2",
            {"IsTruncated": False, "Contents": [{"Key": "u/1/a/sm.webp", "Size": 7}]},
            {"Bucket": "crispi-media", "ContinuationToken": "next"},
        )
        stats = await storage.stats()
        stub.assert_no_pending_responses()
    assert (stats.objects, stats.bytes) == (2, 10_000_000_007)


async def test_local_stats_of_an_empty_store(tmp_path: Path) -> None:
    storage = LocalStorage(make_settings(storage_local_path=tmp_path / "missing"))
    stats = await storage.stats()
    assert (stats.objects, stats.bytes) == (0, 0)
