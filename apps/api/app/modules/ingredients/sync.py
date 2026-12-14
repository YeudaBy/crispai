"""Write the shipped catalog into the database and link recipe lines that have no link yet.

Runs inside `sync-reference-data` after every migration. For shipped slugs the CSV is the
source of truth: names, aliases and the rest are refreshed on every run. Rows that are not
in the CSV (added later by people) are left alone. Nothing is deleted.
"""

from dataclasses import dataclass

from sqlalchemy import select, update
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.ids import new_id
from app.modules.ingredients.catalog import load_catalog
from app.modules.ingredients.service import AUTO_LINK_MIN, catalog_snapshot, invalidate_catalog
from app.modules.recipes.models import RecipeIngredient
from app.modules.taxonomy.models import IngredientCatalog

LINK_BATCH = 2000


@dataclass(frozen=True, slots=True)
class CatalogSyncResult:
    ingredients: int
    lines_linked: int


async def sync_ingredient_catalog(session: AsyncSession) -> CatalogSyncResult:
    entries = load_catalog()
    rows = [
        {
            "id": new_id(),
            "slug": e.slug,
            "names": e.names,
            "plural_names": e.plurals,
            "aliases": list(e.aliases),
            "category": e.category,
            "default_unit_code": e.unit,
            "allergens": list(e.allergens),
            "external_refs": {"off": e.off_id} if e.off_id else {},
            "density_g_per_ml": e.density,
            "status": "active",
        }
        for e in entries
    ]
    stmt = insert(IngredientCatalog).values(rows)
    refreshed = (
        "names",
        "plural_names",
        "aliases",
        "category",
        "default_unit_code",
        "allergens",
        "external_refs",
        "density_g_per_ml",
        "status",
    )
    await session.execute(
        stmt.on_conflict_do_update(
            index_elements=[IngredientCatalog.slug],
            set_={name: stmt.excluded[name] for name in refreshed},
        )
    )
    rows_now = await session.execute(select(IngredientCatalog.slug, IngredientCatalog.id))
    ids = {row.slug: row.id for row in rows_now}
    for e in entries:
        await session.execute(
            update(IngredientCatalog)
            .where(IngredientCatalog.slug == e.slug)
            .values(parent_id=ids.get(e.parent) if e.parent else None)
        )
    invalidate_catalog()
    linked = await link_unmatched_lines(session)
    return CatalogSyncResult(ingredients=len(ids), lines_linked=linked)


async def link_unmatched_lines(session: AsyncSession) -> int:
    """Give a catalog link to recipe lines that never had one looked up, or found none."""
    snapshot = await catalog_snapshot(session)
    linked = 0
    after = None
    while True:
        query = (
            select(RecipeIngredient.id, RecipeIngredient.name)
            .where(
                RecipeIngredient.ingredient_id.is_(None),
                RecipeIngredient.match_source.is_(None),
            )
            .order_by(RecipeIngredient.id)
            .limit(LINK_BATCH)
        )
        if after is not None:
            query = query.where(RecipeIngredient.id > after)
        batch = (await session.execute(query)).all()
        if not batch:
            return linked
        for row in batch:
            line_id, name = row.id, row.name
            found = snapshot.match(name)
            if found is not None and found[1].confidence >= AUTO_LINK_MIN:
                await session.execute(
                    update(RecipeIngredient)
                    .where(RecipeIngredient.id == line_id)
                    .values(ingredient_id=found[0].id, match_source="auto")
                )
                linked += 1
        after = batch[-1].id
