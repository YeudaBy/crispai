from fastapi import APIRouter, Request, status

from app.core.auth_deps import AuthUser, Public
from app.core.errors import problem_responses
from app.db.session import SessionDep
from app.modules.users import service
from app.modules.users.schemas import Me, MeUpdate, UserProfile

me_router = APIRouter(prefix="/me", tags=["me"])
users_router = APIRouter(prefix="/users", tags=["users"])


@me_router.get(
    "",
    operation_id="me_get",
    summary="Get my account",
    response_model=Me,
    responses=problem_responses(401),
)
async def get_me(user: AuthUser, session: SessionDep, request: Request) -> Me:
    return await service.get_me(session, request.app.state.settings, user)


@me_router.patch(
    "",
    operation_id="me_update",
    summary="Update my profile and preferences",
    response_model=Me,
    responses=problem_responses(401, 409, 422),
)
async def update_me(body: MeUpdate, user: AuthUser, session: SessionDep, request: Request) -> Me:
    return await service.update_me(session, request.app.state.settings, user, body)


@me_router.delete(
    "",
    operation_id="me_delete",
    summary="Delete my account",
    description="Content disappears immediately; personal data is purged after 30 days.",
    status_code=status.HTTP_204_NO_CONTENT,
    responses=problem_responses(401),
)
async def delete_me(user: AuthUser, session: SessionDep) -> None:
    await service.delete_me(session, user)


@users_router.get(
    "/{handle}",
    operation_id="users_get",
    summary="Get a public profile by handle",
    response_model=UserProfile,
    responses=problem_responses(404),
    dependencies=[Public],
)
async def get_user(handle: str, session: SessionDep, request: Request) -> UserProfile:
    return await service.get_profile_by_handle(session, request.app.state.settings, handle)
