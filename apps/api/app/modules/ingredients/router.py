from typing import Annotated, Literal

from fastapi import APIRouter, Depends, Query, Request, Response
from fastapi.responses import FileResponse

from app.core.auth_deps import AuthUser, Public
from app.core.errors import NotFoundError, problem_responses
from app.core.rate_limit import Limit, rate_limit
from app.db.session import SessionDep
from app.modules.ingredients.catalog import ALLERGENS, CATEGORIES
from app.modules.ingredients.schemas import (
    AllergenOut,
    IngredientCategoryOut,
    IngredientDetail,
    IngredientMatchIn,
    IngredientMatchOut,
    IngredientRef,
)
from app.modules.ingredients.service import (
    AUTO_LINK_MIN,
    IMAGE_NAME,
    IMAGES_DIR,
    available_images,
    catalog_snapshot,
    category_image_url,
    category_order,
    localized_name,
    text_locale,
    to_ref,
)

router = APIRouter(prefix="/ingredients", tags=["ingredients"])

LocaleQuery = Annotated[Literal["en", "he"], Query(description="Language for names.")]
CACHE = "public, max-age=300"
MATCH = Limit("ingredient_match", 120, 60)


@router.get(
    "",
    operation_id="ingredients_list",
    summary="Search the ingredient catalog",
    description="With `q`: the best matches for a name or the start of one, in any language. "
    "Without `q`: the whole catalog, ordered by category, for a picker.",
    response_model=list[IngredientRef],
    dependencies=[Public],
)
async def list_ingredients(
    request: Request,
    session: SessionDep,
    response: Response,
    q: Annotated[str | None, Query(max_length=80)] = None,
    locale: LocaleQuery = "he",
    limit: Annotated[int, Query(ge=1, le=1000)] = 1000,
) -> list[IngredientRef]:
    response.headers["Cache-Control"] = CACHE
    settings = request.app.state.settings
    snapshot = await catalog_snapshot(session)
    if q and q.strip():
        found = [snapshot.items[key] for key in snapshot.index.search(q, min(limit, 50))]
    else:
        found = sorted(
            snapshot.items.values(),
            key=lambda i: (category_order(i), localized_name(i.names, locale) or i.slug),
        )[:limit]
    return [to_ref(settings, item, snapshot, locale) for item in found]


@router.get(
    "/categories",
    operation_id="ingredients_categories",
    summary="Ingredient categories",
    response_model=list[IngredientCategoryOut],
    dependencies=[Public],
)
async def list_ingredient_categories(
    request: Request, response: Response, locale: LocaleQuery = "he"
) -> list[IngredientCategoryOut]:
    response.headers["Cache-Control"] = CACHE
    settings = request.app.state.settings
    return [
        IngredientCategoryOut(
            code=code,
            name=he if locale == "he" else en,
            image_url=category_image_url(settings, code),
        )
        for code, (en, he) in CATEGORIES.items()
    ]


@router.post(
    "/match",
    operation_id="ingredients_match",
    summary="Find the catalog ingredient for each name",
    description="For an editor that links lines as the author types. Names come back in the "
    "same order. A name that matches nothing, or nothing clearly, has `ingredient: null`.",
    response_model=list[IngredientMatchOut],
    responses=problem_responses(401, 422, 429),
    dependencies=[Depends(rate_limit(MATCH))],
)
async def match_ingredients(
    body: IngredientMatchIn, request: Request, session: SessionDep, user: AuthUser
) -> list[IngredientMatchOut]:
    settings = request.app.state.settings
    snapshot = await catalog_snapshot(session)
    out: list[IngredientMatchOut] = []
    for name in body.names:
        found = snapshot.match(name)
        if found is None or found[1].confidence < AUTO_LINK_MIN:
            out.append(IngredientMatchOut(text=name, ingredient=None, confidence=None))
            continue
        item, match = found
        out.append(
            IngredientMatchOut(
                text=name,
                ingredient=to_ref(settings, item, snapshot, text_locale(name)),
                confidence=match.confidence,
            )
        )
    return out


@router.get(
    "/images/{name}.svg",
    operation_id="ingredients_image",
    summary="An ingredient or category drawing",
    response_class=FileResponse,
    responses={200: {"content": {"image/svg+xml": {}}}, **problem_responses(404)},
    dependencies=[Public],
)
async def ingredient_image(name: str) -> FileResponse:
    if not IMAGE_NAME.match(name) or name not in available_images():
        raise NotFoundError("No such drawing.")
    return FileResponse(
        IMAGES_DIR / f"{name}.svg",
        media_type="image/svg+xml",
        headers={
            # URLs carry a content hash (`?v=`), so a copy never goes stale.
            "Cache-Control": "public, max-age=31536000, immutable",
            "Content-Security-Policy": "default-src 'none'; style-src 'unsafe-inline'",
            "X-Content-Type-Options": "nosniff",
        },
    )


@router.get(
    "/{slug}",
    operation_id="ingredients_get",
    summary="One catalog ingredient",
    response_model=IngredientDetail,
    responses=problem_responses(404),
    dependencies=[Public],
)
async def get_ingredient(
    slug: str, request: Request, session: SessionDep, response: Response, locale: LocaleQuery = "he"
) -> IngredientDetail:
    settings = request.app.state.settings
    snapshot = await catalog_snapshot(session)
    item = snapshot.by_slug.get(slug)
    if item is None:
        raise NotFoundError("Ingredient not found.")
    response.headers["Cache-Control"] = CACHE
    parent = snapshot.items.get(item.parent_id) if item.parent_id else None
    children = sorted(
        snapshot.children.get(item.id, []),
        key=lambda c: localized_name(c.names, locale) or c.slug,
    )
    return IngredientDetail(
        **to_ref(settings, item, snapshot, locale).model_dump(),
        parent=to_ref(settings, parent, snapshot, locale) if parent else None,
        children=[to_ref(settings, c, snapshot, locale) for c in children],
        aliases=list(item.aliases),
        allergens=[
            AllergenOut(code=code, name=ALLERGENS[code][1 if locale == "he" else 0])
            for code in item.allergens
            if code in ALLERGENS
        ],
        default_unit_code=item.default_unit_code,
    )
