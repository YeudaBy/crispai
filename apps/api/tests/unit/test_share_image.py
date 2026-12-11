import io

import pytest
from PIL import Image

from app.modules.recipes.share_image import (
    SIZES,
    _font,
    base_is_rtl,
    clean_title,
    render,
    visual_order,
    wrap,
)
from tests.images import jpeg_bytes


@pytest.mark.parametrize(("logical", "visual"), [
    ("עוגה", "הגוע"),
    ("Pasta", "Pasta"),
    # Numbers keep their order inside Hebrew, brackets are mirrored, Latin stays readable.
    ("עוגה (קלה) 3.5 כוסות Mix", "Mix תוסוכ 3.5 (הלק) הגוע"),
    ("100% שוקולד", "דלוקוש 100%"),
    # A Hebrew word inside an English title.
    ("Shakshuka שקשוקה style", "Shakshuka הקושקש style"),
])  # fmt: skip
def test_visual_order(logical: str, visual: str) -> None:
    assert visual_order(logical) == visual


def test_direction_comes_from_the_first_letter() -> None:
    assert base_is_rtl("3 ביצים") is True
    assert base_is_rtl("Babka בבקה") is False
    assert base_is_rtl("123") is False


def test_clean_title_drops_hebrew_points_and_extra_spaces() -> None:
    assert clean_title("  שָׁלוֹם   עוֹלָם ") == "שלום עולם"


def test_wrap_adds_an_ellipsis_when_text_is_left_over() -> None:
    font = _font(48)
    lines = wrap("מילה " * 60, font, 400, 2)
    assert len(lines) == 2
    assert lines[-1].endswith("…")
    assert all(font.getlength(line) <= 400 for line in lines)
    assert wrap("קצר", font, 400, 2) == ["קצר"]


@pytest.mark.parametrize("variant", ["card", "16x9", "4x3", "1x1"])
def test_render_sizes(variant: str) -> None:
    data = render(variant, title="עוגת שמרים", cover=jpeg_bytes(900, 1200))  # type: ignore[arg-type]
    with Image.open(io.BytesIO(data)) as image:
        assert image.format == "JPEG"
        assert image.size == SIZES[variant]  # type: ignore[index]


def test_card_without_a_photo_and_crops_need_one() -> None:
    with Image.open(io.BytesIO(render("card", title="Sourdough", cover=None))) as image:
        assert image.size == (1200, 630)
    with pytest.raises(ValueError, match="cover"):
        render("1x1", title="x", cover=None)
