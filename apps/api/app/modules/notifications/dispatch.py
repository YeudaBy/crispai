"""Turn one event into notifications on each channel the recipient chose.

The in-app row is written in the caller's transaction; push and email go through the outbox,
so they are sent only if that transaction commits.
"""

import uuid
from datetime import datetime, time, timedelta
from typing import Any
from zoneinfo import ZoneInfo

from pydantic import ValidationError
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.ids import new_id
from app.modules.jobs.outbox import enqueue
from app.modules.notifications import texts
from app.modules.social.models import Notification, NotificationType, UserPreferences
from app.modules.social.schemas import NotificationSettings, QuietHours
from app.modules.users.models import User

PUSH_JOB = "notifications.push"
EMAIL_JOB = "notifications.email"
ANNOUNCEMENT_JOB = "announcements.fanout"


def load_settings(stored: dict[str, Any] | None) -> NotificationSettings:
    """Stored settings with defaults filled in. Unreadable settings fall back to the defaults."""
    try:
        return NotificationSettings.model_validate(stored or {})
    except ValidationError:
        return NotificationSettings()


def merge_settings(stored: dict[str, Any] | None, update: NotificationSettings) -> dict[str, Any]:
    """Replace only the groups the client sent, so an older client that knows only `in_app`
    does not reset push, email or announcement choices."""
    merged = load_settings(stored).model_dump(mode="json")
    merged.update(update.model_dump(mode="json", include=update.model_fields_set))
    return merged


def channel_on(settings: NotificationSettings, channel: str, type_: NotificationType) -> bool:
    group = getattr(settings, channel)
    return bool(getattr(group, type_.value, False))


def quiet_delay(quiet: QuietHours, at: datetime) -> timedelta | None:
    """How long until quiet hours end, or None when a push may go now."""
    if not quiet.enabled or quiet.start == quiet.end:
        return None
    local = at.astimezone(ZoneInfo(quiet.time_zone))
    start = time.fromisoformat(quiet.start)
    end = time.fromisoformat(quiet.end)
    now_t = local.time()
    inside = (start <= now_t < end) if start < end else (now_t >= start or now_t < end)
    if not inside:
        return None
    end_at = local.replace(hour=end.hour, minute=end.minute, second=0, microsecond=0)
    if end_at <= local:
        end_at += timedelta(days=1)
    return end_at - local


async def notify(
    session: AsyncSession,
    user_id: uuid.UUID,
    type_: NotificationType,
    actor_id: uuid.UUID | None,
    *,
    entity_type: str | None = None,
    entity_id: uuid.UUID | None = None,
    data: dict[str, Any] | None = None,
) -> None:
    """Notify `user_id` about something `actor_id` did, on the channels they chose."""
    if actor_id is not None and user_id == actor_id:
        return
    data = data or {}
    settings = load_settings(
        await session.scalar(
            select(UserPreferences.notification_settings).where(UserPreferences.user_id == user_id)
        )
    )
    if type_ is NotificationType.SYSTEM or channel_on(settings, "in_app", type_):
        session.add(
            Notification(
                id=new_id(),
                user_id=user_id,
                type=type_,
                actor_id=actor_id,
                entity_type=entity_type,
                entity_id=entity_id,
                data=data,
            )
        )
    if type_ is NotificationType.SYSTEM:
        return
    push = channel_on(settings, "push", type_)
    email = channel_on(settings, "email", type_)
    if not (push or email):
        return
    actor = await session.get(User, actor_id) if actor_id is not None else None
    message = texts.for_notification(
        type_,
        actor_name=actor.display_name if actor else None,
        actor_handle=actor.handle if actor else None,
        entity_type=entity_type,
        entity_id=str(entity_id) if entity_id else None,
        data=data,
    )
    payload = {"user_id": str(user_id), "message": message.as_payload(), "kind": "notification"}
    if push:
        enqueue(session, PUSH_JOB, payload)
    if email:
        enqueue(session, EMAIL_JOB, payload)
