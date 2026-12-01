import uuid
from dataclasses import dataclass

from sqlalchemy import delete, func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.auth_deps import CurrentUser
from app.core.errors import ConflictError, NotFoundError
from app.modules.recipes.models import Recipe
from app.modules.recipes.service import can_view
from app.modules.shopping.models import ShoppingItem
from app.modules.shopping.schemas import ShoppingItemOut, ShoppingItemsIn, ShoppingItemUpdate

MAX_ITEMS = 500


def _out(item: ShoppingItem) -> ShoppingItemOut:
    return ShoppingItemOut(
        id=item.id,
        text=item.text,
        recipe_id=item.recipe_id,
        recipe_title=item.recipe_title,
        checked=item.checked,
        created_at=item.created_at,
    )


@dataclass
class ShoppingService:
    session: AsyncSession

    async def items(self, viewer: CurrentUser) -> list[ShoppingItemOut]:
        async with self.session.begin():
            rows = (
                await self.session.execute(
                    select(ShoppingItem)
                    .where(ShoppingItem.user_id == viewer.id)
                    .order_by(ShoppingItem.checked, ShoppingItem.created_at, ShoppingItem.id)
                )
            ).scalars()
            return [_out(r) for r in rows]

    async def add(self, viewer: CurrentUser, data: ShoppingItemsIn) -> list[ShoppingItemOut]:
        async with self.session.begin():
            count = await self.session.scalar(
                select(func.count())
                .select_from(ShoppingItem)
                .where(ShoppingItem.user_id == viewer.id)
            )
            if (count or 0) + len(data.items) > MAX_ITEMS:
                raise ConflictError("The shopping list is full.", code="shopping_list_full")
            titles: dict[uuid.UUID, str | None] = {}
            for wanted in {i.recipe_id for i in data.items if i.recipe_id}:
                recipe = await self.session.get(Recipe, wanted)
                # An unknown or hidden recipe just isn't linked; the item is still added.
                titles[wanted] = (
                    recipe.title
                    if recipe is not None and recipe.deleted_at is None and can_view(recipe, viewer)
                    else None
                )
            # Skip lines already on the list (not yet bought) for the same recipe.
            existing = {
                (r.text, r.recipe_id)
                for r in (
                    await self.session.execute(
                        select(ShoppingItem).where(
                            ShoppingItem.user_id == viewer.id, ShoppingItem.checked.is_(False)
                        )
                    )
                ).scalars()
            }
            added: list[ShoppingItem] = []
            for i in data.items:
                recipe_id = i.recipe_id if i.recipe_id and titles.get(i.recipe_id) else None
                if (i.text, recipe_id) in existing:
                    continue
                existing.add((i.text, recipe_id))
                item = ShoppingItem(
                    user_id=viewer.id,
                    text=i.text,
                    recipe_id=recipe_id,
                    recipe_title=titles.get(recipe_id) if recipe_id else None,
                )
                self.session.add(item)
                added.append(item)
            await self.session.flush()
            for item in added:
                await self.session.refresh(item, ["created_at", "checked"])
            return [_out(i) for i in added]

    async def _own(self, viewer: CurrentUser, item_id: uuid.UUID) -> ShoppingItem:
        item = await self.session.get(ShoppingItem, item_id)
        if item is None or item.user_id != viewer.id:
            raise NotFoundError("Item not found.")
        return item

    async def update(
        self, viewer: CurrentUser, item_id: uuid.UUID, data: ShoppingItemUpdate
    ) -> ShoppingItemOut:
        async with self.session.begin():
            item = await self._own(viewer, item_id)
            if data.checked is not None:
                item.checked = data.checked
            if data.text is not None:
                item.text = data.text
            await self.session.flush()
            return _out(item)

    async def delete(self, viewer: CurrentUser, item_id: uuid.UUID) -> None:
        async with self.session.begin():
            await self.session.delete(await self._own(viewer, item_id))

    async def clear(self, viewer: CurrentUser, *, only_checked: bool) -> None:
        async with self.session.begin():
            query = delete(ShoppingItem).where(ShoppingItem.user_id == viewer.id)
            if only_checked:
                query = query.where(ShoppingItem.checked.is_(True))
            await self.session.execute(query)
