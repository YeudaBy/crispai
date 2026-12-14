"""Builds the chat wallpaper: a seamless tile of thin kitchen doodles, like a chat app's.

The doodles are the default profile pictures (kitchen things in chef hats, from
packages/default-avatars) mixed with Tabler's outline food and kitchen icons, at small
random turns. One colour (black) on transparent: the apps tint it to the theme and keep it
faint, so it reads as texture behind the messages.

Writes the same file to:

- apps/web/public/patterns/chat.svg      (used as a CSS mask)
- apps/mobile/assets/patterns/chat.svg   (drawn with a colour filter)

Run from the repo root after `pnpm install` (standard library only):

    python3 packages/chat-pattern/build.py
"""

import json
import math
import random
import re
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TILE = 480  # px; the apps draw the tile at this size
LINE = 1.15  # on-screen stroke width in px
SEED = 7

ICONS = [
    "carrot", "pizza", "lemon", "fish", "ice-cream", "coffee", "cheese", "apple", "pepper",
    "milk", "baguette", "mushroom", "salt", "cherry", "avocado", "bowl-chopsticks", "cooker",
    "tools-kitchen-2", "cup", "soup", "cake", "bread", "cookie", "egg-fried", "salad", "meat",
    "bottle", "glass-full", "chef-hat", "egg", "wheat", "candy", "melon", "fridge", "microwave",
    "flame", "heart", "star", "sparkles", "leaf",
]


def n(v: float) -> str:
    s = f"{v:.2f}".rstrip("0").rstrip(".")
    return "0" if s == "-0" else s


def tabler_paths(name: str) -> list[str]:
    """An outline icon's shapes as path data on its 24 x 24 grid."""
    base = next(ROOT.glob("node_modules/.pnpm/@tabler+icons@*/node_modules/@tabler/icons/icons"))
    tree = ET.parse(base / "outline" / f"{name}.svg")
    out = []
    for el in tree.getroot():
        tag = el.tag.split("}")[-1]
        a = el.attrib
        if a.get("stroke") == "none":
            continue
        if tag == "path":
            out.append(a["d"])
        elif tag == "circle":
            cx, cy, r = (float(a[k]) for k in ("cx", "cy", "r"))
            out.append(f"M{n(cx - r)} {n(cy)}a{n(r)} {n(r)} 0 1 0 {n(2 * r)} 0a{n(r)} {n(r)} 0 1 0 {n(-2 * r)} 0")
        elif tag == "ellipse":
            cx, cy, rx, ry = (float(a[k]) for k in ("cx", "cy", "rx", "ry"))
            out.append(f"M{n(cx - rx)} {n(cy)}a{n(rx)} {n(ry)} 0 1 0 {n(2 * rx)} 0a{n(rx)} {n(ry)} 0 1 0 {n(-2 * rx)} 0")
        elif tag == "line":
            out.append(f"M{a['x1']} {a['y1']}L{a['x2']} {a['y2']}")
        elif tag == "rect":
            x, y, w, h = (float(a.get(k, 0)) for k in ("x", "y", "width", "height"))
            out.append(f"M{n(x)} {n(y)}h{n(w)}v{n(h)}h{n(-w)}Z")
        elif tag in ("polyline", "polygon"):
            pts = re.split(r"[\s,]+", a["points"].strip())
            d = "M" + " ".join(pts)
            out.append(d + ("Z" if tag == "polygon" else ""))
    return out


def doodles() -> list[dict]:
    """Every doodle: its strokes, filled dots, grid size and drawn size in px."""
    avatars = json.loads((ROOT / "packages/default-avatars/avatars.json").read_text())
    items = []
    for key in avatars["keys"]:
        a = avatars["avatars"][key]
        strokes = a["ink"] + a["accent"] + a["face"]["strokes"]
        items.append({"strokes": strokes, "fills": a["dots"] + a["face"]["eyes"], "grid": 64, "size": 62})
    for name in ICONS:
        size = 18 if name in ("heart", "star", "sparkles", "leaf") else 38
        items.append({"strokes": tabler_paths(name), "fills": [], "grid": 24, "size": size})
    return items


def build() -> str:
    rng = random.Random(SEED)
    items = doodles()
    faces = [i for i in items if i["grid"] == 64]
    icons = [i for i in items if i["grid"] == 24 and i["size"] > 20]
    small = [i for i in items if i["size"] <= 20]
    # A staggered grid with jitter: even spacing without visible rows.
    cols, rows = 7, 8
    cw, ch = TILE / cols, TILE / rows
    placed = []
    deck_faces, deck_icons = [], []
    for r in range(rows):
        for c in range(cols):
            x = (c + 0.5 + (0.5 if r % 2 else 0)) * cw + rng.uniform(-7, 7)
            y = (r + 0.5) * ch + rng.uniform(-6, 6)
            if (r * 2 + c) % 5 == 0:
                if not deck_faces:
                    deck_faces = faces[:]
                    rng.shuffle(deck_faces)
                item = deck_faces.pop()
            else:
                if not deck_icons:
                    deck_icons = icons[:]
                    rng.shuffle(deck_icons)
                item = deck_icons.pop()
            placed.append((item, x % TILE, y, rng.uniform(-35, 35), rng.uniform(0.85, 1.1)))
    # Small fillers in the gaps, like the stars and dots between a chat app's doodles.
    for r in range(rows):
        for c in range(cols):
            x = (c + (0.5 if r % 2 else 0)) * cw + rng.uniform(-4, 4)
            y = (r + 1) * ch + rng.uniform(-4, 4)
            roll = rng.random()
            if roll < 0.35:
                placed.append((rng.choice(small), x % TILE, y % TILE, rng.uniform(-30, 30), 1))
            elif roll < 0.6:
                placed.append(({"dot": rng.uniform(1.4, 2.4)}, x % TILE, y % TILE, 0, 1))
    groups = []
    for item, x, y, turn, grow in placed:
        # Draw again across each edge it touches, so the tile repeats without seams.
        reach = 40
        for dx in (-TILE, 0, TILE):
            for dy in (-TILE, 0, TILE):
                px, py = x + dx, y + dy
                if -reach < px < TILE + reach and -reach < py < TILE + reach:
                    groups.append(draw(item, px, py, turn, grow))
    body = "".join(groups)
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{TILE}" height="{TILE}" '
        f'viewBox="0 0 {TILE} {TILE}" fill="none" stroke="#000" stroke-linecap="round" '
        f'stroke-linejoin="round">{body}</svg>\n'
    )


def draw(item: dict, x: float, y: float, turn: float, grow: float = 1) -> str:
    if "dot" in item:
        r = item["dot"]
        return f'<circle cx="{n(x)}" cy="{n(y)}" r="{n(r)}" fill="#000" stroke="none"/>'
    k = item["size"] * grow / item["grid"]
    half = item["grid"] / 2
    paths = "".join(f'<path d="{d}"/>' for d in item["strokes"])
    fills = "".join(f'<path d="{d}" fill="#000" stroke="none"/>' for d in item["fills"])
    return (
        f'<g transform="translate({n(x)} {n(y)}) rotate({n(turn)}) scale({n(k)}) '
        f'translate({n(-half)} {n(-half)})" stroke-width="{n(LINE / k)}">{paths}{fills}</g>'
    )


if __name__ == "__main__":
    svg = build()
    for target in ("apps/web/public/patterns/chat.svg", "apps/mobile/assets/patterns/chat.svg"):
        path = ROOT / target
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(svg)
    print(f"chat pattern: {len(svg) // 1024} KB")
