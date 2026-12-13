"""Push devices, email unsubscribe links, and staff announcements."""

import uuid
from typing import Annotated

from fastapi import APIRouter, Depends, Query, Request, Response, status

from app.core.auth_deps import AuthUser, CurrentUser, Public, require_staff
from app.core.errors import problem_responses
from app.core.rate_limit import Limit, rate_limit
from app.db.session import SessionDep
from app.modules.moderation.audit import RequestMeta
from app.modules.notifications.schemas import (
    AnnouncementAudience,
    AnnouncementIn,
    AnnouncementList,
    AnnouncementOut,
    PushConfig,
    PushDeviceIn,
    PushDeviceList,
    PushDeviceOut,
    PushDeviceRemoveIn,
    UnsubscribeIn,
    UnsubscribeOut,
    UnsubscribeWhat,
)
from app.modules.notifications.service import NotificationsService
from app.modules.users.models import Role

DEVICE_WRITES = Limit("push_devices", 30, 60)
UNSUBSCRIBES = Limit("unsubscribe", 20, 60)
ANNOUNCEMENTS = Limit("announcements", 10, 3600)


def get_service(request: Request, session: SessionDep) -> NotificationsService:
    return NotificationsService(session=session, settings=request.app.state.settings)


Service = Annotated[NotificationsService, Depends(get_service)]
Admin = Annotated[CurrentUser, Depends(require_staff(Role.ADMIN))]

push_router = APIRouter(prefix="/push", tags=["notifications"])
unsubscribe_router = APIRouter(prefix="/notifications", tags=["notifications"])
admin_router = APIRouter(prefix="/admin/announcements", tags=["admin"])


@push_router.get(
    "/config",
    operation_id="push_config",
    summary="Which kinds of push the server can send, and the web push key",
    response_model=PushConfig,
    dependencies=[Public],
)
async def push_config(service: Service, response: Response) -> PushConfig:
    response.headers["Cache-Control"] = "public, max-age=300"
    return service.push_config()


@push_router.get(
    "/devices",
    operation_id="push_devices_list",
    summary="Browsers and phones that get your pushes",
    response_model=PushDeviceList,
    responses=problem_responses(401),
)
async def list_devices(user: AuthUser, service: Service) -> PushDeviceList:
    return await service.devices(user)


@push_router.post(
    "/devices",
    operation_id="push_devices_register",
    summary="Start sending pushes to this browser or phone",
    description="Idempotent: registering a known token again refreshes it. A token registered "
    "by another account moves to yours.",
    response_model=PushDeviceOut,
    responses=problem_responses(400, 401, 422, 429),
    dependencies=[Depends(rate_limit(DEVICE_WRITES))],
)
async def register_device(body: PushDeviceIn, user: AuthUser, service: Service) -> PushDeviceOut:
    return await service.register_device(user, body)


@push_router.post(
    "/devices/remove",
    operation_id="push_devices_remove",
    summary="Stop sending pushes to this browser or phone",
    status_code=status.HTTP_204_NO_CONTENT,
    responses=problem_responses(401, 422, 429),
    dependencies=[Depends(rate_limit(DEVICE_WRITES))],
)
async def remove_device(body: PushDeviceRemoveIn, user: AuthUser, service: Service) -> None:
    await service.remove_device(user, body.token)


@unsubscribe_router.post(
    "/unsubscribe",
    operation_id="notifications_unsubscribe",
    summary="Stop notification or announcement emails with the link from an email",
    response_model=UnsubscribeOut,
    responses=problem_responses(404, 422, 429),
    dependencies=[Public, Depends(rate_limit(UNSUBSCRIBES))],
)
async def unsubscribe(body: UnsubscribeIn, service: Service) -> UnsubscribeOut:
    return await service.unsubscribe(body.token, body.what)


@unsubscribe_router.post(
    "/unsubscribe/one-click",
    operation_id="notifications_unsubscribe_one_click",
    summary="One-click unsubscribe (RFC 8058) for mail apps",
    description="Mail apps POST here from the List-Unsubscribe header. The body is ignored.",
    status_code=status.HTTP_204_NO_CONTENT,
    responses=problem_responses(404, 422, 429),
    dependencies=[Public, Depends(rate_limit(UNSUBSCRIBES))],
)
async def unsubscribe_one_click(
    service: Service,
    token: Annotated[str, Query(min_length=20, max_length=64)],
    what: UnsubscribeWhat = "notifications",
) -> None:
    await service.unsubscribe(token, what)


@admin_router.get(
    "/audience",
    operation_id="admin_announcements_audience",
    summary="How many users each announcement channel reaches",
    response_model=AnnouncementAudience,
    responses=problem_responses(401, 403),
)
async def audience(staff: Admin, service: Service) -> AnnouncementAudience:
    return await service.audience()


@admin_router.get(
    "",
    operation_id="admin_announcements_list",
    summary="Recent announcements, newest first",
    response_model=AnnouncementList,
    responses=problem_responses(401, 403),
)
async def list_announcements(staff: Admin, service: Service) -> AnnouncementList:
    return await service.announcements()


@admin_router.get(
    "/{announcement_id}",
    operation_id="admin_announcements_get",
    summary="One announcement and how far its delivery got",
    response_model=AnnouncementOut,
    responses=problem_responses(401, 403, 404),
)
async def get_announcement(
    announcement_id: uuid.UUID, staff: Admin, service: Service
) -> AnnouncementOut:
    return await service.announcement(announcement_id)


@admin_router.post(
    "",
    operation_id="admin_announcements_create",
    summary="Send an announcement to users who opted in",
    description="Delivery runs in the background; poll the announcement for progress. Each "
    "user gets it only on the chosen channels they opted in to. With `only_me`, it goes to "
    "you alone, on every chosen channel.",
    status_code=status.HTTP_201_CREATED,
    response_model=AnnouncementOut,
    responses=problem_responses(400, 401, 403, 422, 429),
    dependencies=[Depends(rate_limit(ANNOUNCEMENTS))],
)
async def create_announcement(
    body: AnnouncementIn, request: Request, staff: Admin, service: Service
) -> AnnouncementOut:
    return await service.create_announcement(staff, body, RequestMeta.from_request(request))


routers = (push_router, unsubscribe_router, admin_router)
