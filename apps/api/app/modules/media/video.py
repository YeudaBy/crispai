"""Short video processing for recipe steps (runs in the worker, never in a request).

Security: the upload is untrusted input to ffmpeg, so it is probed first and only accepted when
the container is MP4/MOV or WebM/Matroska with a real video stream. ffmpeg runs with file access
only (no network protocols), a time limit, and a re-encode of every frame, which drops the
original's metadata (GPS location, device, dates) and anything appended to the file. The clip
that is kept is a fresh H.264/AAC MP4 at most 720p, with the index at the front so it starts
playing before it has fully downloaded. A frame from early in the clip becomes its poster, and
goes through the same image pipeline as photos.
"""

import json
import subprocess
from dataclasses import dataclass
from pathlib import Path
from typing import Any

from app.modules.media.processing import ProcessedImage, RejectedImageError, process_image

MAX_SECONDS = 60
# A small allowance for containers that report a few frames over the limit.
DURATION_SLACK_SECONDS = 1.0
MAX_SIDE = 1280  # the long side of the kept clip (720p for 16:9)
MAX_SOURCE_PIXELS = 4096 * 4096
MIN_SIDE = 64
MAX_FPS = 30
# Containers ffprobe may report. Anything else (image sequences, playlists, raw streams) is refused.
ALLOWED_CONTAINERS = {"mov", "mp4", "m4a", "3gp", "3g2", "mj2", "matroska", "webm"}
PROBE_TIMEOUT = 30
ENCODE_TIMEOUT = 300
# Only local files: an upload must never make ffmpeg open a URL or another file it names.
SAFE_INPUT = ["-protocol_whitelist", "file", "-f"]


class RejectedVideoError(Exception):
    """The file is not an acceptable video. Not retried."""


@dataclass(frozen=True, slots=True)
class ProcessedVideo:
    path: Path
    width: int
    height: int
    duration_ms: int
    poster: ProcessedImage


def _run(args: list[str], timeout: int) -> subprocess.CompletedProcess[bytes]:
    try:
        return subprocess.run(  # noqa: S603 - fixed argument list, no shell
            args, capture_output=True, timeout=timeout, check=False, stdin=subprocess.DEVNULL
        )
    except subprocess.TimeoutExpired as exc:
        raise RejectedVideoError(f"{args[0]} timed out") from exc


def probe(path: Path) -> dict[str, Any]:
    result = _run(
        [
            "ffprobe",
            "-v",
            "error",
            "-protocol_whitelist",
            "file",
            "-print_format",
            "json",
            "-show_format",
            "-show_streams",
            str(path),
        ],
        PROBE_TIMEOUT,
    )
    if result.returncode != 0:
        raise RejectedVideoError("not a readable video")
    try:
        data: dict[str, Any] = json.loads(result.stdout)
    except ValueError as exc:
        raise RejectedVideoError("not a readable video") from exc
    return data


def _video_stream(info: dict[str, Any]) -> dict[str, Any]:
    for stream in info.get("streams", []):
        disposition = stream.get("disposition") or {}
        if stream.get("codec_type") == "video" and not disposition.get("attached_pic"):
            return dict(stream)
    raise RejectedVideoError("no video stream")


def _duration(info: dict[str, Any], stream: dict[str, Any]) -> float:
    for value in (info.get("format", {}).get("duration"), stream.get("duration")):
        try:
            seconds = float(str(value))
        except ValueError:
            continue
        if seconds > 0:
            return seconds
    raise RejectedVideoError("unknown duration")


def _container(info: dict[str, Any]) -> str:
    names = set(str(info.get("format", {}).get("format_name", "")).split(","))
    if not names & ALLOWED_CONTAINERS:
        raise RejectedVideoError("unsupported container")
    # ffmpeg's demuxer for the whole family; passed explicitly so it cannot be swapped.
    return "mov" if names & {"mov", "mp4", "m4a", "3gp", "3g2", "mj2"} else "matroska"


def check(info: dict[str, Any]) -> tuple[str, float]:
    """The demuxer to use and the clip's length, or RejectedVideoError."""
    demuxer = _container(info)
    stream = _video_stream(info)
    width, height = int(stream.get("width") or 0), int(stream.get("height") or 0)
    if min(width, height) < MIN_SIDE:
        raise RejectedVideoError("video is too small")
    if width * height > MAX_SOURCE_PIXELS:
        raise RejectedVideoError("video is too large")
    seconds = _duration(info, stream)
    if seconds > MAX_SECONDS + DURATION_SLACK_SECONDS:
        raise RejectedVideoError("video is too long")
    return demuxer, seconds


def transcode(src: Path, dest: Path, demuxer: str) -> None:
    scale = (
        f"scale=w='min({MAX_SIDE},iw)':h='min({MAX_SIDE},ih)'"
        ":force_original_aspect_ratio=decrease:force_divisible_by=2"
    )
    result = _run(
        [
            "ffmpeg",
            "-nostdin",
            "-hide_banner",
            "-loglevel",
            "error",
            *SAFE_INPUT,
            demuxer,
            "-i",
            str(src),
            "-map",
            "0:v:0",
            "-map",
            "0:a:0?",
            "-t",
            str(MAX_SECONDS),
            "-vf",
            scale,
            "-fpsmax",
            str(MAX_FPS),
            "-c:v",
            "libx264",
            "-preset",
            "veryfast",
            "-crf",
            "26",
            "-profile:v",
            "main",
            "-pix_fmt",
            "yuv420p",
            "-threads",
            "2",
            "-c:a",
            "aac",
            "-b:a",
            "96k",
            "-ac",
            "2",
            "-map_metadata",
            "-1",
            "-map_metadata:s",
            "-1",
            "-map_chapters",
            "-1",
            "-movflags",
            "+faststart",
            "-f",
            "mp4",
            "-y",
            str(dest),
        ],
        ENCODE_TIMEOUT,
    )
    if result.returncode != 0 or not dest.exists():
        raise RejectedVideoError("could not re-encode the video")


def poster_frame(clip: Path, seconds: float) -> bytes:
    at = min(1.0, seconds / 3)
    result = _run(
        [
            "ffmpeg",
            "-nostdin",
            "-hide_banner",
            "-loglevel",
            "error",
            "-ss",
            f"{at:.3f}",
            *SAFE_INPUT,
            "mov",
            "-i",
            str(clip),
            "-frames:v",
            "1",
            "-f",
            "image2pipe",
            "-c:v",
            "png",
            "-",
        ],
        PROBE_TIMEOUT,
    )
    if result.returncode != 0 or not result.stdout:
        raise RejectedVideoError("could not read a frame")
    return result.stdout


def process_video(src: Path, workdir: Path) -> ProcessedVideo:
    demuxer, _ = check(probe(src))
    clip = workdir / "video.mp4"
    transcode(src, clip, demuxer)
    out = probe(clip)
    stream = _video_stream(out)
    seconds = _duration(out, stream)
    try:
        poster = process_image(poster_frame(clip, seconds))
    except RejectedImageError as exc:
        raise RejectedVideoError(f"bad poster frame: {exc}") from exc
    return ProcessedVideo(
        path=clip,
        width=int(stream["width"]),
        height=int(stream["height"]),
        duration_ms=round(seconds * 1000),
        poster=poster,
    )
