from pathlib import Path

import pytest

from app.modules.media.video import RejectedVideoError, check, probe, process_video
from tests.images import jpeg_bytes
from tests.videos import mp4_bytes, probe_tags


def _write(tmp_path: Path, data: bytes, name: str = "upload") -> Path:
    path = tmp_path / name
    path.write_bytes(data)
    return path


def test_reencodes_strips_metadata_and_makes_a_poster(tmp_path: Path) -> None:
    src = _write(tmp_path, mp4_bytes(tmp_path, seconds=3, location="+31.7767+035.2345/"))
    assert "+31.7767" in probe_tags(src)
    work = tmp_path / "work"
    work.mkdir()

    result = process_video(src, work)

    assert (result.width, result.height) == (640, 360)
    assert 2900 <= result.duration_ms <= 3100
    tags = probe_tags(result.path)
    assert "31.7767" not in tags
    assert "TestCam" not in tags
    assert result.path.read_bytes()[4:8] == b"ftyp"
    # faststart: the index comes before the media data
    head = result.path.read_bytes()[:4096]
    assert b"moov" in head
    assert [v.name for v in result.poster.variants] == ["thumb", "md", "lg"]
    assert result.poster.blurhash


def test_large_clips_are_scaled_to_720p_keeping_their_shape(tmp_path: Path) -> None:
    src = _write(tmp_path, mp4_bytes(tmp_path, seconds=1, width=1080, height=1920, audio=False))
    result = process_video(src, tmp_path)
    assert (result.width, result.height) == (720, 1280)


def test_clips_over_a_minute_are_refused(tmp_path: Path) -> None:
    src = _write(tmp_path, mp4_bytes(tmp_path, seconds=63, width=64, height=64, audio=False))
    with pytest.raises(RejectedVideoError, match="too long"):
        check(probe(src))


@pytest.mark.parametrize(
    "data",
    [
        b"<?php echo 'not a video'; ?>" * 20,
        jpeg_bytes(),
        b"#EXTM3U\n#EXTINF:1,\nfile:///etc/passwd\n",
    ],
    ids=["text", "jpeg", "playlist"],
)
def test_non_videos_are_refused(tmp_path: Path, data: bytes) -> None:
    with pytest.raises(RejectedVideoError):
        process_video(_write(tmp_path, data), tmp_path)


def test_tiny_videos_are_refused(tmp_path: Path) -> None:
    src = _write(tmp_path, mp4_bytes(tmp_path, seconds=1, width=32, height=32, audio=False))
    with pytest.raises(RejectedVideoError, match="too small"):
        process_video(src, tmp_path)
