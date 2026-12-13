"""Builds the Google Play graphics: the 512 px icon and the 1024x500 feature graphic.

One set per store language, written to apps/mobile/android/play/listing/<language>/images/,
where infra/play/play_listing.py picks them up. The icon is docs/brand/play-icon-512.png (made
by build_logo.py), so this script needs only Pillow with libraqm for the Hebrew line. Run from
the repo root:

    uv run --with pillow python docs/brand/build_play.py
"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
ICON = ROOT / "docs/brand/play-icon-512.png"
FONTS = ROOT / "apps/mobile/assets/fonts"
LISTING = ROOT / "apps/mobile/android/play/listing"

# Colors from build_logo.py: tomato, cream background, and the site's ink.
T, BG, INK = "#b5381f", "#f6f1e7", "#2b2622"
W, H = 1024, 500
MARK = 400  # the icon's size on the feature graphic; its cream background matches BG

TAGLINES = {
    "iw-IL": ("כותבים מתכונים ומבשלים שלב אחרי שלב", "rtl", "he"),
    "en-US": ("Write recipes. Cook step by step.", "ltr", "en"),
}


def wrap(draw, text, font, room, direction, language):
    """One line if it fits, otherwise two, split at the space nearest the middle."""
    if draw.textlength(text, font=font, direction=direction, language=language) <= room:
        return [text]
    spaces = [i for i, ch in enumerate(text) if ch == " "]
    cut = min(spaces, key=lambda i: abs(i - len(text) / 2))
    return [text[:cut], text[cut + 1 :]]


def feature_graphic(icon: Image.Image, tagline: str, direction: str, language: str) -> Image.Image:
    card = Image.new("RGB", (W, H), BG)
    mark = icon.resize((MARK, MARK), Image.Resampling.LANCZOS)
    rtl = direction == "rtl"
    # Hebrew reads from the right, so the mark sits on the right and the words end against it.
    mark_x = W - MARK - 40 if rtl else 40
    card.paste(mark, (mark_x, (H - MARK) // 2))

    draw = ImageDraw.Draw(card)
    word = ImageFont.truetype(str(FONTS / "Heebo-600.ttf"), 120)
    tag = ImageFont.truetype(str(FONTS / "Heebo-400.ttf"), 40)
    # The icon has cream padding around the mark, so the words can start inside the icon's box.
    inset = MARK * 15 // 100
    edge = mark_x + inset if rtl else mark_x + MARK - inset
    room = edge - 48 if rtl else W - 48 - edge
    lines = wrap(draw, tagline, tag, room, direction, language)
    anchor = "rs" if rtl else "ls"
    top = (H - (120 + 20 + 52 * len(lines))) // 2 + 100
    draw.text((edge, top), "CrispAI", font=word, fill=T, anchor=anchor)
    for i, line in enumerate(lines):
        draw.text(
            (edge, top + 70 + 52 * i),
            line,
            font=tag,
            fill=INK,
            anchor=anchor,
            direction=direction,
            language=language,
        )
    return card


def main() -> None:
    icon = Image.open(ICON).convert("RGB")
    if icon.size != (512, 512):
        raise SystemExit(f"{ICON} is {icon.size}, expected 512x512")
    for language, (tagline, direction, lang) in TAGLINES.items():
        out = LISTING / language / "images"
        out.mkdir(parents=True, exist_ok=True)
        icon.save(out / "icon.png", optimize=True)
        graphic = feature_graphic(icon, tagline, direction, lang)
        graphic.save(out / "featureGraphic.png", optimize=True)
        print(f"Wrote {out}/icon.png and featureGraphic.png")


if __name__ == "__main__":
    main()
