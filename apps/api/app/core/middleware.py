"""Pure-ASGI middleware: request id + access log, security headers, body size limit, empty query
values.

Pure ASGI (instead of BaseHTTPMiddleware) keeps streaming and contextvars working.
"""

import re
import time
from typing import Final
from urllib.parse import parse_qsl, urlencode

import structlog
from starlette.datastructures import MutableHeaders
from starlette.requests import Request
from starlette.responses import JSONResponse
from starlette.types import ASGIApp, Message, Receive, Scope, Send

from app.core.errors import PayloadTooLargeError, problem_response, render_unhandled
from app.core.ids import new_id
from app.core.logging import get_logger
from app.core.request_context import reset_request_id, set_request_id

REQUEST_ID_HEADER: Final = "x-request-id"
_VALID_REQUEST_ID = re.compile(r"^[A-Za-z0-9._-]{8,128}$")
# Which app made the request, e.g. "android/0.1.14+14", for usage stats by platform and version.
# Anything that does not match is logged as "other", so the metrics stay low-cardinality.
CLIENT_HEADER: Final = "x-crispi-client"
_VALID_CLIENT = re.compile(r"(android|ios|web)/(\d{1,3}\.\d{1,3}\.\d{1,4}(?:\+\d{1,6})?|dev)")

access_log = get_logger("crispai.access")


class RequestContextMiddleware:
    """Assigns a request id, binds it to logs, echoes it back, and writes the access log."""

    def __init__(self, app: ASGIApp) -> None:
        self.app = app

    async def __call__(self, scope: Scope, receive: Receive, send: Send) -> None:
        if scope["type"] != "http":
            await self.app(scope, receive, send)
            return

        client, app_version = parse_client(
            _header(scope, CLIENT_HEADER), _header(scope, "user-agent")
        )
        incoming = _header(scope, REQUEST_ID_HEADER)
        request_id = incoming if incoming and _VALID_REQUEST_ID.match(incoming) else new_id().hex
        token = set_request_id(request_id)
        structlog.contextvars.bind_contextvars(request_id=request_id)

        start = time.perf_counter()
        status_code = 500
        response_started = False

        async def send_wrapper(message: Message) -> None:
            nonlocal status_code, response_started
            if message["type"] == "http.response.start":
                response_started = True
                status_code = message["status"]
                MutableHeaders(scope=message)[REQUEST_ID_HEADER] = request_id
            await send(message)

        try:
            await self.app(scope, receive, send_wrapper)
        except Exception as exc:
            # Rendered here (not by Starlette's outer ServerErrorMiddleware) so the
            # response and the error log still carry the request id.
            if response_started:
                raise
            response = render_unhandled(Request(scope), exc)
            await response(scope, receive, send_wrapper)
        finally:
            route = scope.get("route")
            access_log.info(
                "request",
                method=scope["method"],
                path=scope["path"],
                route=getattr(route, "path", None),
                status=status_code,
                duration_ms=round((time.perf_counter() - start) * 1000, 2),
                client=client,
                app_version=app_version,
            )
            structlog.contextvars.unbind_contextvars("request_id")
            reset_request_id(token)


def parse_client(value: str | None, user_agent: str | None = None) -> tuple[str, str]:
    """`("android", "0.1.14")` from `"android/0.1.14+14"`; `("other", "")` for anything else.

    The build number after "+" is dropped: the version name already identifies a release.
    Android builds from before the header say only `Dart/<sdk> (dart:io)` in their User-Agent;
    they count as Android with no version, since the app is the only Dart client.
    """
    match = _VALID_CLIENT.fullmatch(value or "")
    if match:
        return match.group(1), match.group(2).split("+", 1)[0]
    if (user_agent or "").startswith("Dart/"):
        return "android", ""
    return "other", ""


_SECURITY_HEADERS: Final = {
    "x-content-type-options": "nosniff",
    "referrer-policy": "strict-origin-when-cross-origin",
    "x-frame-options": "DENY",
    "cross-origin-opener-policy": "same-origin",
}
_HSTS: Final = "max-age=63072000; includeSubDomains"


class SecurityHeadersMiddleware:
    def __init__(self, app: ASGIApp, *, hsts: bool) -> None:
        self.app = app
        self.hsts = hsts

    async def __call__(self, scope: Scope, receive: Receive, send: Send) -> None:
        if scope["type"] != "http":
            await self.app(scope, receive, send)
            return

        async def send_wrapper(message: Message) -> None:
            if message["type"] == "http.response.start":
                headers = MutableHeaders(scope=message)
                for key, value in _SECURITY_HEADERS.items():
                    headers.setdefault(key, value)
                if self.hsts:
                    headers.setdefault("strict-transport-security", _HSTS)
            await send(message)

        await self.app(scope, receive, send_wrapper)


class BodySizeLimitMiddleware:
    """Rejects request bodies over `max_bytes` with a Problem Details 413.

    A declared `Content-Length` is checked before the app runs. For streamed (chunked)
    bodies, reading stops at the limit and whatever the app answers is replaced by a 413.
    Large media never passes through the API: clients upload to presigned URLs.
    """

    def __init__(
        self,
        app: ASGIApp,
        *,
        max_bytes: int,
        overrides: tuple[tuple[str, int], ...] = (),
    ) -> None:
        self.app = app
        self.max_bytes = max_bytes
        self.overrides = overrides  # (path prefix, limit) for routes that take files

    def _limit(self, path: str) -> int:
        for prefix, limit in self.overrides:
            if path.startswith(prefix):
                return limit
        return self.max_bytes

    async def __call__(self, scope: Scope, receive: Receive, send: Send) -> None:
        if scope["type"] != "http":
            await self.app(scope, receive, send)
            return

        max_bytes = self._limit(scope["path"])
        declared = _header(scope, "content-length")
        if declared is not None and declared.isdigit() and int(declared) > max_bytes:
            await _too_large(scope)(scope, receive, send)
            return

        received = 0
        exceeded = False

        async def limited_receive() -> Message:
            nonlocal received, exceeded
            if exceeded:
                return {"type": "http.disconnect"}
            message = await receive()
            if message["type"] == "http.request":
                received += len(message.get("body", b""))
                if received > max_bytes:
                    exceeded = True
                    # End the body early; the app's response is discarded below.
                    return {"type": "http.request", "body": b"", "more_body": False}
            return message

        replaced = False

        async def guarded_send(message: Message) -> None:
            nonlocal replaced
            if not exceeded:
                await send(message)
            elif not replaced and message["type"] == "http.response.start":
                replaced = True
                await _too_large(scope)(scope, receive, send)

        await self.app(scope, limited_receive, guarded_send)


def _too_large(scope: Scope) -> JSONResponse:
    return problem_response(
        Request(scope),
        status=PayloadTooLargeError.status,
        code=PayloadTooLargeError.code,
        title=PayloadTooLargeError.title,
    )


def _header(scope: Scope, name: str) -> str | None:
    target = name.encode("latin-1")
    for key, value in scope.get("headers", []):
        if key == target:
            decoded: str = value.decode("latin-1")
            return decoded
    return None


class DropEmptyQueryParamsMiddleware:
    """Treats `?name=` as if `name` were not sent at all.

    The generated Dart client sends every optional query parameter, writing a missing one as an
    empty value (`/v1/collections?recipe_id=`). FastAPI then tries to read "" as a UUID, number
    or enum and answers 422, so the Android app's Saved tab failed on every load.
    """

    def __init__(self, app: ASGIApp) -> None:
        self.app = app

    async def __call__(self, scope: Scope, receive: Receive, send: Send) -> None:
        if scope["type"] == "http" and (raw := scope.get("query_string", b"")):
            pairs = parse_qsl(raw.decode("latin-1"), keep_blank_values=True)
            kept = [(k, v) for k, v in pairs if v != ""]
            if len(kept) != len(pairs):
                scope = {**scope, "query_string": urlencode(kept).encode("latin-1")}
        await self.app(scope, receive, send)
