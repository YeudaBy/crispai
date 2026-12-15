import uuid
from typing import Annotated

from fastapi import APIRouter, Depends, Query, Request

from app.core.auth_deps import OptionalUser
from app.core.errors import UnauthorizedError, problem_responses
from app.core.pagination import DEFAULT_LIMIT, MAX_LIMIT, Page
from app.db.session import SessionDep
from app.modules.activity.schemas import ActivityItem, ActivityScope
from app.modules.activity.service import ActivityService


def get_service(request: Request, session: SessionDep) -> ActivityService:
    return ActivityService(session=session, settings=request.app.state.settings)


Service = Annotated[ActivityService, Depends(get_service)]

activity_router = APIRouter(prefix="/feed", tags=["feed"])
user_activity_router = APIRouter(prefix="/users", tags=["feed"])


@activity_router.get(
    "/activity",
    operation_id="feed_activity",
    summary="What people cooked, published and commented on, newest first",
    description=(
        "`following`: people you follow (sign-in required), plus your own activity. "
        "`everyone`: all members who share their activity. Each member chooses who sees theirs "
        "(`activity_visibility` on `/me`); anonymous activity comes with `actor: null`."
    ),
    response_model=Page[ActivityItem],
    responses=problem_responses(400, 401),
)
async def feed_activity(
    viewer: OptionalUser,
    service: Service,
    scope: ActivityScope = ActivityScope.EVERYONE,
    cursor: str | None = None,
    limit: Annotated[int, Query(ge=1, le=MAX_LIMIT)] = DEFAULT_LIMIT,
) -> Page[ActivityItem]:
    if scope is ActivityScope.FOLLOWING and viewer is None:
        raise UnauthorizedError("Sign in to see people you follow.")
    return await service.feed(viewer, scope, cursor=cursor, limit=limit)


@user_activity_router.get(
    "/{user_id}/activity",
    operation_id="users_activity",
    summary="One member's activity, for their profile page, newest first",
    description=(
        "The member's `activity_visibility` decides who may read it. `public`: everyone. "
        "`followers`: people who follow them, otherwise 403 `activity_followers_only`. "
        "`anonymous`: only the member, otherwise 403 `activity_anonymous`. You always see "
        "your own. Blocked either way reads as 404."
    ),
    response_model=Page[ActivityItem],
    responses=problem_responses(400, 403, 404),
)
async def user_activity(
    user_id: uuid.UUID,
    viewer: OptionalUser,
    service: Service,
    cursor: str | None = None,
    limit: Annotated[int, Query(ge=1, le=MAX_LIMIT)] = DEFAULT_LIMIT,
) -> Page[ActivityItem]:
    return await service.user_feed(viewer, user_id, cursor=cursor, limit=limit)
