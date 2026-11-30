"""Turns a free-text ingredient line into structured data.

    "2–3 cups flour, sifted"     -> 2–3 | cup | flour | note "sifted"
    "1 (400 g) can tomatoes"     -> 1 | can | tomatoes | note "400 g"
    "כוס וחצי סוכר"              -> 1.5 | cup | סוכר
    "salt to taste"              -> - | - | salt | note "to taste"

The original line is always kept (`raw_text`). Parsing never fails: when nothing is
recognised the whole line becomes the name with low confidence.
"""

import re
from dataclasses import dataclass, replace
from decimal import Decimal
from fractions import Fraction

from app.modules.recipes.domain.quantities import (
    NUMBER_WORDS,
    QUANTITY_RE,
    Quantity,
    fraction_to_decimal,
    quantity_from_match,
)
from app.modules.recipes.domain.units import Unit, lookup_unit

_BULLET_RE = re.compile(r"^\s*(?:[-*•·▪◦–]|\[\s?[xX ]?\s?\])\s*")
_PAREN_RE = re.compile(r"\s*[(\[]([^)\]]*)[)\]]\s*")
_OPTIONAL_RE = re.compile(
    r"^(?:optional|opt\.?|if desired|לא חובה|אופציונלי|אופציונאלי|רשות)$", re.IGNORECASE
)
_TO_TASTE_RE = re.compile(
    r"\s*\b(?:to taste|as needed|for serving|for garnish)\b"
    r"|\s*(?:לפי הטעם|לפי הצורך|להגשה|לקישוט)\s*",
    re.IGNORECASE,
)
_CONNECTOR_WORDS = frozenset({"of", "של"})
# Hebrew "and a half / and a quarter" after a unit: "כוס וחצי", "2 כפות ורבע".
_HEBREW_ADDENDS: dict[str, Fraction] = {"וחצי": Fraction(1, 2), "ורבע": Fraction(1, 4)}


@dataclass(frozen=True, slots=True)
class ParsedIngredient:
    raw_text: str
    name: str
    quantity: Quantity | None = None
    unit_code: str | None = None
    note: str | None = None
    optional: bool = False
    confidence: float = 0.0


def parse_ingredient_line(line: str) -> ParsedIngredient:
    raw = line.strip()
    text = _BULLET_RE.sub("", raw).strip()
    notes: list[str] = []
    optional = False

    # Parenthetical notes: "(room temperature)", "(optional)", "(400 g)".
    for inner in _PAREN_RE.findall(text):
        inner = inner.strip()
        if _OPTIONAL_RE.match(inner):
            optional = True
        elif inner:
            notes.append(inner)
    text = _PAREN_RE.sub(" ", text).strip()

    # Everything after the first comma is a note: "onion, finely chopped".
    head, _, tail = text.partition(",")
    for part in (p.strip() for p in tail.split(",")):
        if not part:
            continue
        if _OPTIONAL_RE.match(part):
            optional = True
        else:
            notes.append(part)

    # "to taste" style phrases become notes.
    head, taste_notes = _extract_to_taste(head)
    notes.extend(taste_notes)

    quantity, unit, name = _parse_head(head.strip())
    name = re.sub(r"\s{2,}", " ", name).strip(" -–:")

    if not name and notes and quantity is None and unit is None:
        name, notes = notes[0], notes[1:]

    result = ParsedIngredient(
        raw_text=raw,
        name=name or raw,
        quantity=quantity,
        unit_code=unit.code if unit else None,
        note=", ".join(notes) if notes else None,
        optional=optional,
    )
    return replace(result, confidence=_confidence(result, name_found=bool(name)))


def _extract_to_taste(text: str) -> tuple[str, list[str]]:
    found = [m.group(0).strip() for m in _TO_TASTE_RE.finditer(text) if m.group(0).strip()]
    return _TO_TASTE_RE.sub(" ", text).strip(), found


def _parse_head(text: str) -> tuple[Quantity | None, Unit | None, str]:
    quantity: Quantity | None = None
    rest = text

    match = QUANTITY_RE.match(rest)
    if match:
        quantity = quantity_from_match(match)
        rest = rest[match.end() :].lstrip()
    else:
        quantity, rest = _parse_number_word(rest)

    unit, rest = _take_unit(rest)

    # A bare article without a unit is not a quantity ("a few leaves" stays a name).
    tokens = rest.split()
    if unit is not None and tokens and tokens[0] in _HEBREW_ADDENDS:
        addend = fraction_to_decimal(_HEBREW_ADDENDS[tokens[0]])
        base = quantity or Quantity(Decimal(1))
        quantity = Quantity(base.min + addend, base.max + addend if base.max is not None else None)
        tokens = tokens[1:]
    elif unit is not None and quantity is None:
        quantity = Quantity(Decimal(1))  # "כוס סוכר" = one cup

    if tokens and tokens[0].casefold() in _CONNECTOR_WORDS:
        tokens = tokens[1:]
    return quantity, unit, " ".join(tokens)


def _parse_number_word(text: str) -> tuple[Quantity | None, str]:
    tokens = text.split()
    if not tokens:
        return None, text
    word = tokens[0].casefold()
    value = NUMBER_WORDS.get(word)
    if value is None:
        return None, text
    rest = " ".join(tokens[1:])
    # Articles only count as "1" when a unit follows ("a pinch of salt", not "a few").
    if word in {"a", "an"}:
        unit, _ = _take_unit(rest)
        if unit is None:
            return None, text
    # "half a cup" / "half of"
    if word == "half" and len(tokens) > 1 and tokens[1].casefold() in {"a", "an", "of"}:
        rest = " ".join(tokens[2:])
    return Quantity(fraction_to_decimal(value)), rest


def _take_unit(text: str) -> tuple[Unit | None, str]:
    tokens = text.split()
    if not tokens:
        return None, text
    # Two-word units first ("fl oz", "fluid ounces", "אונקיות נוזל").
    if len(tokens) >= 2:
        unit = lookup_unit(f"{tokens[0]} {tokens[1]}")
        if unit is not None:
            return unit, " ".join(tokens[2:])
    unit = lookup_unit(tokens[0])
    if unit is not None and len(tokens) > 1:
        return unit, " ".join(tokens[1:])
    # A lone token that is a unit with no name after it is more likely the name itself
    # ("2 cloves" stays a unit, but a single "T" is not "tablespoon").
    if unit is not None and len(tokens[0]) > 1:
        return unit, ""
    return None, text


def _confidence(parsed: ParsedIngredient, *, name_found: bool) -> float:
    if not name_found:
        return 0.2
    if parsed.quantity is not None and parsed.unit_code is not None:
        return 1.0
    if parsed.quantity is not None:
        return 0.85  # countable item: "3 eggs"
    if parsed.note is not None:
        return 0.7  # "salt, to taste"
    return 0.5


@dataclass(frozen=True, slots=True)
class ParsedSection:
    title: str | None
    items: list[ParsedIngredient]


_HEADER_MAX_LENGTH = 60


def section_header(line: str) -> str | None:
    """A section title line: "# Sauce", "לרוטב:", "For the glaze:". None for ingredient lines."""
    text = line.strip()
    if text.startswith("#"):
        title = text.lstrip("#").strip().rstrip(":").strip()
        return title or None
    if not text.endswith((":", "׃")) or len(text) > _HEADER_MAX_LENGTH:
        return None
    title = text.rstrip(":׃").strip()
    if not title or QUANTITY_RE.match(title) or any(ch.isdigit() for ch in title):
        return None
    return title


def parse_ingredient_sections(text: str) -> list[ParsedSection]:
    """Parse a pasted block into sections; lines before the first header are untitled."""
    sections: list[ParsedSection] = [ParsedSection(None, [])]
    for line in text.splitlines():
        if not line.strip():
            continue
        title = section_header(line)
        if title is not None:
            if not sections[-1].items and sections[-1].title is None:
                sections.pop()  # no untitled lines before the first header
            sections.append(ParsedSection(title, []))
        else:
            sections[-1].items.append(parse_ingredient_line(line))
    return [s for s in sections if s.items or s.title is not None]


def parse_ingredient_lines(text: str) -> list[ParsedIngredient]:
    """Parse a pasted block: one ingredient per non-empty line (section headers are skipped)."""
    return [item for section in parse_ingredient_sections(text) for item in section.items]
