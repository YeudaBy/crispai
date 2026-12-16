import uuid
from decimal import Decimal
from typing import Annotated

from fastapi import APIRouter, Depends, Header, Query, Request, Response, status

from app.core.auth_deps import AuthUser, OptionalUser, Public
from app.core.cache import ResponseCache
from app.core.errors import PreconditionRequiredError, problem_responses
from app.core.pagination import DEFAULT_LIMIT, MAX_LIMIT, Page
from app.core.rate_limit import Limit, rate_limit
from app.db.session import SessionDep
from app.modules.ingredients.service import AUTO_LINK_MIN, catalog_snapshot, text_locale, to_ref
from app.modules.recipes.domain.ingredient_parser import parse_ingredient_sections
from app.modules.recipes.domain.timer_parser import detect_timers
from app.modules.recipes.domain.units import MeasurementSystem
from app.modules.recipes.models import Difficulty, RecipeStatus
from app.modules.recipes.schemas import (
    DetectedTimer,
    IngredientMatch,
    ParsedIngredient,
    ParseIngredientsIn,
    ParseTimersIn,
    Quantity,
    RecipeDocument,
    RecipeIn,
    RecipeSaveResult,
    RecipeSummary,
    RecipeVisibilityIn,
    Revision,
    RevisionDetail,
)
from app.modules.recipes.service import RecipeService, SearchQuery, etag, parse_if_match
from app.modules.recipes.share import share_image
from app.modules.recipes.share_image import Variant

router = APIRouter(prefix="/recipes", tags=["recipes"])
user_recipes_router = APIRouter(tags=["recipes"])
parse_router = APIRouter(prefix="/parse", tags=["parsing"])
feed_router = APIRouter(prefix="/feed", tags=["feed"])

RECIPE_WRITES = Limit("recipe_writes", 30, 60)
PARSE = Limit("parse", 120, 60)
WriteLimit = Depends(rate_limit(RECIPE_WRITES))


def get_service(request: Request, session: SessionDep) -> RecipeService:
    settings = request.app.state.settings
    cache = ResponseCache(request.app.state.redis, settings.response_cache_seconds)
    return RecipeService(session=session, settings=settings, cache=cache)


Service = Annotated[RecipeService, Depends(get_service)]
IfMatch = Annotated[
    str | None,
    Header(description='The recipe `version` you last saw, e.g. `"7"`.', alias="If-Match"),
]
Limit_ = Annotated[int, Query(ge=1, le=MAX_LIMIT)]


def _with_etag(response: Response, document: RecipeDocument) -> None:
    response.headers["ETag"] = etag(document.version)


@router.post(
    "",
    operation_id="recipes_create",
    summary="Create a recipe (draft)",
    description="Creates a private draft. Only `title` is required; send the rest as you go.",
    status_code=status.HTTP_201_CREATED,
    response_model=RecipeSaveResult,
    responses=problem_responses(401, 422, 429),
    dependencies=[WriteLimit],
)
async def create_recipe(
    body: RecipeIn, user: AuthUser, service: Service, response: Response
) -> RecipeSaveResult:
    result = await service.create(user, body)
    _with_etag(response, result)
    response.headers["Location"] = f"/v1/recipes/{result.id}"
    return result


ForMe = Annotated[
    bool,
    Query(
        description="Only recipes that fit your food preferences (signed in). Always on when "
        "you chose to hide unsuitable recipes."
    ),
]


@router.get(
    "",
    operation_id="recipes_search",
    summary="Search and browse public recipes",
    description="Every word in `q` must appear in the title, description, tags or ingredients. "
    "`sort=popular` (default) puts featured and well-loved recipes first.",
    response_model=Page[RecipeSummary],
    responses=problem_responses(400, 422),
)
async def search_recipes(
    viewer: OptionalUser,
    service: Service,
    q: Annotated[str | None, Query(max_length=100)] = None,
    category: Annotated[str | None, Query(max_length=64, description="Category slug.")] = None,
    cuisine: Annotated[str | None, Query(max_length=64, description="Cuisine slug.")] = None,
    diet: Annotated[
        list[str] | None, Query(max_length=10, description="Dietary flag codes (all must match).")
    ] = None,
    difficulty: Difficulty | None = None,
    max_minutes: Annotated[
        int | None,
        Query(
            ge=1,
            le=10_080,
            description=(
                "Hands-on time at most this many minutes: prep time, or cook time when a recipe "
                "has no prep time. Waiting and resting time don't count."
            ),
        ),
    ] = None,
    sort: Annotated[
        str,
        Query(
            pattern="^(popular|new|trending|rating|quick)$",
            description=(
                "popular (default), new, trending, rating (best rated first) or quick "
                "(shortest total time first)."
            ),
        ),
    ] = "popular",
    for_me: ForMe = False,
    cursor: str | None = None,
    limit: Limit_ = DEFAULT_LIMIT,
) -> Page[RecipeSummary]:
    return await service.search(
        viewer,
        SearchQuery(
            text=q,
            category=category,
            cuisine=cuisine,
            diet=diet or [],
            difficulty=difficulty,
            max_minutes=max_minutes,
            sort=sort,
            for_me=for_me,
            cursor=cursor,
            limit=limit,
        ),
    )


@router.get(
    "/by-ingredients",
    operation_id="recipes_by_ingredients",
    summary="What can I make with what I have?",
    description="Pass each ingredient you have as `have`. Recipes using more of them, and "
    "needing fewer extra ingredients, come first.",
    response_model=Page[IngredientMatch],
    responses=problem_responses(400, 422),
)
async def recipes_by_ingredients(
    viewer: OptionalUser,
    service: Service,
    have: Annotated[list[str], Query(min_length=1, max_length=12)],
    cursor: str | None = None,
    limit: Limit_ = DEFAULT_LIMIT,
) -> Page[IngredientMatch]:
    return await service.by_ingredients(viewer, have, cursor=cursor, limit=limit)


@router.post(
    "/{recipe_id}/fork",
    operation_id="recipes_fork",
    summary="Fork (remix) a published recipe",
    description="Creates a private draft copy that links back to the original.",
    status_code=status.HTTP_201_CREATED,
    response_model=RecipeSaveResult,
    responses=problem_responses(401, 404, 429),
    dependencies=[WriteLimit],
)
async def fork_recipe(
    recipe_id: uuid.UUID, user: AuthUser, service: Service, response: Response
) -> RecipeSaveResult:
    result = await service.fork(user, recipe_id)
    _with_etag(response, result)
    response.headers["Location"] = f"/v1/recipes/{result.id}"
    return result


@router.get(
    "/{recipe_id}",
    operation_id="recipes_get",
    summary="Get a recipe",
    description="Drafts and private recipes are visible only to their author (404 otherwise). "
    "Pass `servings` and/or `system` to get scaled and converted quantities.",
    response_model=RecipeDocument,
    responses=problem_responses(404),
)
async def get_recipe(
    recipe_id: uuid.UUID,
    viewer: OptionalUser,
    service: Service,
    response: Response,
    servings: Annotated[Decimal | None, Query(gt=0, le=1000)] = None,
    system: MeasurementSystem | None = None,
) -> RecipeDocument:
    document = await service.get(viewer, recipe_id, servings=servings, system=system)
    _with_etag(response, document)
    return document


@router.get(
    "/{recipe_id}/share-image/{variant}",
    operation_id="recipes_share_image",
    summary="Link-preview card or photo crop (JPEG)",
    # Read by the web app's /r/{recipe}/images/* route, which serves it under the recipe's own
    # URL; it is an image, not part of the JSON API the generated clients cover.
    include_in_schema=False,
    dependencies=[Public],
)
async def recipe_share_image(
    recipe_id: uuid.UUID, variant: Variant, request: Request, session: SessionDep
) -> Response:
    data = await share_image(session, request.app.state.storage, recipe_id, variant)
    return Response(
        content=data,
        media_type="image/jpeg",
        headers={"Cache-Control": "public, max-age=86400"},
    )


@router.put(
    "/{recipe_id}",
    operation_id="recipes_replace",
    summary="Save the whole recipe",
    description="Replaces the recipe with this document. Children keep their ids when you send "
    "them back; new children may use `tmp_…` ids (mapped in `id_map`). Requires `If-Match`.",
    response_model=RecipeSaveResult,
    responses=problem_responses(401, 404, 412, 422, 428, 429),
    dependencies=[WriteLimit],
)
async def replace_recipe(
    recipe_id: uuid.UUID,
    body: RecipeIn,
    user: AuthUser,
    service: Service,
    response: Response,
    if_match: IfMatch = None,
) -> RecipeSaveResult:
    version = parse_if_match(if_match)
    if version is None:
        raise PreconditionRequiredError("Send the recipe version in If-Match.")
    result = await service.replace(user, recipe_id, body, version)
    _with_etag(response, result)
    return result


@router.post(
    "/{recipe_id}/publish",
    operation_id="recipes_publish",
    summary="Publish (or re-publish) a recipe",
    description="Requires a verified email (unless the server allows unverified publishing). "
    "Each publish stores a revision snapshot.",
    response_model=RecipeDocument,
    responses=problem_responses(401, 403, 404, 412, 422, 429),
    dependencies=[WriteLimit],
)
async def publish_recipe(
    recipe_id: uuid.UUID,
    user: AuthUser,
    service: Service,
    response: Response,
    if_match: IfMatch = None,
) -> RecipeDocument:
    document = await service.publish(user, recipe_id, parse_if_match(if_match))
    _with_etag(response, document)
    return document


@router.post(
    "/{recipe_id}/archive",
    operation_id="recipes_archive",
    summary="Archive a recipe",
    description="Hides it from everyone but you. Publish again to restore it.",
    response_model=RecipeDocument,
    responses=problem_responses(401, 404, 412, 429),
    dependencies=[WriteLimit],
)
async def archive_recipe(
    recipe_id: uuid.UUID,
    user: AuthUser,
    service: Service,
    response: Response,
    if_match: IfMatch = None,
) -> RecipeDocument:
    document = await service.archive(user, recipe_id, parse_if_match(if_match))
    _with_etag(response, document)
    return document


@router.put(
    "/{recipe_id}/visibility",
    operation_id="recipes_set_visibility",
    summary="Change who can see a recipe",
    response_model=RecipeDocument,
    responses=problem_responses(401, 404, 412, 422, 429),
    dependencies=[WriteLimit],
)
async def set_visibility(
    recipe_id: uuid.UUID,
    body: RecipeVisibilityIn,
    user: AuthUser,
    service: Service,
    response: Response,
    if_match: IfMatch = None,
) -> RecipeDocument:
    document = await service.set_visibility(
        user, recipe_id, body.visibility, parse_if_match(if_match)
    )
    _with_etag(response, document)
    return document


@router.delete(
    "/{recipe_id}",
    operation_id="recipes_delete",
    summary="Delete a recipe",
    status_code=status.HTTP_204_NO_CONTENT,
    responses=problem_responses(401, 404, 429),
    dependencies=[WriteLimit],
)
async def delete_recipe(recipe_id: uuid.UUID, user: AuthUser, service: Service) -> None:
    await service.delete(user, recipe_id)


@router.get(
    "/{recipe_id}/revisions",
    operation_id="recipes_list_revisions",
    summary="List published revisions (author only)",
    response_model=list[Revision],
    responses=problem_responses(401, 404),
)
async def list_revisions(recipe_id: uuid.UUID, user: AuthUser, service: Service) -> list[Revision]:
    return await service.revisions(user, recipe_id)


@router.get(
    "/{recipe_id}/revisions/{revision_number}",
    operation_id="recipes_get_revision",
    summary="Get a published revision (author only)",
    response_model=RevisionDetail,
    responses=problem_responses(401, 404),
)
async def get_revision(
    recipe_id: uuid.UUID, revision_number: int, user: AuthUser, service: Service
) -> RevisionDetail:
    return await service.revision(user, recipe_id, revision_number)


@user_recipes_router.get(
    "/users/{handle}/recipes",
    operation_id="users_list_recipes",
    summary="A user's public recipes, newest first",
    response_model=Page[RecipeSummary],
    responses=problem_responses(400, 404),
)
async def list_user_recipes(
    handle: str,
    viewer: OptionalUser,
    service: Service,
    cursor: str | None = None,
    limit: Limit_ = DEFAULT_LIMIT,
) -> Page[RecipeSummary]:
    return await service.list_by_author(viewer, handle, cursor=cursor, limit=limit)


@user_recipes_router.get(
    "/me/recipes",
    operation_id="me_list_recipes",
    summary="My recipes, including drafts, most recently edited first",
    response_model=Page[RecipeSummary],
    responses=problem_responses(400, 401),
)
async def list_my_recipes(
    user: AuthUser,
    service: Service,
    status: RecipeStatus | None = None,
    cursor: str | None = None,
    limit: Limit_ = DEFAULT_LIMIT,
) -> Page[RecipeSummary]:
    return await service.list_mine(user, status=status, cursor=cursor, limit=limit)


@parse_router.post(
    "/ingredients",
    operation_id="parse_ingredients",
    summary="Parse pasted ingredient lines",
    description="One ingredient per line. Header lines such as `לרוטב:` or `# Glaze` start a "
    "section (returned in `section`). Never fails: unrecognised lines come back with the whole "
    "text as `name` and a low `confidence`.",
    response_model=list[ParsedIngredient],
    responses=problem_responses(401, 422, 429),
    dependencies=[Depends(rate_limit(PARSE))],
)
async def parse_ingredients(
    body: ParseIngredientsIn, request: Request, session: SessionDep, user: AuthUser
) -> list[ParsedIngredient]:
    settings = request.app.state.settings
    catalog = await catalog_snapshot(session)
    locale = text_locale(body.text)
    out: list[ParsedIngredient] = []
    for section in parse_ingredient_sections(body.text):
        for p in section.items:
            found = catalog.match(p.name)
            ingredient = (
                to_ref(settings, found[0], catalog, locale)
                if found and found[1].confidence >= AUTO_LINK_MIN
                else None
            )
            out.append(
                ParsedIngredient(
                    section=section.title,
                    raw_text=p.raw_text,
                    quantity=Quantity(min=p.quantity.min, max=p.quantity.max)
                    if p.quantity
                    else None,
                    unit_code=p.unit_code,
                    name=p.name,
                    note=p.note,
                    optional=p.optional,
                    confidence=p.confidence,
                    ingredient=ingredient,
                )
            )
            if len(out) == 200:
                return out
    return out


@parse_router.post(
    "/timers",
    operation_id="parse_timers",
    summary="Detect durations in a step",
    description='Suggests timers for text like "bake 25–30 minutes" or "לבשל שעה וחצי".',
    response_model=list[DetectedTimer],
    responses=problem_responses(401, 422, 429),
    dependencies=[Depends(rate_limit(PARSE))],
)
async def parse_timers(body: ParseTimersIn, user: AuthUser) -> list[DetectedTimer]:
    return [
        DetectedTimer(
            duration_seconds=t.duration_seconds,
            max_seconds=t.max_seconds,
            start=t.start,
            end=t.end,
            text=t.text,
        )
        for t in detect_timers(body.text)
    ]


@feed_router.get(
    "/following",
    operation_id="feed_following",
    summary="New recipes from people you follow",
    response_model=Page[RecipeSummary],
    responses=problem_responses(400, 401),
)
async def feed_following(
    user: AuthUser,
    service: Service,
    for_me: ForMe = False,
    cursor: str | None = None,
    limit: Limit_ = DEFAULT_LIMIT,
) -> Page[RecipeSummary]:
    return await service.feed_following(user, cursor=cursor, limit=limit, for_me=for_me)


@feed_router.get(
    "/discover",
    operation_id="feed_discover",
    summary="Newest public recipes",
    response_model=Page[RecipeSummary],
    responses=problem_responses(400),
)
async def feed_discover(
    viewer: OptionalUser,
    service: Service,
    for_me: ForMe = False,
    cursor: str | None = None,
    limit: Limit_ = DEFAULT_LIMIT,
) -> Page[RecipeSummary]:
    return await service.search(
        viewer, SearchQuery(sort="new", for_me=for_me, cursor=cursor, limit=limit)
    )


@feed_router.get(
    "/trending",
    operation_id="feed_trending",
    summary="Recipes people are cooking, saving and liking right now",
    response_model=Page[RecipeSummary],
    responses=problem_responses(400),
)
async def feed_trending(
    viewer: OptionalUser,
    service: Service,
    for_me: ForMe = False,
    cursor: str | None = None,
    limit: Limit_ = DEFAULT_LIMIT,
) -> Page[RecipeSummary]:
    return await service.search(
        viewer, SearchQuery(sort="trending", for_me=for_me, cursor=cursor, limit=limit)
    )
