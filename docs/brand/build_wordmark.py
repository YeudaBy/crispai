"""Builds the Crispi wordmark's outlines (apps/web/src/components/wordmark.tsx) from the font.

"Crispi" is set in Shrikhand with its own spacing and kerning, both i's dotless. The first i
gets the logo's chef's hat (the HAT outline from build_logo.py) and the last i a basil leaf with
its rib cut out. Prints the viewBox and the paths as JSON, in y-down SVG units; paste them into
the constants in wordmark.tsx. Shrikhand is under the SIL Open Font License
(https://fonts.google.com/specimen/Shrikhand). Run from the repo root:

    uv run --with fonttools python docs/brand/build_wordmark.py path/to/Shrikhand-Regular.ttf
"""
import json, math, sys

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont

font = TTFont(sys.argv[1])
glyphs, cmap, hmtx = font.getGlyphSet(), font.getBestCmap(), font["hmtx"]


def kern(a, b):
    """The GPOS pair adjustment between two glyphs (formats 1 and 2), or 0."""
    for lookup in font["GPOS"].table.LookupList.Lookup:
        if lookup.LookupType != 2:
            continue
        for st in lookup.SubTable:
            if a not in st.Coverage.glyphs:
                continue
            if st.Format == 1:
                for pv in st.PairSet[st.Coverage.glyphs.index(a)].PairValueRecord:
                    if pv.SecondGlyph == b and pv.Value1:
                        return getattr(pv.Value1, "XAdvance", 0) or 0
            else:
                c1, c2 = st.ClassDef1.classDefs.get(a, 0), st.ClassDef2.classDefs.get(b, 0)
                v = st.Class1Record[c1].Class2Record[c2].Value1
                if v:
                    return getattr(v, "XAdvance", 0) or 0
    return 0


names = ["dotlessi" if ch == "ı" else cmap[ord(ch)] for ch in "Crıspı"]
placed, x = [], 0
for i, n in enumerate(names):
    placed.append((n, x))
    x += hmtx[n][0] + (kern(n, names[i + 1]) if i + 1 < len(names) else 0)
width = x

# Font units (y up) to the wordmark's SVG units (y down).
X0, TOP = -50, 1010
num = lambda v: ("%.1f" % v).rstrip("0").rstrip(".")


def outline(name, dx):
    pen = SVGPathPen(glyphs, ntos=num)
    glyphs[name].draw(TransformPen(pen, (1, 0, 0, -1, dx - X0, TOP)))
    return pen.getCommands()


letters = " ".join(outline(n, dx) for n, dx in placed)
DOT_X, DOT_Y = 320, 652  # the centre of Shrikhand's i dot
first_i, last_i = placed[2][1], placed[5][1]

# The chef's hat from build_logo.py (512 grid, bottom at y 344, centre at x 256).
HAT = ("M178 330L178 281.4A56 56 0 0 1 185.8 170A72 72 0 0 1 326.2 170A56 56 0 0 1 334 281.4"
       "L334 330Q334 344 320 344L192 344Q178 344 178 330Z")
hat_transform = (f"translate({first_i + DOT_X - 10 - X0:.1f} {TOP - 560:.1f}) "
                 "scale(1.05) translate(-256 -344)")

# A basil leaf over the last i, tilted up and away from the word.
L, W, TILT = 300, 150, -38
lcx, lcy = last_i + DOT_X + 40 - X0, TOP - (DOT_Y + 70)


def pt(px, py):
    a = math.radians(TILT)
    return f"{lcx + px * math.cos(a) - py * math.sin(a):.1f} {lcy + px * math.sin(a) + py * math.cos(a):.1f}"


leaf = (f"M{pt(-L/2, 0)} C{pt(-L/4, W*.75)} {pt(L/4, W*.75)} {pt(L/2, 0)} "
        f"C{pt(L/4, -W*.75)} {pt(-L/4, -W*.75)} {pt(-L/2, 0)}Z "
        f"M{pt(-L/2+40, -6)} L{pt(L/2-50, -6)} L{pt(L/2-50, 6)} L{pt(-L/2+40, 6)}Z")
stem = f"M{pt(-L/2, 0)} L{pt(-L/2-55, 8)}"

view_w = math.ceil(max(width - X0 + 40, lcx + L / 2 + 30))
print(json.dumps({
    "viewBox": f"0 0 {view_w} {TOP + 210}",
    "letters": letters,
    "hat": HAT,
    "hatTransform": hat_transform,
    "leaf": leaf,
    "stem": stem,
}, indent=1))
