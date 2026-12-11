"""Writes the append-only staff audit log (docs/security.md, product spec § Admin console)."""

import uuid
from dataclasses import dataclass
from typing import Any

from fastapi import Request
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.auth_deps import CurrentUser
from app.core.rate_limit import client_ip
from app.core.request_context import get_request_id
from app.modules.moderation.models import AuditLog


@dataclass(frozen=True, slots=True)
class RequestMeta:
    ip: str | None
    user_agent: str | None
    request_id: str | None

    @classmethod
    def from_request(cls, request: Request) -> "RequestMeta":
        return cls(
            ip=client_ip(request) if request.client else None,
            user_agent=(request.headers.get("user-agent") or "")[:512] or None,
            request_id=get_request_id(),
        )


def record(
    session: AsyncSession,
    actor: CurrentUser,
    meta: RequestMeta,
    *,
    action: str,
    target_type: str | None,
    target_id: uuid.UUID | None,
    before: dict[str, Any] | None = None,
    after: dict[str, Any] | None = None,
) -> None:
    """Add one audit row to the caller's transaction."""
    session.add(
        AuditLog(
            actor_id=actor.id,
            actor_role=actor.role.value,
            action=action,
            target_type=target_type,
            target_id=target_id,
            before=before,
            after=after,
            ip=meta.ip,
            user_agent=meta.user_agent,
            request_id=meta.request_id,
        )
    )
