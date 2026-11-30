"""Canonical measurement units. This registry is the single source of truth: the
`units` table is seeded from it, and the parser and converter read it directly."""

from dataclasses import dataclass, field
from decimal import Decimal
from enum import StrEnum


class Dimension(StrEnum):
    MASS = "mass"
    VOLUME = "volume"
    COUNT = "count"
    OTHER = "other"


class UnitSystem(StrEnum):
    METRIC = "metric"
    IMPERIAL = "imperial"
    BOTH = "both"


class MeasurementSystem(StrEnum):
    """A user's preferred system for display (no `both`)."""

    METRIC = "metric"
    IMPERIAL = "imperial"


@dataclass(frozen=True, slots=True)
class Unit:
    code: str
    dimension: Dimension
    system: UnitSystem
    # Amount of the dimension's base unit (grams for mass, millilitres for volume).
    to_base: Decimal | None
    names: dict[str, tuple[str, str]]  # locale -> (singular, plural)
    aliases: tuple[str, ...] = field(default=())

    @property
    def convertible(self) -> bool:
        return self.to_base is not None and self.dimension in (Dimension.MASS, Dimension.VOLUME)


def _u(
    code: str,
    dimension: Dimension,
    system: UnitSystem,
    to_base: str | None,
    en: tuple[str, str],
    he: tuple[str, str],
    aliases: tuple[str, ...] = (),
) -> Unit:
    return Unit(
        code=code,
        dimension=dimension,
        system=system,
        to_base=Decimal(to_base) if to_base is not None else None,
        names={"en": en, "he": he},
        aliases=aliases,
    )


M, V, C, OTH = Dimension.MASS, Dimension.VOLUME, Dimension.COUNT, Dimension.OTHER
MET, IMP, BOTH = UnitSystem.METRIC, UnitSystem.IMPERIAL, UnitSystem.BOTH

UNITS: tuple[Unit, ...] = (
    # ── mass ──
    _u("mg", M, MET, "0.001", ("mg", "mg"), ('מ"ג', 'מ"ג'), ("milligram", "milligrams", "מיליגרם")),
    _u(
        "g",
        M,
        MET,
        "1",
        ("g", "g"),
        ("גרם", "גרם"),
        ("gr", "gram", "grams", "gramme", "grammes", "ג'", "ג", "גר'", "גר", "גרמים"),
    ),
    _u(
        "kg",
        M,
        MET,
        "1000",
        ("kg", "kg"),
        ('ק"ג', 'ק"ג'),
        ("kilo", "kilos", "kilogram", "kilograms", "קג", "קילו", "קילוגרם"),
    ),
    _u("oz", M, IMP, "28.349523125", ("oz", "oz"), ("אונקיה", "אונקיות"), ("ounce", "ounces")),
    _u(
        "lb",
        M,
        IMP,
        "453.59237",
        ("lb", "lb"),
        ("ליברה", "ליברות"),
        ("lbs", "pound", "pounds", "פאונד"),
    ),
    # ── volume ──
    _u(
        "ml",
        V,
        MET,
        "1",
        ("ml", "ml"),
        ('מ"ל', 'מ"ל'),
        ("millilitre", "millilitres", "milliliter", "milliliters", "מל", "מיליליטר"),
    ),
    _u(
        "l",
        V,
        MET,
        "1000",
        ("l", "l"),
        ("ליטר", "ליטרים"),
        ("liter", "liters", "litre", "litres", "ltr"),
    ),
    _u(
        "tsp",
        V,
        BOTH,
        "5",
        ("tsp", "tsp"),
        ("כפית", "כפיות"),
        ("teaspoon", "teaspoons", "tsps", "t", "כפ'"),
    ),
    _u(
        "tbsp",
        V,
        BOTH,
        "15",
        ("tbsp", "tbsp"),
        ("כף", "כפות"),
        ("tablespoon", "tablespoons", "tbsps", "tbs", "tbl", "T"),
    ),
    _u("cup", V, BOTH, "240", ("cup", "cups"), ("כוס", "כוסות"), ("c", "cups")),
    _u(
        "fl_oz",
        V,
        IMP,
        "29.5735295625",
        ("fl oz", "fl oz"),
        ("אונקיית נוזל", "אונקיות נוזל"),
        ("fl. oz", "fluid ounce", "fluid ounces", "floz"),
    ),
    _u("pint", V, IMP, "473.176473", ("pint", "pints"), ("פיינט", "פיינטים"), ("pt",)),
    _u("quart", V, IMP, "946.352946", ("quart", "quarts"), ("קווארט", "קווארטים"), ("qt",)),
    _u("gallon", V, IMP, "3785.411784", ("gallon", "gallons"), ("גלון", "גלונים"), ("gal",)),
    # ── count / other (not convertible) ──
    _u("piece", C, BOTH, None, ("piece", "pieces"), ("יחידה", "יחידות"), ("pc", "pcs", "יח'")),
    _u("clove", C, BOTH, None, ("clove", "cloves"), ("שן", "שיניים"), ()),
    _u("slice", C, BOTH, None, ("slice", "slices"), ("פרוסה", "פרוסות"), ()),
    _u("can", C, BOTH, None, ("can", "cans"), ("פחית", "פחיות"), ("tin", "tins", "קופסה", "קופסת")),
    _u(
        "package",
        C,
        BOTH,
        None,
        ("package", "packages"),
        ("חבילה", "חבילות"),
        ("pack", "packs", "pkg", "packet", "packets", "שקית", "שקיות"),
    ),
    _u("bunch", C, BOTH, None, ("bunch", "bunches"), ("צרור", "צרורות"), ("אגודה", "אגודות")),
    _u("pinch", OTH, BOTH, None, ("pinch", "pinches"), ("קורט", "קורטים"), ("קמצוץ",)),
    _u("dash", OTH, BOTH, None, ("dash", "dashes"), ("מעט", "מעט"), ("splash",)),
    _u("handful", OTH, BOTH, None, ("handful", "handfuls"), ("חופן", "חופנים"), ()),
)

UNITS_BY_CODE: dict[str, Unit] = {unit.code: unit for unit in UNITS}


def _alias_index() -> dict[str, Unit]:
    index: dict[str, Unit] = {}
    for unit in UNITS:
        candidates = {unit.code, *unit.aliases}
        for singular, plural in unit.names.values():
            candidates.update((singular, plural))
        for alias in candidates:
            # Single-letter "t" / "T" and "c" are case-sensitive cookbook abbreviations.
            key = alias if len(alias) == 1 else alias.casefold()
            index.setdefault(key, unit)
    # Case-sensitive overrides: "T" is tablespoon, "t" is teaspoon.
    index["T"] = UNITS_BY_CODE["tbsp"]
    index["t"] = UNITS_BY_CODE["tsp"]
    return index


ALIASES: dict[str, Unit] = _alias_index()


def lookup_unit(token: str) -> Unit | None:
    """Find a unit by any alias. A trailing '.' (e.g. "tbsp.") is ignored."""
    stripped = token.strip()
    if stripped.endswith(".") and len(stripped) > 1:
        stripped = stripped[:-1]
    if not stripped:
        return None
    if len(stripped) == 1:
        return ALIASES.get(stripped)
    return ALIASES.get(stripped.casefold())
