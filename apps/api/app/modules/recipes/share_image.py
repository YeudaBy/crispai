"""Link-preview and search images for a recipe (pure functions, no I/O).

`card` is the 1200x630 picture that WhatsApp, Facebook, X and others show when a recipe link
is shared: the cover photo with the title over it, or a branded card when there is no photo.
`16x9`, `4x3` and `1x1` are clean crops of the cover in the three ratios Google asks for in
Recipe `image`.

Text is laid out with Pillow's basic engine, which has no bidirectional support, so
`visual_order` puts Hebrew (and mixed Hebrew/Latin/number) lines into display order itself.
That keeps the output the same everywhere, with or without libraqm/FriBiDi on the host.
"""

import io
import unicodedata
from functools import cache
from pathlib import Path
from typing import Literal

from PIL import Image, ImageDraw, ImageFont, ImageOps

Variant = Literal["card", "16x9", "4x3", "1x1"]
VARIANTS: tuple[Variant, ...] = ("card", "16x9", "4x3", "1x1")

# Bump when the drawing changes, so cached images are rebuilt.
RENDER_VERSION = 1

SIZES: dict[Variant, tuple[int, int]] = {
    "card": (1200, 630),
    "16x9": (1200, 675),
    "4x3": (1200, 900),
    "1x1": (1200, 1200),
}
# Food photos usually have the dish a little above the middle.
CROP_CENTER = (0.5, 0.45)
JPEG_QUALITY = 85

ASSETS = Path(__file__).resolve().parents[2] / "assets"
FONT_PATH = ASSETS / "fonts" / "Heebo-600.ttf"
MARK_PATH = ASSETS / "mark-256.png"

# Brand colours (docs/brand/build_logo.py).
TERRACOTTA = (181, 56, 31)
CREAM = (246, 241, 231)
INK = (38, 34, 30)
WHITE = (255, 255, 255)
SITE_NAME = "CrispAI"

MARGIN = 72
MAX_LINES = 3


# ── Bidi: logical -> visual order for one line ──────────────────────────────

_MIRRORED = str.maketrans("()[]{}<>«»", ")(][}{><»«")


def _type(ch: str) -> str:
    kind = unicodedata.bidirectional(ch)
    if kind in ("R", "AL"):
        return "R"
    if kind == "L":
        return "L"
    if kind in ("EN", "AN"):
        return "EN"
    if kind in ("ES", "CS", "ET"):
        return kind
    return "ON"  # whitespace, punctuation and anything else neutral


def base_is_rtl(text: str) -> bool:
    """Paragraph direction from the first strong letter (Unicode rule P2)."""
    for ch in text:
        kind = _type(ch)
        if kind in ("R", "L"):
            return kind == "R"
    return False


def visual_order(text: str, rtl: bool | None = None) -> str:
    """A simplified Unicode Bidirectional Algorithm for a single line without embeddings.

    Numbers keep their left-to-right order inside right-to-left text, neutral characters
    between two runs of the same direction join them, and brackets are mirrored in
    right-to-left runs.
    """
    if not text:
        return text
    if rtl is None:
        rtl = base_is_rtl(text)
    types = [_type(ch) for ch in text]
    n = len(types)

    # W4/W5: a single separator between digits, and % or currency signs next to digits,
    # belong to the number.
    for i in range(n):
        if (
            types[i] in ("ES", "CS")
            and 0 < i < n - 1
            and types[i - 1] == "EN"
            and types[i + 1] == "EN"
        ):
            types[i] = "EN"
    for i in range(n):
        if types[i] == "ET" and (
            (i > 0 and types[i - 1] == "EN") or (i < n - 1 and types[i + 1] == "EN")
        ):
            types[i] = "EN"
    types = ["ON" if t in ("ES", "CS", "ET") else t for t in types]

    # N1/N2: neutrals take the direction of the strong types around them (numbers count as
    # right-to-left here), otherwise the paragraph direction.
    def strong(t: str) -> str:
        return "R" if t in ("R", "EN") else "L"

    i = 0
    while i < n:
        if types[i] != "ON":
            i += 1
            continue
        j = i
        while j < n and types[j] == "ON":
            j += 1
        before = strong(types[i - 1]) if i > 0 else ("R" if rtl else "L")
        after = strong(types[j]) if j < n else ("R" if rtl else "L")
        resolved = before if before == after else ("R" if rtl else "L")
        for k in range(i, j):
            types[k] = resolved
        i = j

    # I1/I2: embedding levels.
    base = 1 if rtl else 0
    levels: list[int] = []
    for t in types:
        if base == 0:
            levels.append({"L": 0, "R": 1, "EN": 2}[t])
        else:
            levels.append({"R": 1, "L": 2, "EN": 2}[t])

    # L4: mirror brackets at odd levels.
    chars = [ch.translate(_MIRRORED) if levels[k] % 2 else ch for k, ch in enumerate(text)]

    # L2: reverse every run at or above each level, from the highest level down to 1.
    for level in range(max(levels), 0, -1):
        k = 0
        while k < n:
            if levels[k] < level:
                k += 1
                continue
            m = k
            while m < n and levels[m] >= level:
                m += 1
            chars[k:m] = chars[k:m][::-1]
            levels[k:m] = levels[k:m][::-1]
            k = m
    return "".join(chars)


def clean_title(title: str) -> str:
    """One line of text the font can draw: NFC, no Hebrew points or cantillation marks."""
    text = unicodedata.normalize("NFC", " ".join(title.split()))
    return "".join(ch for ch in text if not ("֑" <= ch <= "ׇ" and unicodedata.category(ch) == "Mn"))


# ── Layout ─────────────────────────────────────────────────────────────────


@cache
def _font(size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONT_PATH), size, layout_engine=ImageFont.Layout.BASIC)


def wrap(text: str, font: ImageFont.FreeTypeFont, width: int, max_lines: int) -> list[str]:
    """Greedy word wrap in logical order; the last line ends with … when text is left over."""
    lines: list[str] = []
    words = text.split(" ")
    current = ""
    i = 0
    while i < len(words):
        candidate = f"{current} {words[i]}".strip()
        if not current or font.getlength(candidate) <= width:
            current = candidate
            i += 1
            if font.getlength(current) > width:  # one very long word: cut it
                while current and font.getlength(current + "…") > width:
                    current = current[:-1]
                current += "…"
            continue
        lines.append(current)
        current = ""
        if len(lines) == max_lines:
            break
    if current and len(lines) < max_lines:
        lines.append(current)
    elif i < len(words) and lines:
        last = lines[-1]
        while last and font.getlength(last + "…") > width:
            last = last[:-1].rstrip()
        lines[-1] = last + "…"
    return lines


def _title_block(title: str, width: int) -> tuple[ImageFont.FreeTypeFont, list[str]]:
    """The largest size (72 down to 48) at which the title fits in MAX_LINES lines."""
    for size in (72, 64, 56, 48):
        font = _font(size)
        lines = wrap(title, font, width, MAX_LINES)
        if not lines or not lines[-1].endswith("…"):
            return font, lines
    return font, lines


def _draw_lines(
    draw: ImageDraw.ImageDraw,
    lines: list[str],
    font: ImageFont.FreeTypeFont,
    *,
    rtl: bool,
    left: int,
    right: int,
    bottom: int,
    fill: tuple[int, int, int],
) -> None:
    line_height = round(font.size * 1.22)
    y = bottom - line_height * len(lines)
    for line in lines:
        visual = visual_order(line, rtl)
        if rtl:
            draw.text((right, y), visual, font=font, fill=fill, anchor="ra")
        else:
            draw.text((left, y), visual, font=font, fill=fill, anchor="la")
        y += line_height


def _brand(canvas: Image.Image, *, x: int, y: int) -> None:
    """Logo tile and the site name on a cream pill, top-left of the card."""
    mark = Image.open(MARK_PATH).convert("RGBA").resize((56, 56), Image.Resampling.LANCZOS)
    font = _font(30)
    text_w = round(font.getlength(SITE_NAME))
    pill = Image.new("RGBA", (56 + 12 + text_w + 28, 72), (0, 0, 0, 0))
    ImageDraw.Draw(pill).rounded_rectangle(
        (0, 0, pill.width - 1, pill.height - 1), radius=36, fill=(*CREAM, 240)
    )
    pill.alpha_composite(mark, (10, 8))
    ImageDraw.Draw(pill).text(
        (10 + 56 + 10, 36), SITE_NAME, font=font, fill=TERRACOTTA, anchor="lm"
    )
    canvas.alpha_composite(pill, (x, y))


def _fit_photo(cover: bytes, size: tuple[int, int]) -> Image.Image:
    with Image.open(io.BytesIO(cover)) as opened:
        photo = opened.convert("RGB")
    return ImageOps.fit(photo, size, Image.Resampling.LANCZOS, centering=CROP_CENTER)


def _to_jpeg(image: Image.Image) -> bytes:
    out = io.BytesIO()
    image.convert("RGB").save(
        out, format="JPEG", quality=JPEG_QUALITY, optimize=True, progressive=True
    )
    return out.getvalue()


def render(variant: Variant, *, title: str, cover: bytes | None) -> bytes:
    """JPEG bytes for one variant. Crops need a cover; the card works without one."""
    size = SIZES[variant]
    if variant != "card":
        if cover is None:
            raise ValueError("a crop needs a cover photo")
        return _to_jpeg(_fit_photo(cover, size))

    text = clean_title(title)
    rtl = base_is_rtl(text)
    width, height = size
    if cover is not None:
        canvas = _fit_photo(cover, size).convert("RGBA")
        # Dark gradient over the lower part so white text reads on any photo.
        shade = Image.new("L", (1, height))
        start = int(height * 0.35)
        for y in range(height):
            t = max(0.0, (y - start) / (height - start))
            shade.putpixel((0, y), int(215 * t**1.2))
        overlay = Image.new("RGBA", size, (0, 0, 0, 0))
        overlay.putalpha(shade.resize(size))
        canvas.alpha_composite(overlay)
        fill = WHITE
    else:
        canvas = Image.new("RGBA", size, (*CREAM, 255))
        mark = Image.open(MARK_PATH).convert("RGBA").resize((220, 220), Image.Resampling.LANCZOS)
        mark_x = MARGIN if rtl else width - MARGIN - 220
        canvas.alpha_composite(mark, (mark_x, (height - 220) // 2))
        fill = INK

    text_width = width - 2 * MARGIN - (0 if cover is not None else 260)
    font, lines = _title_block(text, text_width)
    draw = ImageDraw.Draw(canvas)
    if cover is not None:
        left, right = MARGIN, width - MARGIN
    elif rtl:
        left, right = width - MARGIN - text_width, width - MARGIN
    else:
        left, right = MARGIN, MARGIN + text_width
    bottom = (
        height - MARGIN
        if cover is not None
        else (height + round(font.size * 1.22) * len(lines)) // 2
    )
    _draw_lines(draw, lines, font, rtl=rtl, left=left, right=right, bottom=bottom, fill=fill)
    if cover is not None:
        _brand(canvas, x=MARGIN - 24, y=40)
    else:
        brand_font = _font(30)
        if rtl:
            draw.text(
                (width - MARGIN, 64), SITE_NAME, font=brand_font, fill=TERRACOTTA, anchor="ra"
            )
        else:
            draw.text((MARGIN, 64), SITE_NAME, font=brand_font, fill=TERRACOTTA, anchor="la")
    return _to_jpeg(canvas)
