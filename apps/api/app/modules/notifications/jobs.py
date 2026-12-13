"""Background delivery: pushes, notification emails and announcement fan-out."""

import uuid
from typing import Any
from urllib.parse import urlencode

from sqlalchemy import delete, select, update

from app.core.clock import now
from app.core.ids import new_id
from app.core.logging import get_logger
from app.core.security.tokens import new_opaque_token
from app.modules.emails.templates import render_notice
from app.modules.jobs.outbox import JobContext, enqueue, job
from app.modules.notifications import texts
from app.modules.notifications.dispatch import (
    ANNOUNCEMENT_JOB,
    EMAIL_JOB,
    PUSH_JOB,
    load_settings,
    quiet_delay,
)
from app.modules.notifications.models import Announcement, PushDevice
from app.modules.notifications.push import sender_for
from app.modules.social.models import Notification, NotificationType, UserPreferences
from app.modules.users.models import User, UserStatus

log = get_logger(__name__)

FANOUT_BATCH = 200


def _reachable(user: User | None) -> bool:
    return user is not None and user.deleted_at is None and user.status is UserStatus.ACTIVE


@job(PUSH_JOB)
async def send_push(ctx: JobContext, payload: dict[str, Any]) -> None:
    user_id = uuid.UUID(payload["user_id"])
    message = texts.Message.from_payload(payload["message"])
    sender = ctx.push or sender_for(ctx.settings)
    async with ctx.sessionmaker() as session, session.begin():
        user = await session.get(User, user_id)
        if not _reachable(user):
            return
        settings = load_settings(
            await session.scalar(
                select(UserPreferences.notification_settings).where(
                    UserPreferences.user_id == user_id
                )
            )
        )
        if not payload.get("after_quiet_hours"):
            delay = quiet_delay(settings.quiet_hours, now())
            if delay is not None:
                enqueue(session, PUSH_JOB, {**payload, "after_quiet_hours": True}, delay=delay)
                return
        devices = list(
            (await session.execute(select(PushDevice).where(PushDevice.user_id == user_id)))
            .scalars()
            .all()
        )
        session.expunge_all()  # keep the loaded rows usable after the commit
    gone: list[uuid.UUID] = []
    sent: list[uuid.UUID] = []
    for device in devices:
        outcome = await sender.send(device, message)
        if outcome == "gone":
            gone.append(device.id)
        elif outcome == "sent":
            sent.append(device.id)
    if gone or sent:
        async with ctx.sessionmaker() as session, session.begin():
            if gone:
                await session.execute(delete(PushDevice).where(PushDevice.id.in_(gone)))
            if sent:
                await session.execute(
                    update(PushDevice).where(PushDevice.id.in_(sent)).values(last_used_at=now())
                )
    log.info("push_sent", devices=len(sent), removed=len(gone))


async def _unsubscribe_token(ctx: JobContext, user_id: uuid.UUID) -> str:
    async with ctx.sessionmaker() as session, session.begin():
        prefs = await session.get(UserPreferences, user_id, with_for_update=True)
        if prefs is None:
            prefs = UserPreferences(user_id=user_id)
            session.add(prefs)
        if not prefs.email_unsubscribe_token:
            prefs.email_unsubscribe_token = new_opaque_token()
        return prefs.email_unsubscribe_token


@job(EMAIL_JOB)
async def send_notice_email(ctx: JobContext, payload: dict[str, Any]) -> None:
    user_id = uuid.UUID(payload["user_id"])
    message = texts.Message.from_payload(payload["message"])
    async with ctx.sessionmaker() as session, session.begin():
        user = await session.get(User, user_id)
        if not _reachable(user) or user is None or user.email_verified_at is None:
            return
        address = user.email
    token = await _unsubscribe_token(ctx, user_id)
    what = "announcements" if payload.get("kind") == "announcement" else "notifications"
    query = urlencode({"token": token, "what": what})
    web = ctx.settings.web_base_url.rstrip("/")
    api = ctx.settings.api_base_url.rstrip("/")
    email = render_notice(
        to=address,
        subject=message.title if what == "announcements" else message.body,
        heading=message.title,
        body=message.body,
        button=texts.EMAIL_BUTTON,
        link=f"{web}{message.path}",
        footer=texts.EMAIL_FOOTER,
        unsubscribe_label=texts.EMAIL_UNSUBSCRIBE,
        unsubscribe_link=f"{web}/unsubscribe?{query}",
        one_click_unsubscribe_url=f"{api}/v1/notifications/unsubscribe/one-click?{query}",
    )
    await ctx.email_sender.send(email)


@job(ANNOUNCEMENT_JOB)
async def fan_out_announcement(ctx: JobContext, payload: dict[str, Any]) -> None:
    """Deliver an announcement to every user who opted in, in batches. Safe to re-run: it
    continues after the last user it finished."""
    announcement_id = uuid.UUID(payload["announcement_id"])
    while True:
        async with ctx.sessionmaker() as session, session.begin():
            announcement = await session.get(Announcement, announcement_id, with_for_update=True)
            if announcement is None or announcement.sent_at is not None:
                return
            query = (
                select(User, UserPreferences.notification_settings)
                .outerjoin(UserPreferences, UserPreferences.user_id == User.id)
                .where(User.deleted_at.is_(None), User.status == UserStatus.ACTIVE)
                .order_by(User.id)
                .limit(FANOUT_BATCH)
            )
            if announcement.only_user_id is not None:
                query = query.where(User.id == announcement.only_user_id)
            if announcement.fanout_cursor is not None:
                query = query.where(User.id > announcement.fanout_cursor)
            rows = list((await session.execute(query)).all())
            if not rows:
                announcement.sent_at = now()
                log.info("announcement_sent", recipients=announcement.recipients)
                return
            message = texts.for_announcement(
                title=announcement.title,
                body=announcement.body,
                url=announcement.url,
                announcement_id=str(announcement.id),
            )
            chosen = announcement.channels
            for user, stored in rows:
                opted = load_settings(stored).announcements
                test = announcement.only_user_id is not None
                in_app = chosen.get("in_app") and (test or opted.in_app)
                push = chosen.get("push") and (test or opted.push)
                email = chosen.get("email") and (test or opted.email)
                if in_app:
                    session.add(
                        Notification(
                            id=new_id(),
                            user_id=user.id,
                            type=NotificationType.SYSTEM,
                            actor_id=None,
                            entity_type="announcement",
                            entity_id=announcement.id,
                            data={
                                "title": announcement.title,
                                "body": announcement.body,
                                "url": announcement.url,
                            },
                        )
                    )
                job_payload = {
                    "user_id": str(user.id),
                    "message": message.as_payload(),
                    "kind": "announcement",
                }
                if push:
                    enqueue(session, PUSH_JOB, job_payload)
                if email:
                    enqueue(session, EMAIL_JOB, job_payload)
                if in_app or push or email:
                    announcement.recipients += 1
            announcement.fanout_cursor = rows[-1][0].id
