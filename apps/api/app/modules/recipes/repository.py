import uuid

from sqlalchemy import Select, select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.modules.recipes.models import (
    IngredientSection,
    Recipe,
    RecipeRevision,
    RecipeStep,
    StepSection,
)


def aggregate_query() -> Select[Recipe]:
    """A recipe with its whole tree eagerly loaded (relationships are lazy='raise')."""
    return select(Recipe).options(
        selectinload(Recipe.ingredient_sections).selectinload(IngredientSection.items),
        selectinload(Recipe.step_sections)
        .selectinload(StepSection.steps)
        .options(selectinload(RecipeStep.timers), selectinload(RecipeStep.ingredients)),
        selectinload(Recipe.equipment),
        selectinload(Recipe.gallery),
        selectinload(Recipe.categories),
        selectinload(Recipe.tags),
    )


async def load_aggregate(
    session: AsyncSession, recipe_id: uuid.UUID, *, for_update: bool = False
) -> Recipe | None:
    query = aggregate_query().where(Recipe.id == recipe_id, Recipe.deleted_at.is_(None))
    if for_update:
        query = query.with_for_update(of=Recipe)
    return (await session.execute(query)).scalar_one_or_none()


async def next_revision_number(session: AsyncSession, recipe_id: uuid.UUID) -> int:
    latest = await session.scalar(
        select(RecipeRevision.revision_number)
        .where(RecipeRevision.recipe_id == recipe_id)
        .order_by(RecipeRevision.revision_number.desc())
        .limit(1)
    )
    return (latest or 0) + 1
