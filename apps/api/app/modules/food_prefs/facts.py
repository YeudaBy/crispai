"""What a recipe's linked ingredients say about who can eat it.

Everything here is worked out from the ingredient catalog: each catalog-linked line adds
its allergens, and its category (meat, poultry, fish, dairy...) decides the diet level and
the kosher class. Lines with no catalog link add nothing, so the result describes the
ingredients we know about, never a promise about the dish.

Stored on `recipes` (allergens, diet_level, kosher_class) so lists can filter in SQL.
Recomputed when a recipe is saved and after every catalog sync.
"""

import uuid
from collections.abc import Iterable
from dataclasses import dataclass
from enum import StrEnum

from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.recipes.models import IngredientSection, Recipe, RecipeIngredient
from app.modules.taxonomy.models import IngredientCatalog


class DietLevel(StrEnum):
    """The strictest diet a recipe fits, from most to least strict."""

    VEGAN = "vegan"
    VEGETARIAN = "vegetarian"
    PESCATARIAN = "pescatarian"
    OMNIVORE = "omnivore"


class KosherClass(StrEnum):
    PARVE = "parve"
    DAIRY = "dairy"
    MEAT = "meat"
    MEAT_AND_DAIRY = "meat_and_dairy"
    NOT_KOSHER = "not_kosher"


# Diet levels a person on each diet can eat.
DIET_ALLOWS: dict[DietLevel, frozenset[DietLevel]] = {
    DietLevel.VEGAN: frozenset({DietLevel.VEGAN}),
    DietLevel.VEGETARIAN: frozenset({DietLevel.VEGAN, DietLevel.VEGETARIAN}),
    DietLevel.PESCATARIAN: frozenset(
        {DietLevel.VEGAN, DietLevel.VEGETARIAN, DietLevel.PESCATARIAN}
    ),
    DietLevel.OMNIVORE: frozenset(DietLevel),
}

MEAT_CATEGORIES = frozenset({"meat", "poultry"})
# Animal products the category doesn't reveal.
NOT_VEGETARIAN_SLUGS = frozenset({"gelatin"})
NOT_VEGAN_SLUGS = frozenset({"honey"})
NOT_KOSHER_SLUGS = frozenset({"pork", "bacon", "ham", "lard"})


@dataclass(frozen=True, slots=True)
class FoodFacts:
    allergens: tuple[str, ...]
    diet_level: DietLevel
    kosher_class: KosherClass


def facts_for(rows: Iterable[tuple[str, str | None, Iterable[str]]]) -> FoodFacts:
    """`rows` = (slug, category, allergens) of each linked catalog ingredient."""
    allergens: set[str] = set()
    meat = not_vegetarian = fish = dairy = animal = not_kosher = False
    for slug, category, codes in rows:
        found = set(codes)
        allergens |= found
        if category in MEAT_CATEGORIES:
            meat = True
        if slug in NOT_VEGETARIAN_SLUGS:
            # Gelatin and the like: not for vegetarians, but not meat for kashrut.
            not_vegetarian = True
        if "shellfish" in found or slug in NOT_KOSHER_SLUGS:
            not_kosher = True
        if category == "fish" or "fish" in found or "shellfish" in found:
            fish = True
        if "dairy" in found:
            dairy = True
        if "egg" in found or slug in NOT_VEGAN_SLUGS or category in {"dairy", "eggs"}:
            animal = True
    if meat or not_vegetarian:
        diet = DietLevel.OMNIVORE
    elif fish:
        diet = DietLevel.PESCATARIAN
    elif dairy or animal:
        diet = DietLevel.VEGETARIAN
    else:
        diet = DietLevel.VEGAN
    if not_kosher:
        kosher = KosherClass.NOT_KOSHER
    elif meat and dairy:
        kosher = KosherClass.MEAT_AND_DAIRY
    elif meat:
        kosher = KosherClass.MEAT
    elif dairy:
        kosher = KosherClass.DAIRY
    else:
        kosher = KosherClass.PARVE
    return FoodFacts(tuple(sorted(allergens)), diet, kosher)


async def recompute_food_facts(
    session: AsyncSession, recipe_ids: Iterable[uuid.UUID] | None = None
) -> int:
    """Refresh the stored facts for these recipes (all when None). Returns how many."""
    query = (
        select(
            IngredientSection.recipe_id,
            IngredientCatalog.slug,
            IngredientCatalog.category,
            IngredientCatalog.allergens,
        )
        .join(RecipeIngredient, RecipeIngredient.section_id == IngredientSection.id)
        .join(IngredientCatalog, IngredientCatalog.id == RecipeIngredient.ingredient_id)
    )
    ids_query = select(Recipe.id)
    if recipe_ids is not None:
        ids = list(recipe_ids)
        if not ids:
            return 0
        query = query.where(IngredientSection.recipe_id.in_(ids))
        ids_query = ids_query.where(Recipe.id.in_(ids))
    by_recipe: dict[uuid.UUID, list[tuple[str, str | None, list[str]]]] = {}
    for recipe_id, slug, category, allergens in await session.execute(query):
        by_recipe.setdefault(recipe_id, []).append((slug, category, list(allergens or [])))
    count = 0
    for (recipe_id,) in await session.execute(ids_query):
        facts = facts_for(by_recipe.get(recipe_id, []))
        await session.execute(
            update(Recipe)
            .where(Recipe.id == recipe_id)
            .values(
                allergens=list(facts.allergens),
                diet_level=facts.diet_level.value,
                kosher_class=facts.kosher_class.value,
            )
            .execution_options(synchronize_session=False)
        )
        count += 1
    return count
