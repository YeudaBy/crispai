"""Builds the default profile pictures: kitchen things wearing chef hats.

One drawing per avatar, made of stroked paths on a 64 x 64 grid. Most strokes use the
ink colour; the hat band uses the accent. Writes, next to this file:

- svg/<key>.svg      standalone files (ink = currentColor, accent = the light theme accent)
- avatars.json       ordered keys and path data, for the API, web and Android
- apps/web/src/generated/default-avatars.ts  the same path data for the web app

Run from the repo root (standard library only):

    python3 packages/default-avatars/build.py
"""

import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
ACCENT_LIGHT = "#b5381f"
STROKE = 1.25  # grid units in the files; renderers keep lines about 1.25 px on screen


def n(v: float) -> str:
    s = f"{v:.2f}".rstrip("0").rstrip(".")
    return "0" if s == "-0" else s


def circle(cx: float, cy: float, r: float) -> str:
    return f"M{n(cx - r)} {n(cy)}a{n(r)} {n(r)} 0 1 0 {n(2 * r)} 0a{n(r)} {n(r)} 0 1 0 {n(-2 * r)} 0"


def ellipse(cx: float, cy: float, rx: float, ry: float) -> str:
    return (
        f"M{n(cx - rx)} {n(cy)}a{n(rx)} {n(ry)} 0 1 0 {n(2 * rx)} 0"
        f"a{n(rx)} {n(ry)} 0 1 0 {n(-2 * rx)} 0"
    )


def rrect(x: float, y: float, w: float, h: float, r: float) -> str:
    return (
        f"M{n(x + r)} {n(y)}H{n(x + w - r)}Q{n(x + w)} {n(y)} {n(x + w)} {n(y + r)}"
        f"V{n(y + h - r)}Q{n(x + w)} {n(y + h)} {n(x + w - r)} {n(y + h)}"
        f"H{n(x + r)}Q{n(x)} {n(y + h)} {n(x)} {n(y + h - r)}V{n(y + r)}Q{n(x)} {n(y)} {n(x + r)} {n(y)}Z"
    )


def hat(cx: float, bottom: float, w: float) -> tuple[list[str], list[str]]:
    """A toque whose band sits on `bottom`. Returns (ink paths, accent paths)."""
    bh = w * 0.28
    top = bottom - bh
    left, right = cx - w / 2, cx + w / 2
    lobe = top - w * 0.42
    crown = top - w * 0.78
    puff = (
        f"M{n(left + 0.8)} {n(top)}"
        f"C{n(left - w * 0.22)} {n(top - w * 0.08)} {n(left - w * 0.14)} {n(lobe - w * 0.1)} {n(left + w * 0.24)} {n(lobe)}"
        f"C{n(left + w * 0.2)} {n(crown)} {n(right - w * 0.2)} {n(crown)} {n(right - w * 0.24)} {n(lobe)}"
        f"C{n(right + w * 0.14)} {n(lobe - w * 0.1)} {n(right + w * 0.22)} {n(top - w * 0.08)} {n(right - 0.8)} {n(top)}"
    )
    pleats = [
        f"M{n(cx - w * 0.14)} {n(top)}Q{n(cx - w * 0.17)} {n(top - w * 0.22)} {n(cx - w * 0.2)} {n(top - w * 0.36)}",
        f"M{n(cx + w * 0.14)} {n(top)}Q{n(cx + w * 0.17)} {n(top - w * 0.22)} {n(cx + w * 0.2)} {n(top - w * 0.36)}",
    ]
    band = rrect(left + 0.8, top, w - 1.6, bh, 1.2)
    return [puff, *pleats], [band]


def face(cx: float, eye_y: float, gap: float = 3.4, smile: float = 4.2) -> dict:
    """A quiet face: two filled eyes and a short smile.

    Kept apart from the body so an app can draw it larger on small avatars
    (see docs/design.md, Default avatars):
    `center` is the point to scale it around.
    """
    eyes = [circle(cx - gap, eye_y, 0.85), circle(cx + gap, eye_y, 0.85)]
    mouth = f"M{n(cx - 1.9)} {n(eye_y + smile)}Q{n(cx)} {n(eye_y + smile + 1.5)} {n(cx + 1.9)} {n(eye_y + smile)}"
    return {"center": [cx, round(eye_y + (smile + 0.75) / 2, 2)], "strokes": [mouth], "eyes": eyes}


def avatar(
    body: list[str],
    hat_at: tuple[float, float, float],
    face_at: tuple[float, ...],
    dots: list[str] | None = None,
) -> dict:
    hat_ink, hat_accent = hat(*hat_at)
    return {"ink": [*body, *hat_ink], "accent": hat_accent, "dots": dots or [], "face": face(*face_at)}


# Order matters: it is part of the assignment rule (see README.md). Only append.
AVATARS: dict[str, dict] = {
    "pot": avatar(
        [
            "M19 35H45L43.5 51.5Q43 55 39.5 55H24.5Q21 55 20.5 51.5Z",
            "M16 35H48",
            "M19.6 38.5Q14.5 38.5 14.5 41.5Q14.5 44 20 44",
            "M44.4 38.5Q49.5 38.5 49.5 41.5Q49.5 44 44 44",
        ],
        (32, 35, 18),
        (32, 42.5),
    ),
    "whisk": avatar(
        [
            "M31 46C20 38 21 26.5 32 26.5C43 26.5 44 38 33 46",
            "M31.2 46C25.5 40 25.2 31 28.6 27",
            "M32.8 46C38.5 40 38.8 31 35.4 27",
            rrect(30, 46, 4, 12, 2),
        ],
        (32, 26.6, 16),
        (32, 34.5, 3, 4),
    ),
    "rolling_pin": avatar(
        [
            rrect(18, 37.5, 28, 11, 4.5),
            "M18 43H11.5",
            "M46 43H52.5",
            rrect(8.5, 40.5, 3, 5, 1.5),
            rrect(52.5, 40.5, 3, 5, 1.5),
        ],
        (32, 37.6, 17),
        (32, 41.6, 3.2, 3.6),
    ),
    "bread": avatar(
        [
            "M16 50V41C16 33 21.5 30.5 25 31.5C27.5 27.5 36.5 27.5 39 31.5"
            "C42.5 30.5 48 33 48 41V50Q48 53.5 44.5 53.5H19.5Q16 53.5 16 50Z",
            "M20.5 34.5Q21.6 33.4 22.8 33",
            "M41.2 33Q42.4 33.4 43.5 34.5",
        ],
        (32, 28.4, 17),
        (32, 41.5),
    ),
    "cookie": avatar(
        [
            "M44 44C44 51 38.6 56 32 56C25.4 56 20 51 20 44C20 37.4 25.4 32 32 32"
            "C38.6 32 44 37.4 44 44Z",
        ],
        (32, 32.4, 17),
        (32, 42.6, 3.1, 3.8),
        [
            circle(24.6, 47.6, 1.1),
            circle(40, 41.5, 1.1),
            circle(34.5, 51.8, 1),
            circle(25.2, 38.8, 0.9),
            circle(39.4, 49.2, 0.8),
        ],
    ),
    "egg": avatar(
        ["M32 27.5C39.5 27.5 45 39.5 45 46C45 53 39.5 57 32 57C24.5 57 19 53 19 46C19 39.5 24.5 27.5 32 27.5Z"],
        (32, 27.8, 15),
        (32, 43.5),
    ),
    "mug": avatar(
        [
            "M20 35H41V50Q41 55 36 55H25Q20 55 20 50Z",
            "M41 39.5H43.5Q47.5 39.5 47.5 43.5Q47.5 47.5 43.5 47.5H41",
        ],
        (30.5, 35.1, 17),
        (30.5, 42.5),
    ),
    "spoon": avatar(
        [
            ellipse(32, 34.5, 8.5, 10.5),
            "M30.6 45L30.1 56.6Q32 58.4 33.9 56.6L33.4 45",
        ],
        (32, 24.6, 15),
        (32, 33, 3, 3.8),
    ),
    "cupcake": avatar(
        [
            "M20.5 42.5L23.4 55.5H40.6L43.5 42.5",
            "M25 42.5L26.4 55.5",
            "M39 42.5L37.6 55.5",
            "M18.6 42.5C16.4 39.4 19.4 35.6 23 36.4C23.4 31.6 29 30.6 31.2 32.6"
            "C33.6 30 40.6 31.4 40.8 36.4C44.6 35.6 47.6 39.4 45.4 42.5Z",
        ],
        (32, 31.1, 15),
        (32, 46.6, 3, 3.8),
    ),
    "pan": avatar(
        [
            circle(27, 43, 12),
            circle(27, 43, 9.2),
            "M38.4 39.2L52.6 33.4Q55.2 32.6 55.8 34.6Q56.3 36.6 53.8 37.4L39.6 43.6",
        ],
        (27, 31.2, 15),
        (27, 41.6, 2.9, 3.6),
    ),
}


def svg(key: str, data: dict, accent: str = ACCENT_LIGHT) -> str:
    ink = "".join(f'<path d="{d}"/>' for d in data["ink"])
    acc = "".join(f'<path d="{d}"/>' for d in data["accent"])
    f = data["face"]
    ink += "".join(f'<path d="{d}"/>' for d in f["strokes"])
    dots = "".join(f'<path d="{d}"/>' for d in [*f["eyes"], *data["dots"]])
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" fill="none" '
        f'stroke-width="{STROKE}" stroke-linecap="round" stroke-linejoin="round">'
        f'<title>{key}</title>'
        f'<g stroke="currentColor">{ink}</g><g class="accent" stroke="{accent}">{acc}</g>'
        f'<g fill="currentColor" stroke="none">{dots}</g></svg>\n'
    )


def main() -> None:
    (HERE / "svg").mkdir(exist_ok=True)
    for key, data in AVATARS.items():
        (HERE / "svg" / f"{key}.svg").write_text(svg(key, data))
    manifest = {
        "version": 2,
        "viewBox": 64,
        "strokeWidth": STROKE,
        "assignment": "sha256(lowercase hyphenated user id) -> first 4 bytes big-endian -> mod len(keys)",
        "keys": list(AVATARS),
        "avatars": AVATARS,
    }
    (HERE / "avatars.json").write_text(json.dumps(manifest, indent=2) + "\n")
    ts = [
        "// Generated by packages/default-avatars/build.py. Do not edit by hand.",
        "",
        "export const DEFAULT_AVATAR_KEYS = " + json.dumps(list(AVATARS)) + " as const;",
        "",
        "export type DefaultAvatarKey = (typeof DEFAULT_AVATAR_KEYS)[number];",
        "",
        "export const VIEW_BOX = 64;",
        "",
        "export const AVATAR_PATHS: Record<\n  DefaultAvatarKey,\n  {\n    ink: readonly string[];\n    accent: readonly string[];\n    dots: readonly string[];\n    face: { center: readonly number[]; strokes: readonly string[]; eyes: readonly string[] };\n  }\n> = "
        + json.dumps(AVATARS, indent=2)
        + ";",
        "",
    ]
    out = HERE.parent.parent / "apps" / "web" / "src" / "generated"
    out.mkdir(parents=True, exist_ok=True)
    (out / "default-avatars.ts").write_text("\n".join(ts))


if __name__ == "__main__":
    main()
