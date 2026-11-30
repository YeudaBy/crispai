import uuid
from typing import Annotated

from fastapi import APIRouter, Depends, Query, Request, status

from app.core.auth_deps import AuthUser, Public
from app.core.errors import (
    ForbiddenError,
    NotFoundError,
    PayloadTooLargeError,
    problem_responses,
)
from app.core.rate_limit import Limit, rate_limit
from app.db.session import SessionDep
from app.modules.media.schemas import MediaOut, UploadRequest, UploadTicket
from app.modules.media.service import MediaService
from app.modules.media.storage import LocalStorage

router = APIRouter(prefix="/media", tags=["media"])

UPLOADS = Limit("media_uploads", 60, 3600)


def get_service(request: Request, session: SessionDep) -> MediaService:
    state = request.app.state
    return MediaService(session=session, settings=state.settings, storage=state.storage)


Service = Annotated[MediaService, Depends(get_service)]


@router.post(
    "/uploads",
    operation_id="media_create_upload",
    summary="Start an image upload",
    description="Returns a short-lived URL. PUT the file there with the given headers, then call "
    "`POST /media/{media_id}/complete`. JPEG, PNG and WebP up to 15 MB.",
    status_code=status.HTTP_201_CREATED,
    response_model=UploadTicket,
    responses=problem_responses(401, 413, 422, 429),
    dependencies=[Depends(rate_limit(UPLOADS))],
)
async def create_upload(body: UploadRequest, user: AuthUser, service: Service) -> UploadTicket:
    return await service.create_upload(user, body)


@router.post(
    "/{media_id}/complete",
    operation_id="media_complete_upload",
    summary="Finish an upload and start processing",
    description="Processing (resizing, metadata stripping) runs in the background; poll "
    "`GET /media/{media_id}` until `status` is `ready` (or `rejected`).",
    response_model=MediaOut,
    responses=problem_responses(401, 404, 409, 413, 422),
)
async def complete_upload(media_id: uuid.UUID, user: AuthUser, service: Service) -> MediaOut:
    return await service.complete(user, media_id)


@router.get(
    "/{media_id}",
    operation_id="media_get",
    summary="Get an uploaded image's status and URLs",
    response_model=MediaOut,
    responses=problem_responses(401, 404),
)
async def get_media(media_id: uuid.UUID, user: AuthUser, service: Service) -> MediaOut:
    return await service.get(user, media_id)


@router.put(
    "/local-upload/{key:path}",
    operation_id="media_local_upload",
    summary="Upload target for the local storage backend (development only)",
    status_code=status.HTTP_204_NO_CONTENT,
    include_in_schema=False,
    dependencies=[Public],
)
async def local_upload(
    key: str,
    request: Request,
    expires: Annotated[int, Query()],
    size: Annotated[int, Query()],
    sig: Annotated[str, Query()],
) -> None:
    storage = request.app.state.storage
    if not isinstance(storage, LocalStorage):
        raise NotFoundError()
    content_type = request.headers.get("content-type", "")
    if not storage.verify_upload(key, expires, content_type, size, sig):
        raise ForbiddenError("The upload link is invalid or expired.", code="invalid_upload_link")
    data = bytearray()
    async for chunk in request.stream():
        data += chunk
        if len(data) > size:
            raise PayloadTooLargeError(code="file_too_large")
    await storage.write(key, bytes(data), content_type=content_type)
