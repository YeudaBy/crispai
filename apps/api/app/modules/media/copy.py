"""Copy media files from a local directory into the configured object storage.

Used once when moving from the local backend to S3/R2: media URLs are built from storage keys,
so after the copy only MEDIA_PUBLIC_BASE_URL has to change. Safe to run again: files already in
the bucket with the same size are skipped.
"""

import mimetypes
from collections.abc import Iterator
from dataclasses import dataclass
from pathlib import Path

from app.modules.media.storage import Storage

FALLBACK_CONTENT_TYPE = "application/octet-stream"


@dataclass(slots=True)
class CopyResult:
    copied: int = 0
    skipped: int = 0
    bytes_copied: int = 0


def iter_local_files(root: Path) -> Iterator[tuple[str, Path]]:
    """Yield (storage key, path) for every regular file under root, in a stable order."""
    for path in sorted(root.rglob("*")):
        if path.is_file() and not path.is_symlink():
            yield path.relative_to(root).as_posix(), path


def content_type_for(key: str) -> str:
    if key.endswith(".webp"):
        return "image/webp"
    return mimetypes.guess_type(key)[0] or FALLBACK_CONTENT_TYPE


async def copy_local_to_storage(root: Path, storage: Storage, *, dry_run: bool) -> CopyResult:
    result = CopyResult()
    for key, path in iter_local_files(root):
        size = path.stat().st_size
        if await storage.size(key) == size:
            result.skipped += 1
            continue
        if not dry_run:
            await storage.write(key, path.read_bytes(), content_type=content_type_for(key))
        result.copied += 1
        result.bytes_copied += size
    return result
