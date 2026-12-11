"""Off-server copies of CrispAI backups in an S3-compatible bucket (Cloudflare R2).

Runs inside the crispai-api image, which already ships boto3, so the host needs nothing new:

    python offsite.py upload  <file> <prefix>      e.g. upload /backups/db-...dump.gpg db
    python offsite.py list    [prefix]             newest last, one "key<TAB>size" per line
    python offsite.py fetch   <key|latest:prefix>  <dest-dir>
    python offsite.py prune   [--dry-run]

Settings come from the environment (infra/backup/.env.backup on the server):
BACKUP_S3_BUCKET, BACKUP_S3_ENDPOINT_URL, BACKUP_S3_ACCESS_KEY_ID, BACKUP_S3_SECRET_ACCESS_KEY,
BACKUP_S3_REGION (default "auto"), and the retention counts below.

Keys look like ``db/2026/12/crispai-db-20261211T020000Z.dump.gpg``: the timestamp in the name,
not the object's upload time, decides what a backup is, so a re-upload never shifts retention.
"""

from __future__ import annotations

import os
import re
import sys
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta
from pathlib import Path
from typing import Any

STAMP = re.compile(r"(\d{8}T\d{6}Z)")


@dataclass(frozen=True)
class Policy:
    """How many backups to keep. Everything else is deleted by ``prune``."""

    daily_days: int = 14  # keep every backup from the last N days
    weekly: int = 8  # then the newest backup of each of the last N ISO weeks
    monthly: int = 12  # then the newest backup of each of the last N months
    media: int = 4  # media archives: the newest N, whatever their age

    @classmethod
    def from_env(cls) -> Policy:
        def num(name: str, default: int) -> int:
            return int(os.environ.get(name) or default)

        return cls(
            daily_days=num("BACKUP_KEEP_DAILY_DAYS", cls.daily_days),
            weekly=num("BACKUP_KEEP_WEEKLY", cls.weekly),
            monthly=num("BACKUP_KEEP_MONTHLY", cls.monthly),
            media=num("BACKUP_KEEP_MEDIA", cls.media),
        )


def stamp_of(key: str) -> datetime | None:
    match = STAMP.search(key.rsplit("/", 1)[-1])
    if not match:
        return None
    return datetime.strptime(match.group(1), "%Y%m%dT%H%M%SZ").replace(tzinfo=UTC)


def to_delete(keys: list[str], now: datetime, policy: Policy) -> list[str]:
    """Keys that fall outside the retention policy. Keys without a timestamp are never touched."""
    dated = sorted(((stamp, key) for key in keys if (stamp := stamp_of(key))), reverse=True)
    db = [(s, k) for s, k in dated if k.startswith("db/")]
    media = [(s, k) for s, k in dated if k.startswith("media/")]

    keep: set[str] = set()
    cutoff = now - timedelta(days=policy.daily_days)
    keep.update(k for s, k in db if s >= cutoff)
    # Newest first, so the first key seen for a week or month is the one kept.
    weeks: dict[tuple[int, int], str] = {}
    months: dict[tuple[int, int], str] = {}
    for stamp, key in db:
        iso = stamp.isocalendar()
        weeks.setdefault((iso.year, iso.week), key)
        months.setdefault((stamp.year, stamp.month), key)
    keep.update(list(weeks.values())[: policy.weekly])
    keep.update(list(months.values())[: policy.monthly])
    # Never delete the newest database backup, whatever the policy says.
    if db:
        keep.add(db[0][1])
    keep.update(k for _, k in media[: max(policy.media, 1)])

    return sorted(k for _, k in db + media if k not in keep)


# ── Bucket access ──────────────────────────────────────────────────────────


def _client() -> Any:
    import boto3
    from botocore.config import Config

    # Same settings as the app's R2 client: SigV4, checksums only where an operation needs them.
    config = Config(
        signature_version="s3v4",
        request_checksum_calculation="when_required",
        response_checksum_validation="when_required",
    )
    return boto3.client(
        "s3",
        region_name=os.environ.get("BACKUP_S3_REGION") or "auto",
        endpoint_url=os.environ["BACKUP_S3_ENDPOINT_URL"],
        aws_access_key_id=os.environ["BACKUP_S3_ACCESS_KEY_ID"],
        aws_secret_access_key=os.environ["BACKUP_S3_SECRET_ACCESS_KEY"],
        config=config,
    )


def _bucket() -> str:
    return os.environ["BACKUP_S3_BUCKET"]


def _list(client: Any, prefix: str) -> list[tuple[str, int]]:
    out: list[tuple[str, int]] = []
    for page in client.get_paginator("list_objects_v2").paginate(Bucket=_bucket(), Prefix=prefix):
        out.extend((obj["Key"], obj["Size"]) for obj in page.get("Contents", []))
    return sorted(out, key=lambda item: (stamp_of(item[0]) or datetime.min.replace(tzinfo=UTC)))


def upload(path: str, prefix: str) -> None:
    file = Path(path)
    stamp = stamp_of(file.name)
    if stamp is None:
        sys.exit(f"{file.name}: no UTC timestamp in the name")
    key = f"{prefix.strip('/')}/{stamp:%Y/%m}/{file.name}"
    client = _client()
    client.upload_file(str(file), _bucket(), key)
    size = client.head_object(Bucket=_bucket(), Key=key)["ContentLength"]
    if size != file.stat().st_size:
        sys.exit(f"{key}: uploaded {size} bytes, expected {file.stat().st_size}")
    print(key)


def list_keys(prefix: str) -> None:
    for key, size in _list(_client(), prefix):
        print(f"{key}\t{size}")


def fetch(spec: str, dest: str) -> None:
    client = _client()
    if spec.startswith("latest:"):
        found = _list(client, spec.removeprefix("latest:"))
        if not found:
            sys.exit(f"no backups under {spec.removeprefix('latest:')!r}")
        key = found[-1][0]
    else:
        key = spec
    target = Path(dest) / key.rsplit("/", 1)[-1]
    client.download_file(_bucket(), key, str(target))
    print(target)


def prune(dry_run: bool) -> None:
    client = _client()
    keys = [key for key, _ in _list(client, "db/") + _list(client, "media/")]
    doomed = to_delete(keys, datetime.now(UTC), Policy.from_env())
    for key in doomed:
        print(f"{'would delete' if dry_run else 'deleting'} {key}")
        if not dry_run:
            client.delete_object(Bucket=_bucket(), Key=key)
    print(f"kept {len(keys) - len(doomed)} of {len(keys)}")


def main(argv: list[str]) -> None:
    match argv:
        case ["upload", path, prefix]:
            upload(path, prefix)
        case ["list"]:
            list_keys("")
        case ["list", prefix]:
            list_keys(prefix)
        case ["fetch", spec, dest]:
            fetch(spec, dest)
        case ["prune"]:
            prune(dry_run=False)
        case ["prune", "--dry-run"]:
            prune(dry_run=True)
        case _:
            sys.exit(__doc__)


if __name__ == "__main__":
    main(sys.argv[1:])
