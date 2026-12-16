"""Idempotent upsert of reference data that the code depends on.

Run after every migration (`python -m app.cli sync-reference-data`). Staff may edit
names and add rows in the admin console; this only inserts missing rows and refreshes
the fields that code relies on (unit factors/aliases), never deletes.
"""

from dataclasses import dataclass

from sqlalchemy import func, select
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.food_prefs.facts import recompute_food_facts
from app.modules.ingredients.sync import sync_ingredient_catalog
from app.modules.recipes.domain.units import UNITS
from app.modules.taxonomy.models import Category, Cuisine, DietaryFlag, UnitRow

DIETARY_FLAGS: tuple[tuple[str, str, str], ...] = (
    ("vegetarian", "Vegetarian", "צמחוני"),
    ("vegan", "Vegan", "טבעוני"),
    ("gluten_free", "Gluten-free", "ללא גלוטן"),
    ("dairy_free", "Dairy-free", "ללא חלב"),
    ("nut_free", "Nut-free", "ללא אגוזים"),
    ("egg_free", "Egg-free", "ללא ביצים"),
    ("low_carb", "Low-carb", "דל פחמימות"),
    ("kosher_meat", "Kosher (meat)", "כשר בשרי"),
    ("kosher_dairy", "Kosher (dairy)", "כשר חלבי"),
    ("parve", "Parve", "פרווה"),
)

CATEGORIES: tuple[tuple[str, str, str], ...] = (
    ("breakfast", "Breakfast", "ארוחת בוקר"),
    ("main", "Main dishes", "מנות עיקריות"),
    ("soup", "Soups", "מרקים"),
    ("salad", "Salads", "סלטים"),
    ("side", "Side dishes", "תוספות"),
    ("baking", "Baking & bread", "מאפים ולחמים"),
    ("dessert", "Desserts", "קינוחים"),
    ("snack", "Snacks", "נשנושים"),
    ("drink", "Drinks", "משקאות"),
    ("sauce", "Sauces & spreads", "רטבים וממרחים"),
)

CUISINES: tuple[tuple[str, str, str], ...] = (
    ("israeli", "Israeli", "ישראלי"),
    ("middle_eastern", "Middle Eastern", "מזרח תיכוני"),
    ("mediterranean", "Mediterranean", "ים תיכוני"),
    ("north_african", "North African", "צפון אפריקאי"),
    ("ashkenazi", "Ashkenazi", "אשכנזי"),
    ("italian", "Italian", "איטלקי"),
    ("french", "French", "צרפתי"),
    ("asian", "Asian", "אסייתי"),
    ("indian", "Indian", "הודי"),
    ("mexican", "Mexican", "מקסיקני"),
    ("american", "American", "אמריקאי"),
)


@dataclass(frozen=True, slots=True)
class SyncResult:
    units: int
    dietary_flags: int
    categories: int
    cuisines: int
    ingredients: int
    lines_linked: int
    recipes_checked: int = 0


async def sync_reference_data(session: AsyncSession) -> SyncResult:
    for unit in UNITS:
        values = {
            "code": unit.code,
            "names": {
                loc: {"one": one, "other": other} for loc, (one, other) in unit.names.items()
            },
            "aliases": list(unit.aliases),
            "dimension": unit.dimension,
            "system": unit.system,
            "to_base_factor": unit.to_base,
        }
        stmt = insert(UnitRow).values(**values)
        await session.execute(
            stmt.on_conflict_do_update(
                index_elements=[UnitRow.code],
                set_={
                    "aliases": stmt.excluded.aliases,
                    "dimension": stmt.excluded.dimension,
                    "system": stmt.excluded.system,
                    "to_base_factor": stmt.excluded.to_base_factor,
                },
            )
        )

    for position, (code, en, he) in enumerate(DIETARY_FLAGS):
        await session.execute(
            insert(DietaryFlag)
            .values(code=code, names={"en": en, "he": he}, position=position)
            .on_conflict_do_nothing(index_elements=[DietaryFlag.code])
        )
    for position, (slug, en, he) in enumerate(CATEGORIES):
        await session.execute(
            insert(Category)
            .values(slug=slug, names={"en": en, "he": he}, position=position)
            .on_conflict_do_nothing(index_elements=[Category.slug])
        )
    for slug, en, he in CUISINES:
        await session.execute(
            insert(Cuisine)
            .values(slug=slug, names={"en": en, "he": he})
            .on_conflict_do_nothing(index_elements=[Cuisine.slug])
        )

    async def count(model: type[UnitRow | DietaryFlag | Category | Cuisine]) -> int:
        return (await session.execute(select(func.count()).select_from(model))).scalar_one()

    catalog = await sync_ingredient_catalog(session)
    # The catalog may have changed what an ingredient contains, so work the facts out again.
    recipes_checked = await recompute_food_facts(session)
    return SyncResult(
        units=await count(UnitRow),
        dietary_flags=await count(DietaryFlag),
        categories=await count(Category),
        cuisines=await count(Cuisine),
        ingredients=catalog.ingredients,
        lines_linked=catalog.lines_linked,
        recipes_checked=recipes_checked,
    )
