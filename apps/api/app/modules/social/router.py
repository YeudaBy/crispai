import uuid
from typing import Annotated

from fastapi import APIRouter, Depends, Query, Request, status

from app.core.auth_deps import AuthUser, OptionalUser
from app.core.errors import problem_responses
from app.core.pagination import DEFAULT_LIMIT, MAX_LIMIT, Page
from app.core.rate_limit import Limit, rate_limit
from app.db.session import SessionDep
from app.modules.recipes.models import Difficulty
from app.modules.recipes.schemas import RecipeSummary, SwipeDeck
from app.modules.recipes.service import MAX_DECK_EXCLUDE, RecipeService, SearchQuery
from app.modules.social.models import ReactionTarget
from app.modules.social.reaction_types import ReactionSummary
from app.modules.social.schemas import (
    CollectionIn,
    CollectionOut,
    CollectionUpdate,
    CommentIn,
    CommentOut,
    CommentPinIn,
    CommentUpdate,
    CookedIn,
    CookedOut,
    CookingSessionIn,
    CookingSessionOut,
    LikeState,
    NotificationOut,
    NotificationSettings,
    NotificationsReadIn,
    RatingIn,
    RatingState,
    ReactionIn,
    Relationship,
    ReportIn,
    ReportOut,
    SaveState,
    SwipeDecision,
    SwipeDecisionIn,
    UnreadCount,
)
from app.modules.social.service import SocialService
from app.modules.users.schemas import UserSummary

SOCIAL_WRITES = Limit("social_writes", 60, 60)
COMMENT_WRITES = Limit("comment_writes", 10, 60)
REPORTS = Limit("reports", 10, 3600)
COOKING = Limit("cooking_sessions", 120, 60)
SWIPES = Limit("swipes", 120, 60)
DECKS = Limit("swipe_decks", 30, 60)
WriteLimit = Depends(rate_limit(SOCIAL_WRITES))
Limit_ = Annotated[int, Query(ge=1, le=MAX_LIMIT)]


def get_service(request: Request, session: SessionDep) -> SocialService:
    return SocialService(session=session, settings=request.app.state.settings)


def get_recipe_service(request: Request, session: SessionDep) -> RecipeService:
    return RecipeService(session=session, settings=request.app.state.settings)


Service = Annotated[SocialService, Depends(get_service)]
Recipes = Annotated[RecipeService, Depends(get_recipe_service)]

users_router = APIRouter(prefix="/users", tags=["social"])
recipes_router = APIRouter(prefix="/recipes", tags=["social"])
comments_router = APIRouter(prefix="/comments", tags=["social"])
cooked_router = APIRouter(prefix="/cooked", tags=["social"])
collections_router = APIRouter(prefix="/collections", tags=["collections"])
cooking_router = APIRouter(prefix="/cooking-sessions", tags=["cooking"])
notifications_router = APIRouter(prefix="/notifications", tags=["notifications"])
reports_router = APIRouter(prefix="/reports", tags=["reports"])
reactions_router = APIRouter(prefix="/reactions", tags=["social"])
swipe_router = APIRouter(prefix="/swipe", tags=["swipe"])


# ── Follows and blocks ─────────────────────────────────────────────────────


@users_router.get(
    "/{user_id}/relationship",
    operation_id="users_relationship",
    summary="Whether you follow, are followed by, or blocked this user",
    response_model=Relationship,
    responses=problem_responses(401, 404),
)
async def relationship(user_id: uuid.UUID, user: AuthUser, service: Service) -> Relationship:
    return await service.relationship(user, user_id)


@users_router.post(
    "/{user_id}/follow",
    operation_id="users_follow",
    summary="Follow a user",
    response_model=Relationship,
    responses=problem_responses(400, 401, 403, 404, 429),
    dependencies=[WriteLimit],
)
async def follow(user_id: uuid.UUID, user: AuthUser, service: Service) -> Relationship:
    return await service.follow(user, user_id)


@users_router.delete(
    "/{user_id}/follow",
    operation_id="users_unfollow",
    summary="Unfollow a user",
    response_model=Relationship,
    responses=problem_responses(401, 404, 429),
    dependencies=[WriteLimit],
)
async def unfollow(user_id: uuid.UUID, user: AuthUser, service: Service) -> Relationship:
    return await service.unfollow(user, user_id)


@users_router.post(
    "/{user_id}/block",
    operation_id="users_block",
    summary="Block a user",
    description="Hides their content from you and yours from them, and removes follows.",
    response_model=Relationship,
    responses=problem_responses(400, 401, 404, 429),
    dependencies=[WriteLimit],
)
async def block(user_id: uuid.UUID, user: AuthUser, service: Service) -> Relationship:
    return await service.block(user, user_id)


@users_router.delete(
    "/{user_id}/block",
    operation_id="users_unblock",
    summary="Unblock a user",
    response_model=Relationship,
    responses=problem_responses(401, 429),
    dependencies=[WriteLimit],
)
async def unblock(user_id: uuid.UUID, user: AuthUser, service: Service) -> Relationship:
    return await service.unblock(user, user_id)


@users_router.get(
    "/{user_id}/followers",
    operation_id="users_followers",
    summary="People who follow this user",
    response_model=Page[UserSummary],
    responses=problem_responses(400, 404),
)
async def followers(
    user_id: uuid.UUID,
    viewer: OptionalUser,
    service: Service,
    cursor: str | None = None,
    limit: Limit_ = DEFAULT_LIMIT,
) -> Page[UserSummary]:
    return await service.follow_list(viewer, user_id, followers=True, cursor=cursor, limit=limit)


@users_router.get(
    "/{user_id}/following",
    operation_id="users_following",
    summary="People this user follows",
    response_model=Page[UserSummary],
    responses=problem_responses(400, 404),
)
async def following(
    user_id: uuid.UUID,
    viewer: OptionalUser,
    service: Service,
    cursor: str | None = None,
    limit: Limit_ = DEFAULT_LIMIT,
) -> Page[UserSummary]:
    return await service.follow_list(viewer, user_id, followers=False, cursor=cursor, limit=limit)


@users_router.get(
    "/{user_id}/collections",
    operation_id="users_collections",
    summary="A user's public collections (all of them if it is you)",
    response_model=list[CollectionOut],
    responses=problem_responses(404),
)
async def user_collections(
    user_id: uuid.UUID, viewer: OptionalUser, service: Service
) -> list[CollectionOut]:
    return await service.user_collections(viewer, user_id)


# ── Likes, saves, ratings ──────────────────────────────────────────────────


@recipes_router.post(
    "/{recipe_id}/like",
    operation_id="recipes_like",
    summary="Like a recipe",
    response_model=LikeState,
    responses=problem_responses(401, 404, 429),
    dependencies=[WriteLimit],
)
async def like(recipe_id: uuid.UUID, user: AuthUser, service: Service) -> LikeState:
    return await service.like(user, recipe_id, True)


@recipes_router.delete(
    "/{recipe_id}/like",
    operation_id="recipes_unlike",
    summary="Remove your like",
    response_model=LikeState,
    responses=problem_responses(401, 404, 429),
    dependencies=[WriteLimit],
)
async def unlike(recipe_id: uuid.UUID, user: AuthUser, service: Service) -> LikeState:
    return await service.like(user, recipe_id, False)


@recipes_router.post(
    "/{recipe_id}/save",
    operation_id="recipes_save",
    summary="Save a recipe to your default collection",
    response_model=SaveState,
    responses=problem_responses(401, 404, 429),
    dependencies=[WriteLimit],
)
async def save(recipe_id: uuid.UUID, user: AuthUser, service: Service) -> SaveState:
    return await service.save(user, recipe_id, True)


@recipes_router.delete(
    "/{recipe_id}/save",
    operation_id="recipes_unsave",
    summary="Remove a recipe from all your collections",
    response_model=SaveState,
    responses=problem_responses(401, 404, 429),
    dependencies=[WriteLimit],
)
async def unsave(recipe_id: uuid.UUID, user: AuthUser, service: Service) -> SaveState:
    return await service.save(user, recipe_id, False)


@recipes_router.put(
    "/{recipe_id}/rating",
    operation_id="recipes_rate",
    summary="Rate a recipe (1–5 stars)",
    response_model=RatingState,
    responses=problem_responses(401, 403, 404, 422, 429),
    dependencies=[WriteLimit],
)
async def rate(
    recipe_id: uuid.UUID, body: RatingIn, user: AuthUser, service: Service
) -> RatingState:
    return await service.rate(user, recipe_id, body.stars)


@recipes_router.delete(
    "/{recipe_id}/rating",
    operation_id="recipes_unrate",
    summary="Remove your rating",
    response_model=RatingState,
    responses=problem_responses(401, 404, 429),
    dependencies=[WriteLimit],
)
async def unrate(recipe_id: uuid.UUID, user: AuthUser, service: Service) -> RatingState:
    return await service.rate(user, recipe_id, None)


# ── Comments ───────────────────────────────────────────────────────────────


@recipes_router.get(
    "/{recipe_id}/comments",
    operation_id="comments_list",
    summary="Comments on a recipe",
    description="Top-level comments (pinned first, then oldest first), each with its replies.",
    response_model=Page[CommentOut],
    responses=problem_responses(400, 404),
)
async def list_comments(
    recipe_id: uuid.UUID,
    viewer: OptionalUser,
    service: Service,
    cursor: str | None = None,
    limit: Limit_ = 50,
) -> Page[CommentOut]:
    return await service.list_comments(viewer, recipe_id, cursor=cursor, limit=limit)


@recipes_router.post(
    "/{recipe_id}/comments",
    operation_id="comments_create",
    summary="Comment on a recipe, or reply to a comment",
    status_code=status.HTTP_201_CREATED,
    response_model=CommentOut,
    responses=problem_responses(401, 403, 404, 422, 429),
    dependencies=[Depends(rate_limit(COMMENT_WRITES))],
)
async def create_comment(
    recipe_id: uuid.UUID, body: CommentIn, user: AuthUser, service: Service
) -> CommentOut:
    return await service.add_comment(user, recipe_id, body)


@comments_router.patch(
    "/{comment_id}",
    operation_id="comments_update",
    summary="Edit your comment (within 15 minutes)",
    response_model=CommentOut,
    responses=problem_responses(401, 403, 404, 422, 429),
    dependencies=[Depends(rate_limit(COMMENT_WRITES))],
)
async def update_comment(
    comment_id: uuid.UUID, body: CommentUpdate, user: AuthUser, service: Service
) -> CommentOut:
    return await service.edit_comment(user, comment_id, body.body)


@comments_router.delete(
    "/{comment_id}",
    operation_id="comments_delete",
    summary="Delete a comment (yours, or any on your recipe)",
    status_code=status.HTTP_204_NO_CONTENT,
    responses=problem_responses(401, 404, 429),
    dependencies=[WriteLimit],
)
async def delete_comment(comment_id: uuid.UUID, user: AuthUser, service: Service) -> None:
    await service.delete_comment(user, comment_id)


@comments_router.post(
    "/{comment_id}/pin",
    operation_id="comments_pin",
    summary="Pin or unpin a comment on your recipe",
    response_model=CommentOut,
    responses=problem_responses(400, 401, 403, 404, 429),
    dependencies=[WriteLimit],
)
async def pin_comment(
    comment_id: uuid.UUID, body: CommentPinIn, user: AuthUser, service: Service
) -> CommentOut:
    return await service.pin_comment(user, comment_id, body.pinned)


# ── Cooked posts ───────────────────────────────────────────────────────────


@recipes_router.get(
    "/{recipe_id}/cooked",
    operation_id="cooked_list",
    summary='"I cooked this" posts for a recipe',
    response_model=Page[CookedOut],
    responses=problem_responses(400, 404),
)
async def list_cooked(
    recipe_id: uuid.UUID,
    viewer: OptionalUser,
    service: Service,
    cursor: str | None = None,
    limit: Limit_ = DEFAULT_LIMIT,
) -> Page[CookedOut]:
    return await service.list_cooked(viewer, recipe_id, cursor=cursor, limit=limit)


@recipes_router.post(
    "/{recipe_id}/cooked",
    operation_id="cooked_create",
    summary='Post "I cooked this"',
    status_code=status.HTTP_201_CREATED,
    response_model=CookedOut,
    responses=problem_responses(400, 401, 404, 422, 429),
    dependencies=[WriteLimit],
)
async def create_cooked(
    recipe_id: uuid.UUID, body: CookedIn, user: AuthUser, service: Service
) -> CookedOut:
    return await service.add_cooked(user, recipe_id, body)


@cooked_router.delete(
    "/{post_id}",
    operation_id="cooked_delete",
    summary='Delete your "I cooked this" post',
    status_code=status.HTTP_204_NO_CONTENT,
    responses=problem_responses(401, 404, 429),
    dependencies=[WriteLimit],
)
async def delete_cooked(post_id: uuid.UUID, user: AuthUser, service: Service) -> None:
    await service.delete_cooked(user, post_id)


# ── Collections ────────────────────────────────────────────────────────────


@collections_router.get(
    "",
    operation_id="collections_list_mine",
    summary="My collections",
    description='Includes the default "Saved" collection. Pass `recipe_id` to learn which '
    "collections contain that recipe (`contains_recipe`).",
    response_model=list[CollectionOut],
    responses=problem_responses(401),
)
async def my_collections(
    user: AuthUser, service: Service, recipe_id: uuid.UUID | None = None
) -> list[CollectionOut]:
    return await service.my_collections(user, recipe_id)


@collections_router.post(
    "",
    operation_id="collections_create",
    summary="Create a collection",
    status_code=status.HTTP_201_CREATED,
    response_model=CollectionOut,
    responses=problem_responses(401, 409, 422, 429),
    dependencies=[WriteLimit],
)
async def create_collection(body: CollectionIn, user: AuthUser, service: Service) -> CollectionOut:
    return await service.create_collection(user, body)


@collections_router.get(
    "/{collection_id}",
    operation_id="collections_get",
    summary="Get a collection",
    response_model=CollectionOut,
    responses=problem_responses(404),
)
async def get_collection(
    collection_id: uuid.UUID, viewer: OptionalUser, service: Service
) -> CollectionOut:
    return await service.get_collection(viewer, collection_id)


@collections_router.patch(
    "/{collection_id}",
    operation_id="collections_update",
    summary="Rename or change a collection",
    response_model=CollectionOut,
    responses=problem_responses(401, 404, 422, 429),
    dependencies=[WriteLimit],
)
async def update_collection(
    collection_id: uuid.UUID, body: CollectionUpdate, user: AuthUser, service: Service
) -> CollectionOut:
    return await service.update_collection(user, collection_id, body)


@collections_router.delete(
    "/{collection_id}",
    operation_id="collections_delete",
    summary="Delete a collection",
    status_code=status.HTTP_204_NO_CONTENT,
    responses=problem_responses(401, 404, 409, 429),
    dependencies=[WriteLimit],
)
async def delete_collection(collection_id: uuid.UUID, user: AuthUser, service: Service) -> None:
    await service.delete_collection(user, collection_id)


@collections_router.get(
    "/{collection_id}/recipes",
    operation_id="collections_recipes",
    summary="Recipes in a collection, most recently added first",
    response_model=Page[RecipeSummary],
    responses=problem_responses(400, 404),
)
async def collection_recipes(
    collection_id: uuid.UUID,
    viewer: OptionalUser,
    service: Service,
    recipes: Recipes,
    cursor: str | None = None,
    limit: Limit_ = DEFAULT_LIMIT,
) -> Page[RecipeSummary]:
    ids, next_cursor = await service.collection_recipe_ids(
        viewer, collection_id, cursor=cursor, limit=limit
    )
    return await recipes.by_ids(viewer, ids, next_cursor)


@collections_router.post(
    "/{collection_id}/items/{recipe_id}",
    operation_id="collections_add_item",
    summary="Add a recipe to a collection",
    response_model=CollectionOut,
    responses=problem_responses(401, 404, 429),
    dependencies=[WriteLimit],
)
async def add_item(
    collection_id: uuid.UUID, recipe_id: uuid.UUID, user: AuthUser, service: Service
) -> CollectionOut:
    return await service.set_collection_item(user, collection_id, recipe_id, True)


@collections_router.delete(
    "/{collection_id}/items/{recipe_id}",
    operation_id="collections_remove_item",
    summary="Remove a recipe from a collection",
    response_model=CollectionOut,
    responses=problem_responses(401, 404, 429),
    dependencies=[WriteLimit],
)
async def remove_item(
    collection_id: uuid.UUID, recipe_id: uuid.UUID, user: AuthUser, service: Service
) -> CollectionOut:
    return await service.set_collection_item(user, collection_id, recipe_id, False)


# ── Cooking sessions ───────────────────────────────────────────────────────


@cooking_router.get(
    "/{recipe_id}",
    operation_id="cooking_sessions_get",
    summary="Your saved cooking progress for a recipe",
    response_model=CookingSessionOut,
    responses=problem_responses(401, 404),
)
async def get_cooking_session(
    recipe_id: uuid.UUID, user: AuthUser, service: Service
) -> CookingSessionOut:
    return await service.get_cooking_session(user, recipe_id)


@cooking_router.put(
    "/{recipe_id}",
    operation_id="cooking_sessions_put",
    summary="Save your cooking progress (resume on any device)",
    response_model=CookingSessionOut,
    responses=problem_responses(401, 404, 422, 429),
    dependencies=[Depends(rate_limit(COOKING))],
)
async def put_cooking_session(
    recipe_id: uuid.UUID, body: CookingSessionIn, user: AuthUser, service: Service
) -> CookingSessionOut:
    return await service.put_cooking_session(user, recipe_id, body)


@cooking_router.delete(
    "/{recipe_id}",
    operation_id="cooking_sessions_delete",
    summary="Forget your cooking progress for a recipe",
    status_code=status.HTTP_204_NO_CONTENT,
    responses=problem_responses(401, 429),
    dependencies=[Depends(rate_limit(COOKING))],
)
async def delete_cooking_session(recipe_id: uuid.UUID, user: AuthUser, service: Service) -> None:
    await service.delete_cooking_session(user, recipe_id)


# ── Notifications ──────────────────────────────────────────────────────────


@notifications_router.get(
    "",
    operation_id="notifications_list",
    summary="Your notifications, newest first",
    response_model=Page[NotificationOut],
    responses=problem_responses(400, 401),
)
async def list_notifications(
    user: AuthUser, service: Service, cursor: str | None = None, limit: Limit_ = DEFAULT_LIMIT
) -> Page[NotificationOut]:
    return await service.notifications(user, cursor=cursor, limit=limit)


@notifications_router.get(
    "/unread-count",
    operation_id="notifications_unread_count",
    summary="How many notifications you have not read",
    response_model=UnreadCount,
    responses=problem_responses(401),
)
async def unread_count(user: AuthUser, service: Service) -> UnreadCount:
    return await service.unread_count(user)


@notifications_router.get(
    "/settings",
    operation_id="notifications_settings_get",
    summary="Which notifications you get",
    response_model=NotificationSettings,
    responses=problem_responses(401),
)
async def get_notification_settings(user: AuthUser, service: Service) -> NotificationSettings:
    return await service.notification_settings(user)


@notifications_router.put(
    "/settings",
    operation_id="notifications_settings_put",
    summary="Choose which notifications you get",
    description="Replaces your settings. A type you turn off is no longer added to your list; "
    "notifications you already have stay.",
    response_model=NotificationSettings,
    responses=problem_responses(401, 422, 429),
    dependencies=[WriteLimit],
)
async def put_notification_settings(
    body: NotificationSettings, user: AuthUser, service: Service
) -> NotificationSettings:
    return await service.update_notification_settings(user, body)


@notifications_router.post(
    "/read",
    operation_id="notifications_mark_read",
    summary="Mark notifications as read",
    response_model=UnreadCount,
    responses=problem_responses(401, 422, 429),
    dependencies=[WriteLimit],
)
async def mark_read(body: NotificationsReadIn, user: AuthUser, service: Service) -> UnreadCount:
    return await service.mark_read(user, body.ids)


# ── Reactions ──────────────────────────────────────────────────────────────


@reactions_router.put(
    "/{target_type}/{target_id}",
    operation_id="reactions_set",
    summary="React with an emoji",
    description="One reaction per person per item: a new emoji replaces your old one.",
    response_model=ReactionSummary,
    responses=problem_responses(401, 404, 422, 429),
    dependencies=[WriteLimit],
)
async def set_reaction(
    target_type: ReactionTarget,
    target_id: uuid.UUID,
    body: ReactionIn,
    user: AuthUser,
    service: Service,
) -> ReactionSummary:
    return await service.react(user, target_type, target_id, body.emoji)


@reactions_router.delete(
    "/{target_type}/{target_id}",
    operation_id="reactions_remove",
    summary="Remove your reaction",
    response_model=ReactionSummary,
    responses=problem_responses(401, 404, 429),
    dependencies=[WriteLimit],
)
async def remove_reaction(
    target_type: ReactionTarget, target_id: uuid.UUID, user: AuthUser, service: Service
) -> ReactionSummary:
    return await service.react(user, target_type, target_id, None)


# ── Swipe ("מה בא לי?") ────────────────────────────────────────────────────


@swipe_router.get(
    "/deck",
    operation_id="swipe_deck",
    summary="Cards to swipe on",
    description=(
        "Public recipes you haven't decided on yet, popular and fresh first, shuffled a little. "
        "Signed in, it leaves out your own recipes, what you saved and what you skipped in the "
        "last 30 days. Signed out, pass the ids you've already seen in `exclude`."
    ),
    response_model=SwipeDeck,
    responses=problem_responses(422, 429),
    dependencies=[Depends(rate_limit(DECKS))],
)
async def swipe_deck(
    viewer: OptionalUser,
    recipes: Recipes,
    limit: Annotated[int, Query(ge=1, le=50)] = 20,
    category: Annotated[str | None, Query(max_length=64)] = None,
    diet: Annotated[list[str] | None, Query(max_length=8)] = None,
    difficulty: Difficulty | None = None,
    max_minutes: Annotated[int | None, Query(ge=1, le=1440)] = None,
    exclude: Annotated[list[uuid.UUID] | None, Query(max_length=MAX_DECK_EXCLUDE)] = None,
) -> SwipeDeck:
    q = SearchQuery(
        category=category,
        diet=diet or [],
        difficulty=difficulty,
        max_minutes=max_minutes,
        limit=limit,
    )
    return await recipes.swipe_deck(viewer, q, exclude=exclude or [])


@swipe_router.put(
    "/decisions/{recipe_id}",
    operation_id="swipe_decide",
    summary="Swipe a recipe: save (right) or skip (left)",
    description="A save also adds the recipe to your default collection.",
    response_model=SwipeDecision,
    responses=problem_responses(401, 404, 422, 429),
    dependencies=[Depends(rate_limit(SWIPES))],
)
async def swipe_decide(
    recipe_id: uuid.UUID, body: SwipeDecisionIn, user: AuthUser, service: Service
) -> SwipeDecision:
    return await service.swipe(user, recipe_id, body.action)


@swipe_router.delete(
    "/decisions/{recipe_id}",
    operation_id="swipe_undo",
    summary="Undo a swipe",
    description="Undoing a save removes the recipe from your collections again.",
    status_code=status.HTTP_204_NO_CONTENT,
    responses=problem_responses(401, 404, 429),
    dependencies=[Depends(rate_limit(SWIPES))],
)
async def swipe_undo(recipe_id: uuid.UUID, user: AuthUser, service: Service) -> None:
    await service.undo_swipe(user, recipe_id)


# ── Reports ────────────────────────────────────────────────────────────────


@reports_router.post(
    "",
    operation_id="reports_create",
    summary="Report a recipe, comment, user or post",
    description="Reporting the same thing twice returns the open report.",
    status_code=status.HTTP_201_CREATED,
    response_model=ReportOut,
    responses=problem_responses(401, 404, 422, 429),
    dependencies=[Depends(rate_limit(REPORTS))],
)
async def create_report(body: ReportIn, user: AuthUser, service: Service) -> ReportOut:
    return await service.report(user, body)


routers = [
    users_router,
    recipes_router,
    comments_router,
    cooked_router,
    collections_router,
    cooking_router,
    notifications_router,
    reports_router,
    reactions_router,
    swipe_router,
]
