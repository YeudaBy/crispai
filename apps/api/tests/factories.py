"""Minimal async factories for arranging test data."""

from decimal import Decimal
from itertools import count
from typing import Any

from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.recipes.models import (
    IngredientSection,
    Recipe,
    RecipeIngredient,
    RecipeStep,
    StepSection,
    StepTimer,
)
from app.modules.users.models import Role, User

_seq = count(1)


async def make_user(db: AsyncSession, **overrides: Any) -> User:
    n = next(_seq)
    values: dict[str, Any] = {
        "email": f"user{n}@example.com",
        "handle": f"user_{n}",
        "display_name": f"User {n}",
        "role": Role.MEMBER,
    }
    values.update(overrides)
    user = User(**values)
    db.add(user)
    await db.flush()
    return user


async def make_recipe(db: AsyncSession, author: User, **overrides: Any) -> Recipe:
    values: dict[str, Any] = {
        "author_id": author.id,
        "title": "Shakshuka",
        "slug": "shakshuka",
        "language": "en",
        "servings_amount": Decimal(4),
    }
    values.update(overrides)
    recipe = Recipe(**values)
    flour = RecipeIngredient(
        position=0, quantity_min=Decimal(2), unit_code="cup", name="flour", raw_text="2 cups flour"
    )
    step = RecipeStep(position=0, text="Bake 25 minutes.")
    step.timers = [StepTimer(position=0, duration_seconds=1500)]
    step.ingredients = [flour]
    recipe.ingredient_sections = [IngredientSection(position=0, items=[flour])]
    recipe.step_sections = [StepSection(position=0, steps=[step])]
    recipe.equipment = []
    recipe.gallery = []
    db.add(recipe)
    await db.flush()
    return recipe
