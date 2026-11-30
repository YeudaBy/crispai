import pytest
from sqlalchemy import func, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.recipes.models import RecipeIngredient, StepTimer, step_ingredient_refs
from tests.factories import make_recipe, make_user


async def test_user_email_and_handle_are_case_insensitive_unique(db: AsyncSession) -> None:
    await make_user(db, email="Cook@Example.com", handle="cook")
    with pytest.raises(IntegrityError):
        async with db.begin_nested():
            await make_user(db, email="cook@example.com", handle="cook2")
    with pytest.raises(IntegrityError):
        async with db.begin_nested():
            await make_user(db, email="other@example.com", handle="COOK")


@pytest.mark.parametrize("handle", ["ab", "has space", "UPPER", "x" * 31, "dash-ed"])
async def test_handle_format_is_enforced_by_the_database(db: AsyncSession, handle: str) -> None:
    with pytest.raises(IntegrityError):
        async with db.begin_nested():
            await make_user(db, handle=handle)


async def test_deleting_a_recipe_cascades_to_its_children(db: AsyncSession) -> None:
    author = await make_user(db)
    recipe = await make_recipe(db, author)
    await db.delete(recipe)
    await db.flush()
    for table in (RecipeIngredient, StepTimer):
        assert (await db.execute(select(func.count()).select_from(table))).scalar_one() == 0
    refs = await db.execute(select(func.count()).select_from(step_ingredient_refs))
    assert refs.scalar_one() == 0


async def test_ingredient_range_must_be_increasing(db: AsyncSession) -> None:
    author = await make_user(db)
    recipe = await make_recipe(db, author)
    item = (await db.execute(select(RecipeIngredient))).scalars().first()
    assert item is not None
    item.quantity_max = item.quantity_min
    with pytest.raises(IntegrityError):
        async with db.begin_nested():
            await db.flush()
    del recipe
