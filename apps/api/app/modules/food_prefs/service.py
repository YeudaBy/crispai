"""Reading and saving a person's food preferences, and what they mean for recipe lists."""

import uuid
from typing import Any

from sqlalchemy import Boolean, String, and_, cast, delete, not_, or_
from sqlalchemy.dialects.postgresql import ARRAY, insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.clock import now
from app.core.errors import FieldError, ValidationFailedError
from app.modules.food_prefs.facts import DIET_ALLOWS, DietLevel, KosherClass
from app.modules.food_prefs.models import UserFoodPreferences
from app.modules.food_prefs.schemas import FoodPreferences, FoodPreferencesIn
from app.modules.ingredients.catalog import ALLERGENS
from app.modules.recipes.models import Recipe

SENSITIVITIES = frozenset({"fava"})


def to_out(row: UserFoodPreferences | None) -> FoodPreferences:
    if row is None:
        return FoodPreferences(
            diet="omnivore", kosher="none", allergens=[], hide_unsuitable=False, asked_at=None
        )
    return FoodPreferences.model_validate(
        {
            "diet": row.diet,
            "kosher": row.kosher,
            "allergens": list(row.allergens),
            "hide_unsuitable": row.hide_unsuitable,
            "asked_at": row.asked_at,
        }
    )


async def load(session: AsyncSession, user_id: uuid.UUID) -> UserFoodPreferences | None:
    return await session.get(UserFoodPreferences, user_id)


def clean_allergens(codes: list[str], kosher: str) -> list[str]:
    errors = [
        FieldError(loc=["allergens", i], code="unknown_allergen", message="Unknown allergen.")
        for i, code in enumerate(codes)
        if code not in ALLERGENS
    ]
    if errors:
        raise ValidationFailedError("Unknown allergen code.", errors=errors)
    wanted = set(codes)
    if kosher != "none":
        # A kosher kitchen has no shellfish, so the question isn't asked (Yeuda, Dec 16).
        wanted.discard("shellfish")
    return [code for code in ALLERGENS if code in wanted]


async def _upsert(session: AsyncSession, user_id: uuid.UUID, values: dict[str, Any]) -> None:
    stmt = insert(UserFoodPreferences).values(user_id=user_id, **values)
    await session.execute(
        stmt.on_conflict_do_update(
            index_elements=[UserFoodPreferences.user_id], set_={**values, "updated_at": now()}
        )
    )


async def save(
    session: AsyncSession, user_id: uuid.UUID, data: FoodPreferencesIn
) -> FoodPreferences:
    allergens = clean_allergens(data.allergens, data.kosher)
    async with session.begin():
        await _upsert(
            session,
            user_id,
            {
                "diet": data.diet,
                "kosher": data.kosher,
                "allergens": allergens,
                "hide_unsuitable": data.hide_unsuitable,
                "asked_at": now(),
            },
        )
    session.expire_all()
    return to_out(await load(session, user_id))


async def mark_asked(session: AsyncSession, user_id: uuid.UUID) -> FoodPreferences:
    """Skipped or dismissed: remember that we asked, change nothing else."""
    async with session.begin():
        row = await load(session, user_id)
        if row is None:
            session.add(UserFoodPreferences(user_id=user_id, asked_at=now()))
        elif row.asked_at is None:
            row.asked_at = now()
    session.expire_all()
    return to_out(await load(session, user_id))


async def clear(session: AsyncSession, user_id: uuid.UUID) -> None:
    async with session.begin():
        await session.execute(
            delete(UserFoodPreferences).where(UserFoodPreferences.user_id == user_id)
        )


def suitable_filter(prefs: UserFoodPreferences) -> Any | None:
    """A WHERE clause that keeps only recipes that fit, or None when nothing is excluded.

    Recipes whose facts were never worked out (NULL) are kept: no data is not a conflict.
    """
    conditions: list[Any] = []
    diet = DietLevel(prefs.diet)
    if diet is not DietLevel.OMNIVORE:
        allowed = sorted(level.value for level in DIET_ALLOWS[diet])
        conditions.append(or_(Recipe.diet_level.is_(None), Recipe.diet_level.in_(allowed)))
    excluded: list[str] = []
    if prefs.kosher in ("kosher", "kosher_separate"):
        excluded.append(KosherClass.NOT_KOSHER.value)
    if prefs.kosher == "kosher_separate":
        excluded.append(KosherClass.MEAT_AND_DAIRY.value)
    if excluded:
        conditions.append(or_(Recipe.kosher_class.is_(None), Recipe.kosher_class.not_in(excluded)))
    if prefs.allergens:
        wanted = cast(list(prefs.allergens), ARRAY(String(32)))
        conditions.append(not_(Recipe.allergens.op("&&", return_type=Boolean)(wanted)))
    return and_(*conditions) if conditions else None
