"""Builds the site's fallback link preview (1200x630) and the 512 px logo for structured data.

Pages without a picture of their own (home, profiles without an avatar, recipes without a
cover) use apps/web/public/og-default.png; Organization JSON-LD points at
apps/web/public/logo-512.png. Run from the repo root:

    uv run --with cairosvg --with pillow --with shapely --with svgelements python docs/brand/build_og.py
"""
import io
import os
import sys

import cairosvg
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(__file__))
from build_logo import BG, T, icon_svg, mark_svg  # noqa: E402

FONTS = "apps/mobile/assets/fonts"
OUT = "apps/web/public"
INK = "#2b2622"
W, H = 1200, 630


def png(svg: str, size: int) -> Image.Image:
    data = cairosvg.svg2png(bytestring=svg.encode(), output_width=size, output_height=size)
    return Image.open(io.BytesIO(data)).convert("RGBA")


def main() -> None:
    card = Image.new("RGBA", (W, H), BG)
    mark = png(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">{mark_svg()}</svg>', 420)
    card.alpha_composite(mark, (W - 420 - 70, (H - 420) // 2))
    draw = ImageDraw.Draw(card)
    word = ImageFont.truetype(f"{FONTS}/Heebo-600.ttf", 132)
    tag = ImageFont.truetype(f"{FONTS}/Heebo-400.ttf", 46)
    right = W - 420 - 110
    draw.text((right, 300), "CrispAI", font=word, fill=T, anchor="rs")
    # Hebrew, laid out right to left by libraqm.
    draw.text((right, 380), "לכתוב, לשתף ולבשל מתכונים.", font=tag, fill=INK, anchor="rs",
              direction="rtl", language="he")
    card.convert("RGB").save(f"{OUT}/og-default.png", optimize=True)
    png(icon_svg(rounded=False), 512).convert("RGB").save(f"{OUT}/logo-512.png", optimize=True)


if __name__ == "__main__":
    main()
