import pytest

from app.modules.recipes.domain.links import classify


@pytest.mark.parametrize(
    ("url", "platform", "kind", "embed"),
    [
        ("https://www.youtube.com/watch?v=dQw4w9WgXcQ", "youtube", "video", "https://www.youtube-nocookie.com/embed/dQw4w9WgXcQ"),
        ("https://youtu.be/dQw4w9WgXcQ?t=3", "youtube", "video", "https://www.youtube-nocookie.com/embed/dQw4w9WgXcQ"),
        ("https://youtube.com/shorts/abcDEF12345", "youtube", "video", "https://www.youtube-nocookie.com/embed/abcDEF12345"),
        ("https://www.youtube.com/@chef", "youtube", "link", None),
        ("https://www.tiktok.com/@noa/video/7312345678901234567", "tiktok", "video", "https://www.tiktok.com/embed/v2/7312345678901234567"),
        ("https://vm.tiktok.com/ZM123/", "tiktok", "link", None),
        ("https://www.instagram.com/p/C1abcDEF/", "instagram", "post", "https://www.instagram.com/p/C1abcDEF/embed"),
        ("https://instagram.com/reel/C9xyz/", "instagram", "video", "https://www.instagram.com/p/C9xyz/embed"),
        ("https://www.facebook.com/watch/videos/123", "facebook", "video", None),
        ("https://example.com/my-recipe", "other", "link", None),
    ],
)  # fmt: skip
def test_classify(url: str, platform: str, kind: str, embed: str | None) -> None:
    info = classify(url)
    assert (info.platform, info.kind, info.embed_url) == (platform, kind, embed)
