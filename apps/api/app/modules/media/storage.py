"""Object storage behind one interface. Clients upload directly to the returned URL; bytes
never pass through the API in deployed environments (local dev uses a signed API route)."""

import asyncio
import hashlib
import hmac
import shutil
import time
from collections.abc import AsyncIterator
from dataclasses import dataclass, field
from pathlib import Path
from typing import TYPE_CHECKING, Protocol

from pydantic import SecretStr

from app.core.config import Settings

if TYPE_CHECKING:
    from mypy_boto3_s3 import S3Client


@dataclass(frozen=True, slots=True)
class UploadTarget:
    method: str
    url: str
    headers: dict[str, str] = field(default_factory=dict)


class ObjectNotFoundError(Exception):
    pass


@dataclass(frozen=True, slots=True)
class StorageStats:
    """What a full listing of the store found: how many objects, and their total size."""

    objects: int
    bytes: int


class Storage(Protocol):
    def upload_target(
        self, key: str, *, content_type: str, size: int, expires_in: int
    ) -> UploadTarget: ...
    async def read(self, key: str) -> bytes: ...
    async def download(self, key: str, dest: Path) -> None:
        """Copy one object into a local file without holding it in memory (large videos)."""
        ...

    async def write(self, key: str, data: bytes, *, content_type: str) -> None: ...
    async def size(self, key: str) -> int | None: ...
    async def delete(self, key: str) -> None: ...
    async def stats(self) -> StorageStats:
        """Count every object and add up their sizes (for monitoring; lists the whole store)."""
        ...


# ── Local filesystem (development, tests) ──────────────────────────────────


def sign_local_upload(secret: str, key: str, expires: int, content_type: str, size: int) -> str:
    message = f"{key}\n{expires}\n{content_type}\n{size}".encode()
    return hmac.new(secret.encode(), message, hashlib.sha256).hexdigest()


class LocalStorage:
    def __init__(self, settings: Settings) -> None:
        self.root = settings.storage_local_path.resolve()
        self._secret = settings.storage_local_signing_key.get_secret_value()
        self._api_base = settings.api_base_url.rstrip("/")

    def _path(self, key: str) -> Path:
        path = (self.root / key).resolve()
        if not path.is_relative_to(self.root):
            raise ValueError("invalid storage key")
        return path

    def verify_upload(self, key: str, expires: int, content_type: str, size: int, sig: str) -> bool:
        expected = sign_local_upload(self._secret, key, expires, content_type, size)
        return expires >= int(time.time()) and hmac.compare_digest(expected, sig)

    def upload_target(
        self, key: str, *, content_type: str, size: int, expires_in: int
    ) -> UploadTarget:
        expires = int(time.time()) + expires_in
        sig = sign_local_upload(self._secret, key, expires, content_type, size)
        return UploadTarget(
            method="PUT",
            url=f"{self._api_base}/v1/media/local-upload/{key}?expires={expires}&size={size}&sig={sig}",
            headers={"Content-Type": content_type},
        )

    async def read(self, key: str) -> bytes:
        path = self._path(key)
        if not path.exists():
            raise ObjectNotFoundError(key)
        return await asyncio.to_thread(path.read_bytes)

    async def download(self, key: str, dest: Path) -> None:
        path = self._path(key)
        if not path.exists():
            raise ObjectNotFoundError(key)
        await asyncio.to_thread(shutil.copyfile, path, dest)

    async def write(self, key: str, data: bytes, *, content_type: str) -> None:
        path = self._path(key)

        def _write() -> None:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(data)

        await asyncio.to_thread(_write)

    async def write_stream(self, key: str, chunks: AsyncIterator[bytes], *, max_bytes: int) -> bool:
        """Write an upload to disk as it arrives. False (and nothing kept) when it is too big."""
        path = self._path(key)
        path.parent.mkdir(parents=True, exist_ok=True)
        partial = path.with_name(path.name + ".part")
        written = 0
        try:
            with partial.open("wb") as out:
                async for chunk in chunks:
                    written += len(chunk)
                    if written > max_bytes:
                        return False
                    await asyncio.to_thread(out.write, chunk)
            partial.replace(path)
            return True
        finally:
            partial.unlink(missing_ok=True)

    async def size(self, key: str) -> int | None:
        path = self._path(key)
        return path.stat().st_size if path.exists() else None

    async def delete(self, key: str) -> None:
        self._path(key).unlink(missing_ok=True)

    async def stats(self) -> StorageStats:
        def _walk() -> StorageStats:
            objects = total = 0
            if self.root.exists():
                for path in self.root.rglob("*"):
                    # Uploads still arriving are not objects yet.
                    if path.is_file() and not path.name.endswith(".part"):
                        objects += 1
                        total += path.stat().st_size
            return StorageStats(objects=objects, bytes=total)

        return await asyncio.to_thread(_walk)


# ── S3 / R2 ────────────────────────────────────────────────────────────────


def _secret(value: SecretStr | None) -> str | None:
    return (value.get_secret_value() or None) if value else None


def _s3_client(settings: Settings) -> "S3Client":
    import boto3
    from botocore.config import Config

    # R2 speaks SigV4 only and rejects the CRC checksums newer botocore adds to every request,
    # so checksums are sent only where the operation requires them. Both are harmless on S3.
    config = Config(
        signature_version="s3v4",
        request_checksum_calculation="when_required",
        response_checksum_validation="when_required",
    )
    return boto3.client(
        "s3",
        region_name=settings.s3_region or None,
        endpoint_url=settings.s3_endpoint_url or None,
        aws_access_key_id=_secret(settings.s3_access_key_id),
        aws_secret_access_key=_secret(settings.s3_secret_access_key),
        config=config,
    )


class S3Storage:
    def __init__(self, settings: Settings, client: "S3Client | None" = None) -> None:
        if not settings.s3_bucket:
            raise RuntimeError("S3_BUCKET is required for the s3 storage backend")
        self.bucket = settings.s3_bucket
        self._client: S3Client = client or _s3_client(settings)

    def upload_target(
        self, key: str, *, content_type: str, size: int, expires_in: int
    ) -> UploadTarget:
        url = self._client.generate_presigned_url(
            "put_object",
            Params={
                "Bucket": self.bucket,
                "Key": key,
                "ContentType": content_type,
                "ContentLength": size,
            },
            ExpiresIn=expires_in,
        )
        return UploadTarget(method="PUT", url=url, headers={"Content-Type": content_type})

    def download_url(self, key: str, *, expires_in: int) -> str:
        """A time-limited link to read one object from the private bucket."""
        return self._client.generate_presigned_url(
            "get_object", Params={"Bucket": self.bucket, "Key": key}, ExpiresIn=expires_in
        )

    async def read(self, key: str) -> bytes:
        def _read() -> bytes:
            try:
                return self._client.get_object(Bucket=self.bucket, Key=key)["Body"].read()
            except self._client.exceptions.NoSuchKey as exc:
                raise ObjectNotFoundError(key) from exc

        return await asyncio.to_thread(_read)

    async def download(self, key: str, dest: Path) -> None:
        from botocore.exceptions import ClientError

        def _download() -> None:
            try:
                self._client.download_file(self.bucket, key, str(dest))
            except ClientError as exc:
                if exc.response.get("Error", {}).get("Code") in {"404", "NoSuchKey"}:
                    raise ObjectNotFoundError(key) from exc
                raise

        await asyncio.to_thread(_download)

    async def write(self, key: str, data: bytes, *, content_type: str) -> None:
        await asyncio.to_thread(
            self._client.put_object,
            Bucket=self.bucket,
            Key=key,
            Body=data,
            ContentType=content_type,
            CacheControl="public, max-age=31536000, immutable",
        )

    async def size(self, key: str) -> int | None:
        def _head() -> int | None:
            try:
                return int(self._client.head_object(Bucket=self.bucket, Key=key)["ContentLength"])
            except self._client.exceptions.ClientError:
                return None

        return await asyncio.to_thread(_head)

    async def delete(self, key: str) -> None:
        await asyncio.to_thread(self._client.delete_object, Bucket=self.bucket, Key=key)

    async def stats(self) -> StorageStats:
        # One ListObjectsV2 call (an R2 "Class A" operation) per 1,000 objects.
        def _list() -> StorageStats:
            objects = total = 0
            for page in self._client.get_paginator("list_objects_v2").paginate(Bucket=self.bucket):
                for item in page.get("Contents", []):
                    objects += 1
                    total += int(item.get("Size", 0))
            return StorageStats(objects=objects, bytes=total)

        return await asyncio.to_thread(_list)


def build_storage(settings: Settings) -> Storage:
    if settings.storage_backend == "s3":
        return S3Storage(settings)
    return LocalStorage(settings)
