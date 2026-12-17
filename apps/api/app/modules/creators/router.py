"""Verified badges: the account's own request under /v1/me, staff review under /v1/admin."""

import uuid
from typing import Annotated

from fastapi import APIRouter, Depends, Query, Request, status

from app.core.auth_deps import AuthUser, CurrentUser, VerifiedUser, require_staff
from app.core.errors import problem_responses
from app.db.session import SessionDep
from app.modules.creators.schemas import (
    AdminVerification,
    AdminVerificationPage,
    AdminVerificationQueue,
    ApproveVerificationIn,
    MyVerification,
    RejectVerificationIn,
    RevokeVerificationIn,
    VerificationRequestIn,
)
from app.modules.creators.service import CreatorVerificationService
from app.modules.moderation.audit import RequestMeta

me_router = APIRouter(prefix="/me", tags=["me"])
admin_router = APIRouter(prefix="/admin", tags=["admin"])

Staff = Annotated[CurrentUser, Depends(require_staff())]
STAFF_ERRORS = (401, 403)


def get_service(request: Request, session: SessionDep) -> CreatorVerificationService:
    return CreatorVerificationService(session=session, settings=request.app.state.settings)


Service = Annotated[CreatorVerificationService, Depends(get_service)]


@me_router.get(
    "/verification",
    operation_id="me_verification_get",
    summary="Your badge, the checks for asking for one, and your latest request",
    response_model=MyVerification,
    responses=problem_responses(401),
)
async def get_my_verification(viewer: AuthUser, service: Service) -> MyVerification:
    return await service.mine(viewer)


@me_router.post(
    "/verification",
    operation_id="me_verification_request",
    summary="Ask for a verified badge",
    description="The account must pass every check in `checks`. The answer carries a "
    "`proof_code`: put it in the bio of one of the linked accounts until staff decide. "
    "One request can wait at a time.",
    response_model=MyVerification,
    status_code=status.HTTP_201_CREATED,
    responses=problem_responses(401, 403, 409, 422),
)
async def request_verification(
    body: VerificationRequestIn, viewer: VerifiedUser, service: Service
) -> MyVerification:
    return await service.ask(viewer, body)


@me_router.delete(
    "/verification",
    operation_id="me_verification_withdraw",
    summary="Withdraw your waiting request",
    response_model=MyVerification,
    responses=problem_responses(401, 404),
)
async def withdraw_verification(viewer: AuthUser, service: Service) -> MyVerification:
    return await service.withdraw(viewer)


@admin_router.get(
    "/verifications",
    operation_id="admin_verifications_list",
    summary="Badge requests",
    description="`pending` (the default) lists oldest first. Decided queues list newest first.",
    response_model=AdminVerificationPage,
    responses=problem_responses(*STAFF_ERRORS, 422),
)
async def list_verifications(
    staff: Staff,
    service: Service,
    queue: AdminVerificationQueue = AdminVerificationQueue.PENDING,
    page: Annotated[int, Query(ge=1, le=10_000)] = 1,
    page_size: Annotated[int, Query(ge=1, le=100)] = 25,
) -> AdminVerificationPage:
    return await service.queue(queue, page, page_size)


@admin_router.get(
    "/verifications/{verification_id}",
    operation_id="admin_verifications_get",
    summary="One badge request with the account's numbers",
    response_model=AdminVerification,
    responses=problem_responses(*STAFF_ERRORS, 404),
)
async def get_verification(
    verification_id: uuid.UUID, staff: Staff, service: Service
) -> AdminVerification:
    return await service.get(verification_id)


@admin_router.post(
    "/verifications/{verification_id}/approve",
    operation_id="admin_verifications_approve",
    summary="Grant the badge",
    description="`kind` can change the badge from the one asked for. The account is told.",
    response_model=AdminVerification,
    responses=problem_responses(*STAFF_ERRORS, 404, 409, 422),
)
async def approve_verification(
    verification_id: uuid.UUID,
    body: ApproveVerificationIn,
    request: Request,
    staff: Staff,
    service: Service,
) -> AdminVerification:
    return await service.approve(
        staff, RequestMeta.from_request(request), verification_id, body.kind, body.note
    )


@admin_router.post(
    "/verifications/{verification_id}/reject",
    operation_id="admin_verifications_reject",
    summary="Turn a request down",
    description="The note is shown to the account.",
    response_model=AdminVerification,
    responses=problem_responses(*STAFF_ERRORS, 404, 409, 422),
)
async def reject_verification(
    verification_id: uuid.UUID,
    body: RejectVerificationIn,
    request: Request,
    staff: Staff,
    service: Service,
) -> AdminVerification:
    return await service.reject(
        staff, RequestMeta.from_request(request), verification_id, body.note
    )


@admin_router.post(
    "/users/{user_id}/verification/revoke",
    operation_id="admin_verifications_revoke",
    summary="Take a badge away",
    description="The note is shown to the account.",
    status_code=status.HTTP_204_NO_CONTENT,
    responses=problem_responses(*STAFF_ERRORS, 404, 409, 422),
)
async def revoke_verification(
    user_id: uuid.UUID,
    body: RevokeVerificationIn,
    request: Request,
    staff: Staff,
    service: Service,
) -> None:
    await service.revoke(staff, RequestMeta.from_request(request), user_id, body.note)
