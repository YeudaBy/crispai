import uuid
from typing import Annotated

from fastapi import APIRouter, Depends, status

from app.core.auth_deps import AuthUser
from app.core.errors import problem_responses
from app.core.rate_limit import Limit, rate_limit
from app.db.session import SessionDep
from app.modules.shopping.schemas import (
    ShoppingItemOut,
    ShoppingItemsIn,
    ShoppingItemUpdate,
)
from app.modules.shopping.service import ShoppingService

router = APIRouter(prefix="/shopping-list", tags=["shopping"])
WriteLimit = Depends(rate_limit(Limit("shopping_writes", 120, 60)))


def get_service(session: SessionDep) -> ShoppingService:
    return ShoppingService(session=session)


Service = Annotated[ShoppingService, Depends(get_service)]


@router.get(
    "",
    operation_id="shopping_list",
    summary="My shopping list (unchecked first)",
    response_model=list[ShoppingItemOut],
    responses=problem_responses(401),
)
async def list_items(user: AuthUser, service: Service) -> list[ShoppingItemOut]:
    return await service.items(user)


@router.post(
    "/items",
    operation_id="shopping_add",
    summary="Add items (e.g. ingredients from a recipe)",
    description="Lines already on the list for the same recipe are skipped.",
    status_code=status.HTTP_201_CREATED,
    response_model=list[ShoppingItemOut],
    responses=problem_responses(401, 409, 422, 429),
    dependencies=[WriteLimit],
)
async def add_items(
    body: ShoppingItemsIn, user: AuthUser, service: Service
) -> list[ShoppingItemOut]:
    return await service.add(user, body)


@router.patch(
    "/items/{item_id}",
    operation_id="shopping_update",
    summary="Tick or rename an item",
    response_model=ShoppingItemOut,
    responses=problem_responses(401, 404, 422, 429),
    dependencies=[WriteLimit],
)
async def update_item(
    item_id: uuid.UUID, body: ShoppingItemUpdate, user: AuthUser, service: Service
) -> ShoppingItemOut:
    return await service.update(user, item_id, body)


@router.delete(
    "/items/{item_id}",
    operation_id="shopping_delete",
    summary="Remove an item",
    status_code=status.HTTP_204_NO_CONTENT,
    responses=problem_responses(401, 404, 429),
    dependencies=[WriteLimit],
)
async def delete_item(item_id: uuid.UUID, user: AuthUser, service: Service) -> None:
    await service.delete(user, item_id)


@router.delete(
    "",
    operation_id="shopping_clear",
    summary="Clear the list (or only the ticked items)",
    status_code=status.HTTP_204_NO_CONTENT,
    responses=problem_responses(401, 429),
    dependencies=[WriteLimit],
)
async def clear(user: AuthUser, service: Service, checked_only: bool = True) -> None:
    await service.clear(user, only_checked=checked_only)
