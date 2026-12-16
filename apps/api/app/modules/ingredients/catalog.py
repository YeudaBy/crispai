"""The ingredient catalog that ships with the code.

`catalog.csv` is our own list: names, plurals, aliases, a category, a usual unit and
allergens. `off_id` is only a reference to the matching Open Food Facts taxonomy entry,
kept for later (more languages, nutrition); none of their text is copied here.

Lists inside a field are separated with `|`. The file is read once per process.
"""

import csv
from dataclasses import dataclass
from decimal import Decimal
from functools import cache
from pathlib import Path

CATALOG_FILE = Path(__file__).with_name("catalog.csv")

# Category code → (English, Hebrew), in the order a picker shows them.
CATEGORIES: dict[str, tuple[str, str]] = {
    "vegetables": ("Vegetables", "ירקות"),
    "fruits": ("Fruits", "פירות"),
    "herbs": ("Fresh herbs", "עשבי תיבול"),
    "spices": ("Spices", "תבלינים"),
    "dairy": ("Dairy", "מוצרי חלב"),
    "eggs": ("Eggs", "ביצים"),
    "meat": ("Meat", "בשר"),
    "poultry": ("Poultry", "עוף"),
    "fish": ("Fish & seafood", "דגים ופירות ים"),
    "grains": ("Grains, flour & pasta", "דגנים, קמח ופסטה"),
    "legumes": ("Legumes", "קטניות"),
    "nuts_seeds": ("Nuts & seeds", "אגוזים וזרעים"),
    "oils": ("Oils & fats", "שמנים"),
    "baking": ("Baking", "אפייה"),
    "sweeteners": ("Sugar & sweeteners", "סוכר וממתיקים"),
    "condiments": ("Sauces & spreads", "רטבים וממרחים"),
    "canned": ("Canned & jarred", "שימורים"),
    "drinks": ("Drinks", "משקאות"),
}

# Allergen code → (English, Hebrew).
ALLERGENS: dict[str, tuple[str, str]] = {
    "gluten": ("Gluten", "גלוטן"),
    "dairy": ("Milk", "חלב"),
    "egg": ("Eggs", "ביצים"),
    "peanuts": ("Peanuts", "בוטנים"),
    "tree_nuts": ("Tree nuts", "אגוזים"),
    "sesame": ("Sesame", "שומשום"),
    "soy": ("Soy", "סויה"),
    "fish": ("Fish", "דגים"),
    "shellfish": ("Shellfish", "רכיכות וסרטנים"),
    "mustard": ("Mustard", "חרדל"),
    "celery": ("Celery", "סלרי"),
    "sulphites": ("Sulphites", "סולפיטים"),
    "lupin": ("Lupin", "תורמוס"),
    # Not a labelled allergen, but people with favism need to avoid it.
    "fava": ("Fava beans (favism)", "פול (פביזם)"),
}


@dataclass(frozen=True, slots=True)
class CatalogEntry:
    slug: str
    parent: str | None
    category: str
    names: dict[str, str]
    plurals: dict[str, str]
    aliases: tuple[str, ...]
    unit: str | None
    density: Decimal | None
    allergens: tuple[str, ...]
    off_id: str | None


def _split(value: str) -> tuple[str, ...]:
    return tuple(part.strip() for part in value.split("|") if part.strip())


@cache
def load_catalog() -> tuple[CatalogEntry, ...]:
    with CATALOG_FILE.open(encoding="utf-8", newline="") as fh:
        rows = list(csv.DictReader(fh))
    entries: list[CatalogEntry] = []
    for row in rows:
        names = {loc: row[loc].strip() for loc in ("he", "en") if row[loc].strip()}
        plurals = {
            loc: row[f"{loc}_plural"].strip()
            for loc in ("he", "en")
            if row[f"{loc}_plural"].strip()
        }
        entries.append(
            CatalogEntry(
                slug=row["slug"].strip(),
                parent=row["parent"].strip() or None,
                category=row["category"].strip(),
                names=names,
                plurals=plurals,
                aliases=(*_split(row["he_aliases"]), *_split(row["en_aliases"])),
                unit=row["unit"].strip() or None,
                density=Decimal(row["density"]) if row["density"].strip() else None,
                allergens=_split(row["allergens"]),
                off_id=row["off_id"].strip() or None,
            )
        )
    return tuple(entries)
