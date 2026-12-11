"""Small video files for tests, made with ffmpeg (the worker needs it anyway)."""

import subprocess
from pathlib import Path


def mp4_bytes(
    tmp: Path,
    *,
    seconds: float = 2,
    width: int = 640,
    height: int = 360,
    location: str | None = None,
    audio: bool = True,
) -> bytes:
    """An H.264 clip with a test pattern (and a tone), optionally tagged with a GPS location."""
    out = tmp / f"clip-{seconds}-{width}x{height}.mp4"
    args = [
        "ffmpeg",
        "-nostdin",
        "-loglevel",
        "error",
        "-f",
        "lavfi",
        "-i",
        f"testsrc=size={width}x{height}:rate=15:duration={seconds}",
    ]
    if audio:
        args += ["-f", "lavfi", "-i", f"sine=frequency=440:duration={seconds}"]
    args += ["-c:v", "libx264", "-preset", "ultrafast", "-pix_fmt", "yuv420p"]
    if audio:
        args += ["-c:a", "aac", "-shortest"]
    if location:
        args += ["-metadata", f"location={location}", "-metadata", "make=TestCam"]
    subprocess.run([*args, "-y", str(out)], check=True)  # noqa: S603
    return out.read_bytes()


def probe_tags(path: Path) -> str:
    """Everything ffprobe reports about a file's metadata, as one string."""
    return subprocess.run(  # noqa: S603
        [  # noqa: S607 - ffprobe from PATH, as the worker runs it
            "ffprobe",
            "-v",
            "error",
            "-show_entries",
            "format_tags:stream_tags:stream_side_data",
            "-of",
            "json",
            str(path),
        ],
        check=True,
        capture_output=True,
        text=True,
    ).stdout
