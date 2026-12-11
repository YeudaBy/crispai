"""Builds the taxonomy icons: one small drawing per category, cuisine, diet and difficulty.

Same line as the default avatars, on a 32 x 32 grid: ink (currentColor) for the thing, the
accent for one detail. Diets that leave something out add an accent slash; the three kosher
kinds add a small accent seal; difficulty fills one, two or three bars. Writes, next to this file:

- svg/<key>.svg      standalone files (ink = currentColor, accent = the light theme accent)
- icons.json         keys by kind and path data, for the web and Android
- apps/web/src/generated/taxonomy-icons.ts  the same path data for the web app

Keys match the API's codes: category slugs, cuisine slugs, dietary flag codes and the
difficulty enum. Run from the repo root (standard library only):

    python3 packages/taxonomy-icons/build.py
"""

import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
ACCENT_LIGHT = "#b5381f"
GRID = 32
STROKE = 1.5  # renderers keep lines about 1.5 px on screen


def ell(cx: float, cy: float, rx: float, ry: float) -> str:
    return f"M{cx - rx:g} {cy:g}a{rx:g} {ry:g} 0 1 0 {2 * rx:g} 0a{rx:g} {ry:g} 0 1 0 {-2 * rx:g} 0"


SLASH = "M6.5 25.5L25.5 6.5"
SEAL = [ell(24.5, 24.5, 4, 4), "M22.7 24.6L24 25.9L26.4 23.3"]
BOWL = ["M5 16H27", "M6 16C6 22 10.5 25.5 16 25.5S26 22 26 16", "M13 25.4H19"]
BARS = ["M6.5 18.5H10.5V25H6.5Z", "M14 14H18V25H14Z", "M21.5 9.5H25.5V25H21.5Z"]

KINDS = {
    "category": ["breakfast", "main", "soup", "salad", "side", "baking", "dessert", "snack", "drink", "sauce"],
    "cuisine": [
        "israeli", "middle_eastern", "mediterranean", "north_african", "ashkenazi", "italian",
        "french", "asian", "indian", "mexican", "american",
    ],
    "diet": [
        "vegetarian", "vegan", "gluten_free", "dairy_free", "nut_free", "egg_free", "low_carb",
        "kosher_meat", "kosher_dairy", "parve",
    ],
    "difficulty": ["easy", "medium", "hard"],
}

ICONS = {
  # ---- categories
  "all": {"ink": ["M6 6H13V13H6Z", "M19 6H26V13H19Z", "M6 19H13V26H6Z"], "accent": ["M19 19H26V26H19Z"]},
  "breakfast": {"ink": ["M7 17.5C5.6 13.4 9 9.6 13.4 10.2C16.4 7.2 22.8 8 24 12.6C27.4 14.6 26.6 20.6 22.2 21.4C19.8 24.6 13 24.8 10.6 21.6C8.2 21.4 6.8 19.6 7 17.5Z"],
    "accent": [ell(16.4, 16, 3.4, 3.4)]},
  "main": {"ink": ["M6.5 21.5C6.5 15.5 10.8 11.5 16 11.5S25.5 15.5 25.5 21.5", "M4.5 21.5H27.5", "M7 25H25"],
    "accent": [ell(16, 9.6, 1.6, 1.6)]},
  "soup": {"ink": BOWL,
    "accent": ["M12 12.5C10.8 11 13.2 9.6 12 8", "M16 12.5C14.8 11 17.2 9.6 16 8", "M20 12.5C18.8 11 21.2 9.6 20 8"]},
  "salad": {"ink": BOWL,
    "accent": ["M10.5 16C8.8 12.4 10.6 9.4 14 9C14.6 12.4 13.4 14.8 10.5 16Z", "M17.5 16C17.8 11.8 20.8 9.8 24 10.6C23.4 13.8 21 15.8 17.5 16Z", ell(15.6, 13.6, 1.5, 1.5)]},
  "side": {"ink": ["M9.5 14H22.5L20.8 26.5H11.2Z"],
    "accent": ["M12.2 14L11.2 8", "M14.8 14L14.6 6.5", "M17.4 14L18 7.5", "M20 14L21.4 9"]},
  "baking": {"ink": ["M4.5 21C4.5 15.6 9.6 11.5 16 11.5C22.4 11.5 27.5 15.6 27.5 21Q27.5 23 25.5 23H6.5Q4.5 23 4.5 21Z"],
    "accent": ["M9.5 17Q11 14.8 13.4 14.2", "M14.4 16.4Q15.9 14.2 18.3 13.6", "M19.2 17Q20.7 14.8 23.1 14.2"]},
  "dessert": {"ink": ["M5 14.5H27V24.5H5Z", "M5 14.5L21 9L27 14.5", "M5 19.5H27"],
    "accent": [ell(19.5, 7.2, 2, 2), "M20.6 5.6Q21.6 3.6 23.6 3.4"]},
  "snack": {"ink": ["M9 13H23L21 26.5H11Z", "M13.8 13L14.4 26.5", "M18.2 13L17.6 26.5"],
    "accent": ["M9.4 13C8 11 9.8 8.4 12 9.2C12.6 6.8 16 6.4 17 8.6C18.6 7.2 21.6 8.2 21.4 10.4C23.4 10.8 23.8 12.4 22.6 13"]},
  "drink": {"ink": ["M9 9H23L21.2 26Q21.1 27 20 27H12Q10.9 27 10.8 26Z", "M9.7 15H22.3"],
    "accent": ["M15.5 22L20.5 5H24"]},
  "sauce": {"ink": ["M9 12H23V25Q23 27 21 27H11Q9 27 9 25Z", "M10.5 8H21.5V12H10.5Z"],
    "accent": ["M12.5 16.5H19.5V22.5H12.5Z"]},
  # ---- cuisines
  "israeli": {"ink": ["M6 15H26C26 21.5 21.5 26 16 26S6 21.5 6 15Z"],
    "accent": [ell(11.6, 12.4, 2.4, 2.4), ell(16.4, 11.4, 2.4, 2.4), ell(20.8, 12.8, 2.2, 2.2)]},
  "middle_eastern": {"ink": ["M4 19H28", "M6 19C7 23 11 25.5 16 25.5S25 23 26 19", "M8 19C9 14.8 12.5 12.8 16 12.8S23 14.8 24 19"],
    "accent": ["M12.5 16.6Q16 14.8 19.5 16.6", ell(16, 10, 1.2, 1.2)]},
  "mediterranean": {"ink": ["M5 26C10.5 20.5 17 14 26.5 6.5", "M11.2 20.1C9 18.6 8.8 15.6 10.4 13.8C12.2 15.4 12.6 18.2 11.2 20.1Z", "M17.6 14.2C15.6 12.6 15.6 9.6 17.4 7.9C19 9.6 19.2 12.4 17.6 14.2Z", "M14.2 17.2C16.8 16.2 19.4 17.2 20.4 19.4C18 20.6 15.4 19.6 14.2 17.2Z"],
    "accent": [ell(22.6, 13.2, 1.9, 2.5), ell(7.6, 22.4, 1.9, 2.5)]},
  "north_african": {"ink": ["M5 23H27", "M6 23Q7 26.5 10 26.5H22Q25 26.5 26 23", "M7.5 23C10.5 21 13 15 15 8.6H17C19 15 21.5 21 24.5 23"],
    "accent": [ell(16, 6.8, 1.7, 1.7)]},
  "ashkenazi": {"ink": [ell(16, 17, 11, 7.5), ell(16, 16.4, 3.6, 2)],
    "accent": ["M9.5 14.2L10.6 13.6", "M13 11.6L14.2 11.4", "M19 11.8L20.2 12.2", "M22.2 14.6L23 15.4", "M10.8 20.6L12 21", "M20.6 21L21.6 20.4", "M15.6 22.6H16.8"]},
  "italian": {"ink": ["M6 9C12.5 6.5 19.5 6.5 26 9L16 27.5Z", "M6.9 11.2C13 9 19 9 25.1 11.2"],
    "accent": [ell(13, 14.2, 1.8, 1.8), ell(19, 15, 1.7, 1.7), ell(15.8, 20.4, 1.5, 1.5)]},
  "french": {"ink": ["M4.5 23C5.5 14.5 10.2 9.5 16 9.5S26.5 14.5 27.5 23C24.6 20.2 20.6 18.6 16 18.6S7.4 20.2 4.5 23Z"],
    "accent": ["M10.4 19.8L9.2 13", "M16 18.6V9.5", "M21.6 19.8L22.8 13"]},
  "asian": {"ink": BOWL,
    "accent": ["M13.5 14L24.5 4.5", "M17 14.5L27 7.5"]},
  "indian": {"ink": ["M5.5 24C9 17 12.4 10.6 15 7.2Q16 5.8 17 7.2C19.6 10.6 23 17 26.5 24Q16 27.4 5.5 24Z"],
    "accent": ["M16 10.4Q15.2 18 14.4 25.4", "M8.6 24.9L9.2 26.1", "M12 25.5L12.3 26.8", "M19.8 25.5L19.5 26.8", "M23.2 24.9L22.6 26.1"]},
  "mexican": {"ink": ["M4.5 24C4.5 17 9.6 12 16 12S27.5 17 27.5 24H4.5Z", "M8.5 24C8.5 19.4 11.8 16 16 16"],
    "accent": ["M6.4 16.6Q7.6 13.8 9.6 15Q10.8 11.6 13.2 12.8Q14.8 9.8 17 11.6Q19.2 9.6 20.8 12.4Q23 11.6 23.8 14.2Q25.8 14.4 26 17"]},
  "american": {"ink": ["M6 15C6 10.2 10.5 7.5 16 7.5S26 10.2 26 15Z", "M6 21.5H26V23Q26 25.5 23.5 25.5H8.5Q6 25.5 6 23V21.5Z", "M5.5 18.5H26.5"],
    "accent": ["M5.5 16.2Q7.5 17.4 9.5 16.2Q11.5 17.4 13.5 16.2Q15.5 17.4 17.5 16.2Q19.5 17.4 21.5 16.2Q23.5 17.4 26.5 16.2"]},
  # ---- diets
  "vegetarian": {"ink": ["M7 25.5C9 20 14 14 19 12C21 11.4 21.8 12.2 21.2 14.2C19.2 19.2 13.2 24 7 25.5Z", "M12 21.2L13.8 22.6", "M15.6 17.4L17.2 18.6"],
    "accent": ["M20.4 12.4Q19.6 8.2 21.6 5.4", "M21 12.8Q23.8 9.8 27 9.8", "M20.8 12.6Q22.6 9.6 25.4 6.4"]},
  "vegan": {"ink": ["M7.5 24.5C7.5 14.5 13.5 8 25 7C25 18.5 18.5 24.5 7.5 24.5Z", "M12 20Q11.6 17.6 11.8 15.4", "M12 20Q14.4 20.4 16.6 20.2", "M16 16Q15.7 13.4 16.2 11", "M16 16Q18.6 16.3 21 15.8"],
    "accent": ["M6 26L20.5 11.5"]},
  "gluten_free": {"ink": ["M16 27V10", "M16 14C13.6 13 13.1 10.4 14.1 8.4C16.1 9.4 16.6 12 16 14Z", "M16 14C18.4 13 18.9 10.4 17.9 8.4C15.9 9.4 15.4 12 16 14Z", "M16 19C13.6 18 13.1 15.4 14.1 13.4C16.1 14.4 16.6 17 16 19Z", "M16 19C18.4 18 18.9 15.4 17.9 13.4C15.9 14.4 15.4 17 16 19Z", "M16 9.6V5.4"],
    "accent": [SLASH]},
  "dairy_free": {"ink": ["M11 12L13 8H19L21 12V26.5H11Z", "M11 12H21", "M13 8V5.5H19V8"],
    "accent": [SLASH]},
  "nut_free": {"ink": ["M9.2 15C9.2 22 12.6 26 16 26S22.8 22 22.8 15", "M8 15C8 10.8 11.5 8.6 16 8.6S24 10.8 24 15Z", "M16 8.6V5.4"],
    "accent": [SLASH]},
  "egg_free": {"ink": ["M16 6C20.5 6 23.5 13 23.5 18.5C23.5 23 20 26 16 26S8.5 23 8.5 18.5C8.5 13 11.5 6 16 6Z"],
    "accent": [SLASH]},
  "low_carb": {"ink": ["M9 26.5V14C6.4 13 6.6 8 10.6 7H21.4C25.4 8 25.6 13 23 14V26.5Z"],
    "accent": ["M16 12V22", "M12.6 18.6L16 22L19.4 18.6"]},
  "kosher_meat": {"ink": ["M17.5 5.5C22 5.5 24.5 9 24 12.6C23.6 16 20.2 17.6 17.4 16.8L12.6 21.6Q13.4 24.4 11.4 24.8Q9.6 24.8 9.4 23.4Q7 23.2 7 21.6Q7.4 19.6 10.2 20.2L15 15.4C14 12.6 14 5.5 17.5 5.5Z"],
    "accent": SEAL},
  "kosher_dairy": {"ink": ["M8 7H18L17 24Q16.9 25 16 25H10Q9.1 25 9 24Z", "M8.5 12.5H17.5"],
    "accent": SEAL},
  "parve": {"ink": ["M4.5 13.5C7.5 9.5 11.5 8 15 8C18.5 8 21 10 22.5 12.5L26 9.5V17.5L22.5 14.5C21 17 18.5 19 15 19C11.5 19 7.5 17.5 4.5 13.5Z", ell(9.6, 12.6, 0.7, 0.7), "M17 10.2Q15.6 13.5 17 16.8"],
    "accent": SEAL},
  # ---- difficulty: three bars, the accent fills how many
  "easy": {"ink": BARS, "accent": [], "fill": BARS[:1]},
  "medium": {"ink": BARS, "accent": [], "fill": BARS[:2]},
  "hard": {"ink": BARS, "accent": [], "fill": BARS},
}


def parts(key: str) -> dict:
    data = ICONS[key]
    return {"ink": data["ink"], "accent": data["accent"], "fill": data.get("fill", [])}


def svg(key: str, accent: str = ACCENT_LIGHT) -> str:
    p = parts(key)
    out = [
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {GRID} {GRID}" fill="none" '
        f'stroke-width="{STROKE}" stroke-linecap="round" stroke-linejoin="round">'
    ]
    out += [f'<path d="{d}" fill="{accent}" stroke="none"/>' for d in p["fill"]]
    out += [f'<path d="{d}" stroke="currentColor"/>' for d in p["ink"]]
    out += [f'<path d="{d}" stroke="{accent}"/>' for d in p["accent"]]
    out.append("</svg>")
    return "\n".join(out) + "\n"


def main() -> None:
    keys = [k for ks in KINDS.values() for k in ks] + ["all"]
    assert sorted(keys) == sorted(ICONS), set(keys) ^ set(ICONS)
    (HERE / "svg").mkdir(exist_ok=True)
    for key in ICONS:
        (HERE / "svg" / f"{key}.svg").write_text(svg(key))
    manifest = {"version": 1, "grid": GRID, "stroke": STROKE, "kinds": KINDS, "icons": {k: parts(k) for k in ICONS}}
    (HERE / "icons.json").write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n")

    union = " | ".join(f'(typeof {k.upper()}_ICON_KEYS)[number]' for k in KINDS)
    ts = ["// Generated by packages/taxonomy-icons/build.py. Do not edit by hand.", ""]
    for kind, ks in KINDS.items():
        ts.append(f"export const {kind.upper()}_ICON_KEYS = {json.dumps(ks)} as const;")
    ts += [
        "",
        f'export type TaxonomyIconKey = "all" | {union};',
        "",
        f"export const ICON_GRID = {GRID};",
        "",
        "export const TAXONOMY_ICONS: Record<",
        "  TaxonomyIconKey,",
        "  { ink: readonly string[]; accent: readonly string[]; fill: readonly string[] }",
        f"> = {json.dumps({k: parts(k) for k in ICONS}, indent=2)};",
        "",
    ]
    out = HERE.parent.parent / "apps" / "web" / "src" / "generated"
    out.mkdir(parents=True, exist_ok=True)
    (out / "taxonomy-icons.ts").write_text("\n".join(ts))


if __name__ == "__main__":
    main()
