"""Parsing and formatting of recipe quantities: integers, decimals, fractions,
unicode vulgar fractions, mixed numbers, ranges and a few number words (en + he)."""

import re
from dataclasses import dataclass
from decimal import ROUND_HALF_UP, Decimal
from fractions import Fraction

VULGAR_FRACTIONS: dict[str, Fraction] = {
    "½": Fraction(1, 2), "⅓": Fraction(1, 3), "⅔": Fraction(2, 3), "¼": Fraction(1, 4),
    "¾": Fraction(3, 4), "⅕": Fraction(1, 5), "⅖": Fraction(2, 5), "⅗": Fraction(3, 5),
    "⅘": Fraction(4, 5), "⅙": Fraction(1, 6), "⅚": Fraction(5, 6), "⅛": Fraction(1, 8),
    "⅜": Fraction(3, 8), "⅝": Fraction(5, 8), "⅞": Fraction(7, 8),
}  # fmt: skip
_VULGAR = "".join(VULGAR_FRACTIONS)

NUMBER_WORDS: dict[str, Fraction] = {
    # English
    "a": Fraction(1), "an": Fraction(1), "one": Fraction(1), "two": Fraction(2),
    "three": Fraction(3), "four": Fraction(4), "five": Fraction(5), "six": Fraction(6),
    "seven": Fraction(7), "eight": Fraction(8), "nine": Fraction(9), "ten": Fraction(10),
    "eleven": Fraction(11), "twelve": Fraction(12), "dozen": Fraction(12),
    "half": Fraction(1, 2), "quarter": Fraction(1, 4),
    # Hebrew
    "אחד": Fraction(1), "אחת": Fraction(1), "שני": Fraction(2), "שתי": Fraction(2),
    "שניים": Fraction(2), "שתיים": Fraction(2), "שלוש": Fraction(3), "שלושה": Fraction(3),
    "ארבע": Fraction(4), "ארבעה": Fraction(4), "חמש": Fraction(5), "חמישה": Fraction(5),
    "שש": Fraction(6), "שישה": Fraction(6), "חצי": Fraction(1, 2), "רבע": Fraction(1, 4),
    "שליש": Fraction(1, 3), "תריסר": Fraction(12),
}  # fmt: skip

# A single number: "1 1/2", "1½", "½", "1/2", "1.5", "1,5", "2".
_NUMBER = rf"""
    (?:\d+\s+\d+\s*/\s*\d+)          # mixed: 1 1/2
  | (?:\d+\s*[{_VULGAR}])            # mixed unicode: 1½ / 1 ½
  | (?:\d+\s*/\s*\d+)                # fraction: 1/2
  | (?:[{_VULGAR}])                  # unicode: ½
  | (?:\d+(?:[.,]\d+)?)              # decimal / integer
"""
_RANGE_SEP = r"\s*(?:-|–|—|~|to|or|עד|או)\s*"
QUANTITY_RE = re.compile(
    rf"(?P<min>{_NUMBER})(?:{_RANGE_SEP}(?P<max>{_NUMBER}))?",
    re.VERBOSE | re.IGNORECASE,
)


@dataclass(frozen=True, slots=True)
class Quantity:
    min: Decimal
    max: Decimal | None = None

    def scaled(self, factor: Decimal) -> "Quantity":
        return Quantity(self.min * factor, self.max * factor if self.max is not None else None)


def to_fraction(text: str) -> Fraction:
    """Convert one number token (see `_NUMBER`) to an exact Fraction."""
    t = text.strip()
    if t in VULGAR_FRACTIONS:
        return VULGAR_FRACTIONS[t]
    if t and t[-1] in VULGAR_FRACTIONS:
        return Fraction(int(t[:-1].strip())) + VULGAR_FRACTIONS[t[-1]]
    if "/" in t:
        whole = Fraction(0)
        parts = t.split()
        if len(parts) > 1 and "/" not in parts[0]:
            whole = Fraction(int(parts[0]))
            t = "".join(parts[1:])
        num, den = (p.strip() for p in t.split("/", 1))
        return whole + Fraction(int(num), int(den))
    return Fraction(t.replace(",", "."))


def fraction_to_decimal(value: Fraction, places: int = 3) -> Decimal:
    quantum = Decimal(1).scaleb(-places)
    result = (Decimal(value.numerator) / Decimal(value.denominator)).quantize(
        quantum, rounding=ROUND_HALF_UP
    )
    return clean_decimal(result)


def clean_decimal(value: Decimal) -> Decimal:
    """Drop trailing zeros without switching to exponent form (800, not 8E+2; 1.5, not 1.500)."""
    if value == value.to_integral():
        return value.quantize(Decimal(1))
    return value.normalize()


def parse_quantity(text: str) -> Quantity | None:
    """Parse a whole string as a quantity or range. Returns None if it is not one."""
    match = QUANTITY_RE.fullmatch(text.strip())
    if not match:
        return None
    return quantity_from_match(match)


def quantity_from_match(match: re.Match[str]) -> Quantity | None:
    low = to_fraction(match["min"])
    high = to_fraction(match["max"]) if match["max"] else None
    if high is not None and high <= low:
        high = None
    if low <= 0:
        return None
    return Quantity(
        fraction_to_decimal(low), fraction_to_decimal(high) if high is not None else None
    )


# ── Formatting ─────────────────────────────────────────────────────────────

_DISPLAY_FRACTIONS: dict[Fraction, str] = {
    Fraction(1, 8): "⅛", Fraction(1, 4): "¼", Fraction(1, 3): "⅓", Fraction(3, 8): "⅜",
    Fraction(1, 2): "½", Fraction(5, 8): "⅝", Fraction(2, 3): "⅔", Fraction(3, 4): "¾",
    Fraction(7, 8): "⅞",
}  # fmt: skip


def format_number(value: Decimal, *, fractions: bool = True) -> str:
    """Human display: 1.5 -> "1½", 0.333 -> "⅓", 2.25 -> "2¼", 12.5 -> "12½", 0.15 -> "0.15"."""
    if fractions:
        whole = int(value)
        remainder = value - whole
        if remainder == 0:
            return str(whole)
        for frac, glyph in _DISPLAY_FRACTIONS.items():
            if abs(remainder - Decimal(frac.numerator) / Decimal(frac.denominator)) < Decimal(
                "0.01"
            ):
                return f"{whole}{glyph}" if whole else glyph
    text = format(value.normalize(), "f")
    return text.rstrip("0").rstrip(".") if "." in text else text


def format_quantity(quantity: Quantity, *, fractions: bool = True) -> str:
    low = format_number(quantity.min, fractions=fractions)
    if quantity.max is None:
        return low
    return f"{low}–{format_number(quantity.max, fractions=fractions)}"
