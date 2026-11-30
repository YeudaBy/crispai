from typing import Annotated, Literal

from fastapi import APIRouter, Query, Response
from sqlalchemy import select

from app.core.auth_deps import Public
from app.db.session import SessionDep
from app.modules.recipes.domain.units import UNITS
from app.modules.recipes.serializers import localized
from app.modules.taxonomy.models import Category, Cuisine, DietaryFlag, Tag
from app.modules.taxonomy.schemas import CategoryOut, CuisineOut, DietaryFlagOut, TagOut, UnitOut

router = APIRouter(tags=["taxonomy"], dependencies=[Public])

LocaleQuery = Annotated[Literal["en", "he"], Query(description="Language for names.")]
CACHE = "public, max-age=300"


@router.get(
    "/units",
    operation_id="taxonomy_units",
    summary="Measurement units",
    response_model=list[UnitOut],
)
async def list_units(response: Response, locale: LocaleQuery = "he") -> list[UnitOut]:
    response.headers["Cache-Control"] = CACHE
    out: list[UnitOut] = []
    for unit in UNITS:
        singular, plural = unit.names.get(locale) or unit.names["en"]
        out.append(
            UnitOut(
                code=unit.code,
                dimension=unit.dimension,
                system=unit.system,
                to_base_factor=unit.to_base,
                name=singular,
                name_plural=plural,
                aliases=list(unit.aliases),
            )
        )
    return out


@router.get(
    "/categories",
    operation_id="taxonomy_categories",
    summary="Recipe categories",
    response_model=list[CategoryOut],
)
async def list_categories(
    session: SessionDep, response: Response, locale: LocaleQuery = "he"
) -> list[CategoryOut]:
    response.headers["Cache-Control"] = CACHE
    rows = await session.execute(
        select(Category).where(Category.is_active.is_(True)).order_by(Category.position)
    )
    return [
        CategoryOut(id=c.id, slug=c.slug, name=localized(c.names, locale)) for c in rows.scalars()
    ]


@router.get(
    "/cuisines",
    operation_id="taxonomy_cuisines",
    summary="Cuisines",
    response_model=list[CuisineOut],
)
async def list_cuisines(
    session: SessionDep, response: Response, locale: LocaleQuery = "he"
) -> list[CuisineOut]:
    response.headers["Cache-Control"] = CACHE
    rows = await session.execute(
        select(Cuisine).where(Cuisine.is_active.is_(True)).order_by(Cuisine.slug)
    )
    return [
        CuisineOut(id=c.id, slug=c.slug, name=localized(c.names, locale)) for c in rows.scalars()
    ]


@router.get(
    "/dietary-flags",
    operation_id="taxonomy_dietary_flags",
    summary="Dietary flags",
    response_model=list[DietaryFlagOut],
)
async def list_dietary_flags(
    session: SessionDep, response: Response, locale: LocaleQuery = "he"
) -> list[DietaryFlagOut]:
    response.headers["Cache-Control"] = CACHE
    rows = await session.execute(select(DietaryFlag).order_by(DietaryFlag.position))
    return [DietaryFlagOut(code=f.code, name=localized(f.names, locale)) for f in rows.scalars()]


@router.get(
    "/tags",
    operation_id="taxonomy_tags",
    summary="Search tags (autocomplete)",
    response_model=list[TagOut],
)
async def search_tags(
    session: SessionDep,
    q: Annotated[str, Query(min_length=1, max_length=30)],
    limit: Annotated[int, Query(ge=1, le=20)] = 10,
) -> list[TagOut]:
    pattern = q.strip().casefold().replace("%", "").replace("_", r"\_") + "%"
    rows = await session.execute(
        select(Tag)
        .where(Tag.slug.like(pattern), Tag.is_blocked.is_(False), Tag.merged_into_id.is_(None))
        .order_by(Tag.usage_count.desc(), Tag.slug)
        .limit(limit)
    )
    return [TagOut(slug=t.slug, name=t.name, usage_count=t.usage_count) for t in rows.scalars()]
