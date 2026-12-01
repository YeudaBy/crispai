"""Social posts and videos attached to a recipe (YouTube, TikTok, Instagram, Facebook)."""

import re
from dataclasses import dataclass
from urllib.parse import parse_qs, urlparse


@dataclass(frozen=True, slots=True)
class LinkInfo:
    platform: str  # youtube | tiktok | instagram | facebook | other
    kind: str  # video | post | link
    embed_url: str | None


_YT_ID = re.compile(r"^[A-Za-z0-9_-]{6,20}$")


def classify(url: str) -> LinkInfo:
    """Platform, kind and an embeddable URL (when the platform offers one)."""
    parsed = urlparse(url)
    host = (parsed.hostname or "").lower().removeprefix("www.").removeprefix("m.")
    path = parsed.path.rstrip("/")
    parts = [p for p in path.split("/") if p]

    if host in ("youtube.com", "youtu.be", "music.youtube.com"):
        video = None
        if host == "youtu.be" and parts:
            video = parts[0]
        elif parts[:1] == ["watch"]:
            video = next(iter(parse_qs(parsed.query).get("v", [])), None)
        elif len(parts) >= 2 and parts[0] in ("shorts", "embed", "live"):
            video = parts[1]
        if video and _YT_ID.match(video):
            return LinkInfo("youtube", "video", f"https://www.youtube-nocookie.com/embed/{video}")
        return LinkInfo("youtube", "link", None)

    if host.endswith("tiktok.com"):
        if len(parts) >= 3 and parts[1] == "video" and parts[2].isdigit():
            return LinkInfo("tiktok", "video", f"https://www.tiktok.com/embed/v2/{parts[2]}")
        return LinkInfo("tiktok", "link", None)

    if host in ("instagram.com", "instagr.am"):
        if len(parts) >= 2 and parts[0] in ("p", "reel", "reels", "tv"):
            kind = "post" if parts[0] == "p" else "video"
            code = parts[1]
            return LinkInfo("instagram", kind, f"https://www.instagram.com/p/{code}/embed")
        return LinkInfo("instagram", "link", None)

    if host in ("facebook.com", "fb.watch"):
        return LinkInfo(
            "facebook", "video" if "video" in path or host == "fb.watch" else "post", None
        )

    return LinkInfo("other", "link", None)
