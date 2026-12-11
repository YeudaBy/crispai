"""Domain errors and their mapping to RFC 9457 Problem Details responses.

Services raise `AppError` subclasses; routers never build error responses by hand.
"""

from collections.abc import Sequence
from http import HTTPStatus
from typing import Any, ClassVar

from fastapi import FastAPI, Request
from fastapi.encoders import jsonable_encoder
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from pydantic import BaseModel, ConfigDict, Field
from starlette.exceptions import HTTPException as StarletteHTTPException

from app.core.logging import get_logger
from app.core.request_context import get_request_id

PROBLEM_CONTENT_TYPE = "application/problem+json"
PROBLEM_TYPE_BASE = "https://crispai.app/problems/"

log = get_logger(__name__)


# ── Schemas (documented in OpenAPI) ─────────────────────────────────────────


class FieldError(BaseModel):
    model_config = ConfigDict(frozen=True)

    loc: list[str | int] = Field(
        description="Path to the invalid value.", examples=[["body", "title"]]
    )
    code: str = Field(
        description="Stable machine-readable error code.", examples=["string_too_short"]
    )
    message: str = Field(description="Human-readable message (English).")
    ctx: dict[str, Any] | None = Field(default=None, description="Constraint details.")


class Problem(BaseModel):
    """RFC 9457 Problem Details, extended with `code`, `request_id` and `errors`."""

    model_config = ConfigDict(frozen=True)

    type: str = Field(examples=["https://crispai.app/problems/not-found"])
    title: str = Field(examples=["Not found"])
    status: int = Field(examples=[404])
    detail: str | None = None
    instance: str | None = Field(default=None, examples=["/v1/recipes/0193..."])
    code: str = Field(description="Stable machine-readable error code.", examples=["not_found"])
    request_id: str | None = None
    errors: list[FieldError] | None = None


# ── Exceptions ──────────────────────────────────────────────────────────────


class AppError(Exception):
    """Base class for errors that map to a Problem Details response."""

    status: ClassVar[int] = HTTPStatus.INTERNAL_SERVER_ERROR
    code: ClassVar[str] = "internal_error"
    title: ClassVar[str] = "Internal server error"

    def __init__(
        self,
        detail: str | None = None,
        *,
        code: str | None = None,
        errors: Sequence[FieldError] | None = None,
        headers: dict[str, str] | None = None,
        extra: dict[str, Any] | None = None,
    ) -> None:
        super().__init__(detail or self.title)
        self.detail = detail
        # A more specific, stable code than the class default (e.g. "email_taken").
        self.error_code = code or self.code
        self.errors = list(errors) if errors else None
        self.headers = headers
        self.extra = extra or {}


class BadRequestError(AppError):
    status = HTTPStatus.BAD_REQUEST
    code = "bad_request"
    title = "Bad request"


class UnauthorizedError(AppError):
    status = HTTPStatus.UNAUTHORIZED
    code = "unauthorized"
    title = "Authentication required"


class ForbiddenError(AppError):
    status = HTTPStatus.FORBIDDEN
    code = "forbidden"
    title = "Forbidden"


class NotFoundError(AppError):
    status = HTTPStatus.NOT_FOUND
    code = "not_found"
    title = "Not found"


class ConflictError(AppError):
    status = HTTPStatus.CONFLICT
    code = "conflict"
    title = "Conflict"


class PreconditionFailedError(AppError):
    status = HTTPStatus.PRECONDITION_FAILED
    code = "precondition_failed"
    title = "Precondition failed"


class PreconditionRequiredError(AppError):
    status = HTTPStatus.PRECONDITION_REQUIRED
    code = "precondition_required"
    title = "Precondition required"


class PayloadTooLargeError(AppError):
    status = HTTPStatus.REQUEST_ENTITY_TOO_LARGE
    code = "payload_too_large"
    title = "Payload too large"


class ValidationFailedError(AppError):
    status = HTTPStatus.UNPROCESSABLE_ENTITY
    code = "validation_error"
    title = "Validation failed"


class RateLimitedError(AppError):
    status = HTTPStatus.TOO_MANY_REQUESTS
    code = "rate_limited"
    title = "Too many requests"


class ServiceUnavailableError(AppError):
    status = HTTPStatus.SERVICE_UNAVAILABLE
    code = "service_unavailable"
    title = "Service unavailable"


# ── Rendering ───────────────────────────────────────────────────────────────


def _slug(code: str) -> str:
    return code.replace("_", "-")


def problem_response(
    request: Request,
    *,
    status: int,
    code: str,
    title: str,
    detail: str | None = None,
    errors: Sequence[FieldError] | None = None,
    headers: dict[str, str] | None = None,
    extra: dict[str, Any] | None = None,
) -> JSONResponse:
    problem = Problem(
        type=PROBLEM_TYPE_BASE + _slug(code),
        title=title,
        status=status,
        detail=detail,
        instance=request.url.path,
        code=code,
        request_id=get_request_id(),
        errors=list(errors) if errors else None,
    )
    body = problem.model_dump(mode="json", exclude_none=True)
    if extra:
        body.update(jsonable_encoder(extra))
    return JSONResponse(body, status_code=status, headers=headers, media_type=PROBLEM_CONTENT_TYPE)


_HTTP_STATUS_CODES: dict[int, str] = {
    400: "bad_request",
    401: "unauthorized",
    403: "forbidden",
    404: "not_found",
    405: "method_not_allowed",
    406: "not_acceptable",
    409: "conflict",
    413: "payload_too_large",
    415: "unsupported_media_type",
    429: "rate_limited",
}


async def _handle_app_error(request: Request, exc: Exception) -> JSONResponse:
    assert isinstance(exc, AppError)  # noqa: S101 - registered for AppError only
    if exc.status >= HTTPStatus.INTERNAL_SERVER_ERROR:
        log.error("app_error", code=exc.error_code, exc_info=exc)
    return problem_response(
        request,
        status=exc.status,
        code=exc.error_code,
        title=exc.title,
        detail=exc.detail,
        errors=exc.errors,
        headers=exc.headers,
        extra=exc.extra,
    )


async def _handle_http_exception(request: Request, exc: Exception) -> JSONResponse:
    assert isinstance(exc, StarletteHTTPException)  # noqa: S101
    status = exc.status_code
    phrase = HTTPStatus(status).phrase if status in HTTPStatus._value2member_map_ else "Error"
    code = _HTTP_STATUS_CODES.get(status, "http_error")
    detail = exc.detail if isinstance(exc.detail, str) and exc.detail != phrase else None
    return problem_response(
        request,
        status=status,
        code=code,
        title=phrase,
        detail=detail,
        headers=dict(exc.headers) if exc.headers else None,
    )


async def _handle_validation_error(request: Request, exc: Exception) -> JSONResponse:
    assert isinstance(exc, RequestValidationError)  # noqa: S101
    errors = [
        FieldError(
            loc=list(err.get("loc", ())),
            code=str(err.get("type", "invalid")),
            message=str(err.get("msg", "Invalid value.")),
            ctx=jsonable_encoder(err["ctx"]) if err.get("ctx") else None,
        )
        for err in exc.errors()
    ]
    count = len(errors)
    # Field paths and error codes only: never the submitted values.
    log.info(
        "request_validation_failed",
        path=request.url.path,
        fields=[{"loc": ".".join(str(part) for part in e.loc), "code": e.code} for e in errors],
    )
    return problem_response(
        request,
        status=ValidationFailedError.status,
        code=ValidationFailedError.code,
        title=ValidationFailedError.title,
        detail=f"{count} field{'s are' if count != 1 else ' is'} invalid.",
        errors=errors,
    )


def render_unhandled(request: Request, exc: Exception) -> JSONResponse:
    """Log an unexpected error and return a generic 500 that leaks nothing."""
    log.error("unhandled_exception", exc_info=exc)
    return problem_response(
        request,
        status=HTTPStatus.INTERNAL_SERVER_ERROR,
        code=AppError.code,
        title=AppError.title,
    )


async def _handle_unexpected(request: Request, exc: Exception) -> JSONResponse:
    return render_unhandled(request, exc)


def register_exception_handlers(app: FastAPI) -> None:
    app.add_exception_handler(AppError, _handle_app_error)
    app.add_exception_handler(StarletteHTTPException, _handle_http_exception)
    app.add_exception_handler(RequestValidationError, _handle_validation_error)
    app.add_exception_handler(Exception, _handle_unexpected)


def problem_responses(*statuses: int) -> dict[int | str, dict[str, Any]]:
    """OpenAPI `responses=` entries documenting Problem Details for the given statuses."""
    return {
        status: {
            "model": Problem,
            "description": HTTPStatus(status).phrase,
            "content": {PROBLEM_CONTENT_TYPE: {}},
        }
        for status in statuses
    }
