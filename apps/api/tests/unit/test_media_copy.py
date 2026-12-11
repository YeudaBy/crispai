from pathlib import Path

from typer.testing import CliRunner

from app.cli import cli
from app.modules.media.copy import content_type_for, copy_local_to_storage
from app.modules.media.storage import LocalStorage
from tests.conftest import make_settings


def _source(tmp_path: Path) -> Path:
    root = tmp_path / "old"
    (root / "u/a/b").mkdir(parents=True)
    (root / "u/a/b/lg.webp").write_bytes(b"large")
    (root / "u/a/b/thumb.webp").write_bytes(b"t")
    (root / "u/a/c").mkdir(parents=True)
    (root / "u/a/c/original").write_bytes(b"raw-upload")
    return root


async def test_copies_every_file_under_the_same_key(tmp_path: Path) -> None:
    dest = LocalStorage(make_settings(storage_local_path=tmp_path / "new"))
    result = await copy_local_to_storage(_source(tmp_path), dest, dry_run=False)
    assert (result.copied, result.skipped, result.bytes_copied) == (3, 0, 16)
    assert await dest.read("u/a/b/lg.webp") == b"large"
    assert await dest.read("u/a/c/original") == b"raw-upload"


async def test_second_run_skips_files_already_there(tmp_path: Path) -> None:
    source = _source(tmp_path)
    dest = LocalStorage(make_settings(storage_local_path=tmp_path / "new"))
    await copy_local_to_storage(source, dest, dry_run=False)
    (source / "u/a/b/lg.webp").write_bytes(b"larger now")
    result = await copy_local_to_storage(source, dest, dry_run=False)
    assert (result.copied, result.skipped) == (1, 2)
    assert await dest.read("u/a/b/lg.webp") == b"larger now"


async def test_dry_run_writes_nothing(tmp_path: Path) -> None:
    dest = LocalStorage(make_settings(storage_local_path=tmp_path / "new"))
    result = await copy_local_to_storage(_source(tmp_path), dest, dry_run=True)
    assert result.copied == 3
    assert not (tmp_path / "new").exists()


def test_content_types() -> None:
    assert content_type_for("u/a/b/md.webp") == "image/webp"
    assert content_type_for("u/a/b/original") == "application/octet-stream"


def test_cli_refuses_without_the_s3_backend(tmp_path: Path) -> None:
    result = CliRunner().invoke(cli, ["media-copy-to-storage", "--from", str(tmp_path)])
    assert result.exit_code == 1
    assert "STORAGE_BACKEND=s3" in result.output
