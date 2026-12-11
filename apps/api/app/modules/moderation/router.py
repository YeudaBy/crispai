"""Staff-only moderation endpoints under /v1/admin. Every write is audited."""

import uuid
from typing import Annotated

from fastapi import APIRouter, Depends, Query, Request, status

from app.core.auth_deps import CurrentUser, require_staff
from app.core.errors import problem_responses
from app.db.session import SessionDep
from app.modules.moderation.audit import RequestMeta
from app.modules.moderation.schemas import (
    AdminReport,
    AdminReportPage,
    DismissReportIn,
    ReportQueue,
    ResolveReportIn,
    RestoreIn,
)
from app.modules.moderation.service import ModerationService
from app.modules.social.models import ReportTarget

router = APIRouter(prefix="/admin", tags=["admin"])

Staff = Annotated[CurrentUser, Depends(require_staff())]
STAFF_ERRORS = (401, 403)


def get_service(request: Request, session: SessionDep) -> ModerationService:
    return ModerationService(session=session, settings=request.app.state.settings)


Service = Annotated[ModerationService, Depends(get_service)]


@router.get(
    "/reports",
    operation_id="admin_reports_list",
    summary="The moderation queue",
    description="`active` (the default) lists open and in-review reports, oldest first. "
    "Closed queues list newest first.",
    response_model=AdminReportPage,
    responses=problem_responses(*STAFF_ERRORS, 422),
)
async def list_reports(
    staff: Staff,
    service: Service,
    queue: ReportQueue = ReportQueue.ACTIVE,
    target_type: ReportTarget | None = None,
    page: Annotated[int, Query(ge=1, le=10_000)] = 1,
    page_size: Annotated[int, Query(ge=1, le=100)] = 25,
) -> AdminReportPage:
    return await service.list_reports(queue, target_type, page, page_size)


@router.get(
    "/reports/{report_id}",
    operation_id="admin_reports_get",
    summary="One report with the reported content",
    response_model=AdminReport,
    responses=problem_responses(*STAFF_ERRORS, 404),
)
async def get_report(report_id: uuid.UUID, staff: Staff, service: Service) -> AdminReport:
    return await service.get_report(report_id)


@router.post(
    "/reports/{report_id}/claim",
    operation_id="admin_reports_claim",
    summary="Take a report: marks it in review and assigns it to you",
    response_model=AdminReport,
    responses=problem_responses(*STAFF_ERRORS, 404, 409),
)
async def claim_report(
    report_id: uuid.UUID, request: Request, staff: Staff, service: Service
) -> AdminReport:
    return await service.claim(staff, RequestMeta.from_request(request), report_id)


@router.post(
    "/reports/{report_id}/resolve",
    operation_id="admin_reports_resolve",
    summary="Act on a report",
    description="Closes this report and every other waiting report on the same content with "
    "the same note. `hide` also hides the content.",
    response_model=AdminReport,
    responses=problem_responses(*STAFF_ERRORS, 404, 409, 422),
)
async def resolve_report(
    report_id: uuid.UUID,
    body: ResolveReportIn,
    request: Request,
    staff: Staff,
    service: Service,
) -> AdminReport:
    return await service.resolve(
        staff, RequestMeta.from_request(request), report_id, body.action, body.note
    )


@router.post(
    "/reports/{report_id}/dismiss",
    operation_id="admin_reports_dismiss",
    summary="Close a report without acting on it",
    response_model=AdminReport,
    responses=problem_responses(*STAFF_ERRORS, 404, 409, 422),
)
async def dismiss_report(
    report_id: uuid.UUID,
    body: DismissReportIn,
    request: Request,
    staff: Staff,
    service: Service,
) -> AdminReport:
    return await service.dismiss(staff, RequestMeta.from_request(request), report_id, body.note)


@router.post(
    "/moderation/restore",
    operation_id="admin_moderation_restore",
    summary="Show hidden content again",
    status_code=status.HTTP_204_NO_CONTENT,
    responses=problem_responses(*STAFF_ERRORS, 404, 422),
)
async def restore(body: RestoreIn, request: Request, staff: Staff, service: Service) -> None:
    await service.restore(
        staff, RequestMeta.from_request(request), body.target_type, body.target_id, body.reason
    )
