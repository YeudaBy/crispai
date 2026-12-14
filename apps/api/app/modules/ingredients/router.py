import uuid
from typing import Annotated, Literal

from fastapi import APIRouter, Depends, Query, Request, Response, status
from fastapi.responses import FileResponse

from app.core.auth_deps import AuthUser, CurrentUser, OptionalUser, Public, require_staff
from app.core.errors import NotFoundError, problem_responses
from app.core.rate_limit import Limit, rate_limit
from app.db.session import SessionDep
from app.modules.ingredients import suggestions
from app.modules.ingredients.catalog import ALLERGENS, CATEGORIES
from app.modules.ingredients.schemas import (
    AdminIngredientSuggestion,
    AllergenOut,
    ApproveSuggestionIn,
    IngredientCategoryOut,
    IngredientDetail,
    IngredientMatchIn,
    IngredientMatchOut,
    IngredientRef,
    IngredientSuggestIn,
    RejectSuggestionIn,
    SuggestionStatus,
)
from app.modules.ingredients.service import (
    AUTO_LINK_MIN,
    IMAGE_NAME,
    IMAGES_DIR,
    available_images,
    catalog_snapshot,
    category_image_url,
    category_order,
    invalidate_catalog,
    localized_name,
    text_locale,
    to_ref,
)
from app.modules.moderation.audit import RequestMeta

router = APIRouter(prefix="/ingredients", tags=["ingredients"])
admin_router = APIRouter(prefix="/admin/ingredients", tags=["admin"])

LocaleQuery = Annotated[Literal["en", "he"], Query(description="Language for names.")]
CACHE = "public, max-age=300"
PRIVATE = "private, no-store"
MATCH = Limit("ingredient_match", 120, 60)
SUGGEST = Limit("ingredient_suggest", 30, 3600)
Staff = Annotated[CurrentUser, Depends(require_staff())]


@router.get(
    "",
    operation_id="ingredients_list",
    summary="Search the ingredient catalog",
    description="With `q`: the best matches for a name or the start of one, in any language. "
    "Signed in, the ingredients you added that wait for approval come first (`pending`). "
    "Without `q`: the whole catalog, ordered by category, for a picker.",
    response_model=list[IngredientRef],
)
async def list_ingredients(
    request: Request,
    session: SessionDep,
    response: Response,
    viewer: OptionalUser,
    q: Annotated[str | None, Query(max_length=80)] = None,
    locale: LocaleQuery = "he",
    limit: Annotated[int, Query(ge=1, le=1000)] = 1000,
) -> list[IngredientRef]:
    settings = request.app.state.settings
    snapshot = await catalog_snapshot(session)
    if q and q.strip():
        size = min(limit, 50)
        found = [snapshot.items[key] for key in snapshot.index.search(q, size)]
        if viewer is not None:
            response.headers["Cache-Control"] = PRIVATE
            own = await suggestions.search_own(session, settings, viewer.id, q, locale, size)
            if own:
                return [*own, *(to_ref(settings, i, snapshot, locale) for i in found)][:size]
        else:
            response.headers["Cache-Control"] = CACHE
        return [to_ref(settings, item, snapshot, locale) for item in found]
    response.headers["Cache-Control"] = CACHE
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


@router.post(
    "",
    operation_id="ingredients_suggest",
    summary="Add an ingredient the catalog doesn't have",
    description="For a recipe line the catalog has no match for. The new ingredient waits for "
    "staff approval (`pending`): you can link your lines to it and see it at once, everyone "
    "else sees it once approved. If the catalog, or your own waiting list, already has this "
    "name, that ingredient comes back with 200 instead.",
    response_model=IngredientRef,
    status_code=status.HTTP_201_CREATED,
    responses={200: {"model": IngredientRef}, **problem_responses(401, 409, 422, 429)},
    dependencies=[Depends(rate_limit(SUGGEST))],
)
async def suggest_ingredient(
    body: IngredientSuggestIn,
    request: Request,
    response: Response,
    session: SessionDep,
    user: AuthUser,
) -> IngredientRef:
    async with session.begin():
        result = await suggestions.suggest(session, request.app.state.settings, user, body)
    if not result.created:
        response.status_code = status.HTTP_200_OK
    return result.ingredient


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


# ── Staff review of added ingredients ──────────────────────────────────────


@admin_router.get(
    "",
    operation_id="admin_ingredients_list",
    summary="Ingredients authors added",
    description="`pending` (the default) is the review queue, oldest first.",
    response_model=list[AdminIngredientSuggestion],
    responses=problem_responses(401, 403, 422),
)
async def list_suggestions(
    request: Request,
    session: SessionDep,
    staff: Staff,
    status_: Annotated[SuggestionStatus, Query(alias="status")] = SuggestionStatus.PENDING,
    limit: Annotated[int, Query(ge=1, le=200)] = 50,
) -> list[AdminIngredientSuggestion]:
    return await suggestions.list_suggestions(session, request.app.state.settings, status_, limit)


@admin_router.post(
    "/{suggestion_id}/approve",
    operation_id="admin_ingredients_approve",
    summary="Add an author's ingredient to the catalog for everyone",
    description="Names and category can be fixed on the way. Audited.",
    response_model=AdminIngredientSuggestion,
    responses=problem_responses(401, 403, 404, 409, 422),
)
async def approve_suggestion(
    suggestion_id: uuid.UUID,
    body: ApproveSuggestionIn,
    request: Request,
    session: SessionDep,
    staff: Staff,
) -> AdminIngredientSuggestion:
    async with session.begin():
        out = await suggestions.approve(
            session,
            request.app.state.settings,
            staff,
            RequestMeta.from_request(request),
            suggestion_id,
            body,
        )
    invalidate_catalog()
    return out


@admin_router.post(
    "/{suggestion_id}/reject",
    operation_id="admin_ingredients_reject",
    summary="Turn down an author's ingredient",
    description="With `merge_into_id` its recipe lines move to that catalog ingredient. Audited.",
    response_model=AdminIngredientSuggestion,
    responses=problem_responses(401, 403, 404, 409, 422),
)
async def reject_suggestion(
    suggestion_id: uuid.UUID,
    body: RejectSuggestionIn,
    request: Request,
    session: SessionDep,
    staff: Staff,
) -> AdminIngredientSuggestion:
    async with session.begin():
        out = await suggestions.reject(
            session,
            request.app.state.settings,
            staff,
            RequestMeta.from_request(request),
            suggestion_id,
            body,
        )
    invalidate_catalog()
    return out
