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
