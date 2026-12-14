"""Frames the app screens from test/visual/store_screenshots_test.dart for Google Play.

Each screen goes on the cream background under one short line, in each store language, at
1080x1920 (the 9:16 size Play shows best). The files are written to
apps/mobile/android/play/listing/<language>/images/phoneScreenshots/, where
infra/play/play_listing.py uploads them in name order. Run from the repo root, after the
Flutter test has written apps/mobile/build/store/:

    uv run --with pillow python docs/brand/build_screenshots.py
"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
SCREENS = ROOT / "apps/mobile/build/store"
FONTS = ROOT / "apps/mobile/assets/fonts"
LISTING = ROOT / "apps/mobile/android/play/listing"

# Colors from build_logo.py: tomato, cream background, and the site's ink.
T, BG, INK = "#b5381f", "#f6f1e7", "#2b2622"
W, H = 1080, 1920
TOP = 300  # room for the line above the screen
CORNER = 44

# One line per screen. Each says what the screen shows; nothing it doesn't.
CAPTIONS = {
    "1-home": ("מוצאים מה לבשל היום", "Find something to cook today"),
    "2-recipe": ("זמנים, דירוגים ותגובות לכל מתכון", "Times, ratings and comments"),
    "3-ingredients": ("הכמויות משתנות לפי מספר המנות", "Amounts follow the servings"),
    "4-cooking": ("שלב אחד בכל פעם, עם טיימר", "One step at a time, with timers"),
    "5-pantry": ("מה אפשר לבשל ממה שיש בבית", "Cook with what you have at home"),
    "6-saved": ("המתכונים ששמרתם, גם בלי אינטרנט", "Your saved recipes, even offline"),
}
LANGUAGES = {"iw-IL": (0, "rtl", "he"), "en-US": (1, "ltr", "en")}


def rounded(image: Image.Image, radius: int) -> Image.Image:
    mask = Image.new("L", image.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, *image.size), radius, fill=255)
    out = Image.new("RGBA", image.size)
    out.paste(image, mask=mask)
    return out


def frame(
    screen: Image.Image, caption: str, direction: str, language: str
) -> Image.Image:
    card = Image.new("RGB", (W, H), BG)
    room = H - TOP - 80
    scale = room / screen.height
    shot = screen.resize((round(screen.width * scale), room), Image.Resampling.LANCZOS)
    shot = rounded(shot.convert("RGB"), CORNER)
    x, y = (W - shot.width) // 2, TOP

    # A soft shadow so the white screen stands off the cream.
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        (x, y + 12, x + shot.width, y + shot.height + 12), CORNER, fill=(43, 38, 34, 60)
    )
    card.paste(
        shadow.filter(ImageFilter.GaussianBlur(24)),
        (0, 0),
        shadow.filter(ImageFilter.GaussianBlur(24)),
    )
    card.paste(shot, (x, y), shot)
    ImageDraw.Draw(card).rounded_rectangle(
        (x, y, x + shot.width - 1, y + shot.height - 1),
        CORNER,
        outline="#e4dccd",
        width=2,
    )

    draw = ImageDraw.Draw(card)
    size = 68
    font = ImageFont.truetype(str(FONTS / "Heebo-600.ttf"), size)
    while (
        draw.textlength(caption, font=font, direction=direction, language=language)
        > W - 120
    ):
        size -= 2
        font = ImageFont.truetype(str(FONTS / "Heebo-600.ttf"), size)
    draw.text(
        (W // 2, TOP // 2 + 10),
        caption,
        font=font,
        fill=INK,
        anchor="mm",
        direction=direction,
        language=language,
    )
    return card


def main() -> None:
    for name in CAPTIONS:
        if not (SCREENS / f"{name}.png").is_file():
            raise SystemExit(
                f"{SCREENS / name}.png is missing; run the Flutter test first"
            )
    for folder, (index, direction, language) in LANGUAGES.items():
        out = LISTING / folder / "images/phoneScreenshots"
        out.mkdir(parents=True, exist_ok=True)
        for old in out.glob("*.png"):
            old.unlink()
        for name, captions in CAPTIONS.items():
            screen = Image.open(SCREENS / f"{name}.png")
            frame(screen, captions[index], direction, language).save(
                out / f"{name}.png", optimize=True
            )
        print(f"{out.relative_to(ROOT)}: {len(CAPTIONS)} screenshots")


if __name__ == "__main__":
    main()
