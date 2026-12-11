"""Empty-state illustrations for Crispai, in the same fine line as the default avatars.

Run from the repo root: python3 packages/empty-states/build.py

Writes:
- packages/empty-states/svg/<key>.svg   one file per drawing (light colours baked in)
- packages/empty-states/empty-states.json  path data for other clients (Android)
- apps/web/src/generated/empty-states.ts   path data for the web app

Each drawing sits on a 160 x 120 canvas. "ink" paths use the text colour and "accent" paths
the accent colour. Every stroke is drawn 1.25 px wide whatever the size (non-scaling stroke).
A path may carry an SVG transform.
"""

from __future__ import annotations

import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
WIDTH, HEIGHT = 160, 120
STROKE = 1.25
INK_LIGHT, ACCENT_LIGHT = "#171615", "#b5381f"


def ell(cx: float, cy: float, rx: float, ry: float) -> str:
    return f"M{cx - rx} {cy}a{rx} {ry} 0 1 0 {2 * rx} 0a{rx} {ry} 0 1 0 {-2 * rx} 0"


def p(d: str, t: str | None = None) -> dict:
    return {"d": d, "transform": t} if t else {"d": d}


# Notifications: a serving dome lifted off the plate, steam rising.
LIFT = "translate(2 8) rotate(20 126 86)"
CLOCHE = {
    "ink": [
        p("M20 101H140"),
        p(ell(80, 96, 50, 5)),
        p("M38 86C38 60 57 46 80 46C103 46 122 60 122 86", LIFT),
        p("M34 86H126", LIFT),
        p("M76 46V43Q76 40 80 40Q84 40 84 43V46", LIFT),
        p("M49 74C51 63 58 56 67 52.5", LIFT),
    ],
    "accent": [
        p("M48 91C45 86 51 83 48 78"),
        p("M61 90C58 84 64 81 61 75"),
        p("M74 91C71 86 77 83 74 79"),
    ],
}

# Saved recipes: an open cookbook with a heart and a ribbon.
COOKBOOK = {
    "ink": [
        p("M80 52C68 46 50 45 34 49V97C50 93 68 94 80 100Z"),
        p("M80 52C92 46 110 45 126 49V97C110 93 92 94 80 100Z"),
        p("M34 51.5L30 53V101C48 97 66 98 80 104C94 98 112 97 130 101V53L126 51.5"),
        p("M80 52V100"),
        p("M88 60Q100 57 112 57.5"),
        p("M88 67Q100 64 112 64.5"),
        p("M88 74Q97 72 104 72"),
        p("M44 86Q58 83 72 87"),
    ],
    "accent": [
        p(
            "M57 79C50 74 46 70 46 66C46 62 50 60 53 61C55 61.5 56.5 63 57 64.5"
            "C57.5 63 59 61.5 61 61C64 60 68 62 68 66C68 70 64 74 57 79Z"
        ),
        p("M115 47.3V108L117.2 105.4L119.4 108V47.6"),
    ],
}

# Shopping list: an empty market basket, a sprig of herbs beside it.
BASKET = {
    "ink": [
        p("M22 101H138"),
        p("M43 60H117Q119 60 119 62V65Q119 67 117 67H43Q41 67 41 65V62Q41 60 43 60Z"),
        p("M45 67L52.5 96Q53.5 100 57.5 100H102.5Q106.5 100 107.5 96L115 67"),
        p("M52 60C52 32 108 32 108 60"),
        p("M47.3 77.5H112.7"),
        p("M50 88H110"),
        p("M66 67V100"),
        p("M80 67V100"),
        p("M94 67V100"),
    ],
    "accent": [
        p("M116 100.5C121 96.5 127 93.5 135 92"),
        p("M123 96.6C122.5 92 125 88.5 129.5 87.5C130.3 91.8 127.5 95.4 123 96.6Z"),
        p("M129.8 93.8C130.6 90 133.6 87.6 137.4 87.6C137.2 91.2 134.2 93.8 129.8 93.8Z"),
    ],
}

# Search with no results: a magnifying glass over an empty plate.
SEARCH = {
    "ink": [
        p("M20 101H140"),
        p(ell(70, 95, 44, 5)),
        p(ell(70, 94.4, 27, 2.6)),
        p(ell(96, 54, 18, 18)),
        p("M108.7 66.7L121.5 79.5"),
        p("M121.5 79.5L127 85Q129.5 87.5 132 85Q134.5 82.5 132 80L126.5 74.5L121.5 79.5"),
    ],
    "accent": [
        p("M85.5 50C86.5 44.5 90.5 40.5 96 39.5"),
    ],
}

# Profile or kitchen with no recipes yet: a mixing bowl with a wooden spoon in it.
BOWL = {
    "ink": [
        p("M22 101H138"),
        p(ell(80, 62, 42, 5)),
        p("M38 62C38 84 56 99.5 80 99.5C104 99.5 122 84 122 62"),
        p("M66 99Q80 102 94 99"),
        p("M43.5 75Q80 84 116.5 75"),
    ],
    "accent": [
        p("M97 60L121.5 30.5"),
        p("M121.5 30.5C123 28.6 126.2 28.8 127.4 30.8C128.6 32.8 127.2 35.4 124.8 35.6"),
        p("M124.8 35.6L100.6 63.2"),
    ],
}

# Folder / collection with nothing in it: a recipe box with index cards.
RECIPE_BOX = {
    "ink": [
        p("M22 101H138"),
        p("M44 66H116V96Q116 100 112 100H48Q44 100 44 96Z"),
        p("M52 66V44Q52 42 54 42H62"),
        p("M76 42H104Q106 42 106 44V66"),
        p("M58 42V36Q58 34 60 34H82L84 30.5H94L96 34H100Q102 34 102 36V42"),
        p("M71.5 77H88.5Q90 77 90 78.5V84.5Q90 86 88.5 86H71.5Q70 86 70 84.5V78.5Q70 77 71.5 77Z"),
    ],
    "accent": [
        p("M62 42L64 38H74L76 42"),
    ],
}

# Comments with none yet: two cups, steam rising, waiting for a chat.
CUPS = {
    "ink": [
        p("M20 101H140"),
        p("M38 72H70V90Q70 100 60 100H48Q38 100 38 90Z"),
        p("M38 76Q30 76 30 82Q30 88 38 88"),
        p("M90 72H122V90Q122 100 112 100H100Q90 100 90 90Z"),
        p("M122 76Q130 76 130 82Q130 88 122 88"),
    ],
    "accent": [
        p("M50 66C47 61 53 58 50 53"),
        p("M58 66C55 61 61 58 58 53"),
        p("M102 66C99 61 105 58 102 53"),
        p("M110 66C107 61 113 58 110 53"),
        p(ell(75, 62, 0.7, 0.7)),
        p(ell(80, 62, 0.7, 0.7)),
        p(ell(85, 62, 0.7, 0.7)),
    ],
}

# Page not found or something broke: a cracked egg.
EGG = {
    "ink": [
        p("M22 101H138"),
        p("M30 84C30 94 37 100 46 100C55 100 62 94 62 84"),
        p("M30 84L34 80.5L38 85L42 79.5L46 84.5L50 80L54 85L58 80.5L62 84"),
        p("M64 101C63 97.5 68 96 74 96.5C79 97 82 95 88 95.5C94 96 97 98.5 96 101"),
        p("M100 97C100 77 107 64 115 64C123 64 130 77 130 97"),
        p("M100 97L104 100.5L108 96.5L112 100.5L115 97L118 100.5L122 96.5L126 100.5L130 97"),
        p("M106 82C107 74 110 70 114 68"),
    ],
    "accent": [
        p(ell(80, 98.3, 5.5, 2.2)),
    ],
}

# Order matters only for readability. Keys are what the clients ask for.
DRAWINGS = {
    "notifications": CLOCHE,
    "saved": COOKBOOK,
    "shopping": BASKET,
    "search": SEARCH,
    "recipes": BOWL,
    "collection": RECIPE_BOX,
    "comments": CUPS,
    "not_found": EGG,
}


def svg(data: dict, ink: str = INK_LIGHT, accent: str = ACCENT_LIGHT) -> str:
    def paths(items: list[dict]) -> str:
        out = []
        for item in items:
            t = f' transform="{item["transform"]}"' if "transform" in item else ""
            out.append(f'<path d="{item["d"]}"{t}/>')
        return "".join(out)

    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {WIDTH} {HEIGHT}" fill="none" '
        f'stroke-width="{STROKE}" stroke-linecap="round" stroke-linejoin="round">'
        f'<g stroke="{ink}">{paths(data["ink"])}</g>'
        f'<g class="accent" stroke="{accent}">{paths(data["accent"])}</g></svg>\n'
    )


def main() -> None:
    (HERE / "svg").mkdir(exist_ok=True)
    for key, data in DRAWINGS.items():
        (HERE / "svg" / f"{key}.svg").write_text(svg(data))
    manifest = {
        "version": 1,
        "viewBox": [WIDTH, HEIGHT],
        "strokeWidth": STROKE,
        "keys": list(DRAWINGS),
        "drawings": DRAWINGS,
    }
    (HERE / "empty-states.json").write_text(json.dumps(manifest, indent=2) + "\n")
    out = ROOT / "apps" / "web" / "src" / "generated"
    out.mkdir(parents=True, exist_ok=True)
    (out / "empty-states.ts").write_text(
        "// Generated by packages/empty-states/build.py. Do not edit by hand.\n\n"
        "export type ArtPath = { d: string; transform?: string };\n\n"
        f"export const EMPTY_STATE_KEYS = {json.dumps(list(DRAWINGS))} as const;\n\n"
        "export type EmptyStateKey = (typeof EMPTY_STATE_KEYS)[number];\n\n"
        f"export const EMPTY_STATE_SIZE = {{ width: {WIDTH}, height: {HEIGHT} }} as const;\n\n"
        "export const EMPTY_STATE_ART: Record<\n  EmptyStateKey,\n"
        "  { ink: readonly ArtPath[]; accent: readonly ArtPath[] }\n> = "
        + json.dumps(DRAWINGS, indent=2)
        + ";\n"
    )


if __name__ == "__main__":
    main()
