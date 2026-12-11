from urllib.parse import parse_qs, urlparse

import boto3

from app.modules.media.storage import S3Storage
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
