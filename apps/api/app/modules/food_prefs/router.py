from typing import Annotated, Literal

from fastapi import APIRouter, Query, Response, status

from app.core.auth_deps import AuthUser, Public
from app.core.errors import problem_responses
from app.db.session import SessionDep
from app.modules.food_prefs import service
from app.modules.food_prefs.schemas import AllergenInfo, FoodPreferences, FoodPreferencesIn
from app.modules.ingredients.catalog import ALLERGENS

router = APIRouter(prefix="/me/food-preferences", tags=["me"])
allergens_router = APIRouter(tags=["taxonomy"], dependencies=[Public])

PRIVATE = "private, no-store"


@router.get(
    "",
    operation_id="food_preferences_get",
    summary="Get what I don't eat",
    response_model=FoodPreferences,
    responses=problem_responses(401),
)
async def get_preferences(
    user: AuthUser, session: SessionDep, response: Response
) -> FoodPreferences:
    response.headers["Cache-Control"] = PRIVATE
    return service.to_out(await service.load(session, user.id))


@router.put(
    "",
    operation_id="food_preferences_put",
    summary="Save what I don't eat",
    description="Replaces all of it. Also records that the question was answered.",
    response_model=FoodPreferences,
    responses=problem_responses(401, 422),
)
async def put_preferences(
    body: FoodPreferencesIn, user: AuthUser, session: SessionDep, response: Response
) -> FoodPreferences:
    response.headers["Cache-Control"] = PRIVATE
    return await service.save(session, user.id, body)


@router.post(
    "/asked",
    operation_id="food_preferences_mark_asked",
    summary="Record that I skipped the question",
    description="Used by the sign-up step's skip and the home card's dismiss. Saves nothing else.",
    response_model=FoodPreferences,
    responses=problem_responses(401),
)
async def mark_asked(user: AuthUser, session: SessionDep, response: Response) -> FoodPreferences:
    response.headers["Cache-Control"] = PRIVATE
    return await service.mark_asked(session, user.id)


@router.delete(
    "",
    operation_id="food_preferences_delete",
    summary="Delete everything I said I don't eat",
    status_code=status.HTTP_204_NO_CONTENT,
    responses=problem_responses(401),
)
async def delete_preferences(user: AuthUser, session: SessionDep) -> None:
    await service.clear(session, user.id)


@allergens_router.get(
    "/allergens",
    operation_id="taxonomy_allergens",
    summary="Allergens and sensitivities people can mark",
    response_model=list[AllergenInfo],
)
async def list_allergens(
    response: Response,
    locale: Annotated[Literal["en", "he"], Query(description="Language for names.")] = "he",
) -> list[AllergenInfo]:
    response.headers["Cache-Control"] = "public, max-age=300"
    return [
        AllergenInfo(
            code=code,
            name=he if locale == "he" else en,
            kind="sensitivity" if code in service.SENSITIVITIES else "allergen",
        )
        for code, (en, he) in ALLERGENS.items()
    ]
