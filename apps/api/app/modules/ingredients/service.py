"""Read side of the ingredient catalog: a cached, in-memory copy for matching and display.

The catalog is small (hundreds of rows) and changes only on deploy, so each process keeps
a snapshot for `SNAPSHOT_SECONDS` instead of asking the database on every recipe view.
"""

import hashlib
import re
import time
import uuid
from collections.abc import Iterable
from dataclasses import dataclass, field
from functools import cache
from pathlib import Path

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings
from app.modules.ingredients.catalog import CATEGORIES
from app.modules.ingredients.domain.matcher import IndexItem, IngredientIndex, Match
from app.modules.ingredients.schemas import IngredientRef
from app.modules.taxonomy.models import IngredientCatalog

SNAPSHOT_SECONDS = 300.0
# A line gets a catalog link without the author picking one when the match is at least this sure.
AUTO_LINK_MIN = 0.6
IMAGES_DIR = Path(__file__).with_name("images")
IMAGE_NAME = re.compile(r"^[a-z0-9_-]{1,100}$")
_HEBREW = re.compile(r"[֐-׿]")


@dataclass(frozen=True, slots=True)
class CatalogItem:
    id: uuid.UUID
    slug: str
    names: dict[str, str]
    plural_names: dict[str, str]
    aliases: tuple[str, ...]
    parent_id: uuid.UUID | None
    category: str | None
    allergens: tuple[str, ...]
    default_unit_code: str | None


@dataclass(frozen=True, slots=True)
class CatalogSnapshot:
    items: dict[uuid.UUID, CatalogItem]
    by_slug: dict[str, CatalogItem]
    index: IngredientIndex[uuid.UUID]
    children: dict[uuid.UUID, list[CatalogItem]] = field(default_factory=dict)

    def match(self, name: str) -> tuple[CatalogItem, Match[uuid.UUID]] | None:
        found = self.index.match(name)
        if found is None or found.key not in self.items:
            return None
        return self.items[found.key], found


_cached: tuple[float, CatalogSnapshot] | None = None


def invalidate_catalog() -> None:
    global _cached
    _cached = None


async def catalog_snapshot(session: AsyncSession) -> CatalogSnapshot:
    global _cached
    now = time.monotonic()
    if _cached is not None and now - _cached[0] < SNAPSHOT_SECONDS:
        return _cached[1]
    rows = (
        await session.execute(select(IngredientCatalog).where(IngredientCatalog.status == "active"))
    ).scalars()
    snapshot = build_snapshot(to_item(r) for r in rows)
    _cached = (now, snapshot)
    return snapshot


def to_item(row: IngredientCatalog) -> CatalogItem:
    return CatalogItem(
        id=row.id,
        slug=row.slug,
        names=dict(row.names),
        plural_names=dict(row.plural_names or {}),
        aliases=tuple(row.aliases or ()),
        parent_id=row.parent_id,
        category=row.category,
        allergens=tuple(row.allergens or ()),
        default_unit_code=row.default_unit_code,
    )


async def own_suggestions(
    session: AsyncSession, user_id: uuid.UUID
) -> dict[uuid.UUID, CatalogItem]:
    """Ingredients this person added that staff haven't approved yet. Only they see them."""
    rows = (
        await session.execute(
            select(IngredientCatalog).where(
                IngredientCatalog.status == "pending", IngredientCatalog.created_by_id == user_id
            )
        )
    ).scalars()
    return {row.id: to_item(row) for row in rows}


def build_snapshot(rows: Iterable[CatalogItem]) -> CatalogSnapshot:
    items = {item.id: item for item in rows}
    children: dict[uuid.UUID, list[CatalogItem]] = {}
    for item in items.values():
        if item.parent_id is not None:
            children.setdefault(item.parent_id, []).append(item)
    index = IngredientIndex(
        IndexItem(
            key=item.id,
            parent=item.parent_id,
            name=item.names.get("he") or item.names.get("en") or item.slug,
            primary=tuple(item.names.values()),
            texts=(*item.names.values(), *item.plural_names.values(), *item.aliases),
        )
        for item in items.values()
    )
    return CatalogSnapshot(
        items=items,
        by_slug={item.slug: item for item in items.values()},
        index=index,
        children=children,
    )


# ── Display ────────────────────────────────────────────────────────────────


@cache
def available_images() -> dict[str, str]:
    """Drawing name → short content hash, for cache-busting URLs."""
    if not IMAGES_DIR.is_dir():
        return {}
    return {
        path.stem: hashlib.sha256(path.read_bytes()).hexdigest()[:10]
        for path in sorted(IMAGES_DIR.glob("*.svg"))
        if IMAGE_NAME.match(path.stem)
    }


def _image(settings: Settings, name: str) -> str | None:
    version = available_images().get(name)
    if version is None:
        return None
    return f"{settings.api_base_url.rstrip('/')}/v1/ingredients/images/{name}.svg?v={version}"


def category_image_url(settings: Settings, category: str | None) -> str | None:
    return _image(settings, f"category-{category}") if category else None


def image_url(settings: Settings, item: CatalogItem, snapshot: CatalogSnapshot) -> str | None:
    """The item's own drawing, else its family's, else its category's."""
    current: CatalogItem | None = item
    seen: set[uuid.UUID] = set()
    while current is not None and current.id not in seen:
        url = _image(settings, current.slug)
        if url:
            return url
        seen.add(current.id)
        current = snapshot.items.get(current.parent_id) if current.parent_id else None
    return category_image_url(settings, item.category)


def localized_name(names: dict[str, str], locale: str) -> str | None:
    return names.get(locale) or names.get("en") or next(iter(names.values()), None)


def text_locale(text: str) -> str:
    return "he" if _HEBREW.search(text) else "en"


def to_ref(
    settings: Settings,
    item: CatalogItem,
    snapshot: CatalogSnapshot,
    locale: str,
    *,
    pending: bool = False,
) -> IngredientRef:
    return IngredientRef(
        id=item.id,
        slug=item.slug,
        name=localized_name(item.names, locale) or item.slug,
        name_plural=item.plural_names.get(locale),
        category=item.category,
        image_url=image_url(settings, item, snapshot),
        pending=pending,
    )


def category_order(item: CatalogItem) -> int:
    codes = list(CATEGORIES)
    return codes.index(item.category) if item.category in CATEGORIES else len(codes)
