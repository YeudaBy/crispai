import pytest
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.core.config import Environment, Settings
from app.modules.recipes.models import Recipe, RecipeStatus, RecipeStep, StepTimer
from app.seed.recipes import RECIPES
from app.seed.seed import seed


async def test_seed_creates_published_recipes_and_is_idempotent(
    settings: Settings, test_sessionmaker: async_sessionmaker[AsyncSession], db: AsyncSession
) -> None:
    first = await seed(test_sessionmaker, settings)
    assert first.users_created == 3
    assert first.recipes_created == len(RECIPES)
    second = await seed(test_sessionmaker, settings)
    assert (second.users_created, second.recipes_created) == (0, 0)

    statuses = (await db.execute(select(Recipe.status))).scalars().all()
    assert statuses == [RecipeStatus.PUBLISHED] * len(RECIPES)
    timers = await db.scalar(select(func.count()).select_from(StepTimer))
    steps = await db.scalar(select(func.count()).select_from(RecipeStep))
    assert steps
    assert timers
    assert timers >= steps // 2  # the timer detector found most durations


async def test_seed_refuses_production(
    settings: Settings, test_sessionmaker: async_sessionmaker[AsyncSession]
) -> None:
    with pytest.raises(RuntimeError, match="only allowed"):
        await seed(
            test_sessionmaker, settings.model_copy(update={"app_env": Environment.PRODUCTION})
        )
