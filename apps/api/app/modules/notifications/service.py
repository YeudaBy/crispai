"""Push device registration, email unsubscribe and team announcements."""

import uuid
from dataclasses import dataclass

from sqlalchemy import ColumnElement, and_, exists, func, or_, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.auth_deps import CurrentUser
from app.core.clock import now
from app.core.config import Settings
from app.core.errors import BadRequestError, NotFoundError
from app.modules.jobs.outbox import enqueue
from app.modules.moderation import audit
from app.modules.moderation.audit import RequestMeta
from app.modules.notifications import webpush
from app.modules.notifications.dispatch import ANNOUNCEMENT_JOB, load_settings
from app.modules.notifications.models import Announcement, PushDevice, PushPlatform
from app.modules.notifications.push import sender_for
from app.modules.notifications.schemas import (
    AnnouncementAudience,
    AnnouncementChannels,
    AnnouncementIn,
    AnnouncementList,
    AnnouncementOut,
    PushConfig,
    PushDeviceIn,
    PushDeviceList,
    PushDeviceOut,
    UnsubscribeOut,
    UnsubscribeWhat,
    WebPushConfig,
)
from app.modules.social.models import UserPreferences
from app.modules.users.models import User, UserStatus

ANNOUNCEMENT_PAGE = 50


def _opted(channel: str, *, default: bool) -> ColumnElement[bool]:
    """SQL: the user's announcement choice for `channel`, with the default when unset."""
    value: ColumnElement[str] = UserPreferences.notification_settings["announcements"][
        channel
    ].astext
    if default:
        return or_(value.is_(None), value == "true")
    return value == "true"


def _announcement_out(a: Announcement) -> AnnouncementOut:
    return AnnouncementOut(
        id=a.id,
        title=a.title,
        body=a.body,
        url=a.url,
        channels=AnnouncementChannels.model_validate(a.channels),
        only_me=a.only_user_id is not None,
        recipients=a.recipients,
        created_at=a.created_at,
        sent_at=a.sent_at,
    )


@dataclass
class NotificationsService:
    session: AsyncSession
    settings: Settings

    # ── Push ───────────────────────────────────────────────────────────────

    def push_config(self) -> PushConfig:
        sender = sender_for(self.settings)
        vapid = sender.vapid
        return PushConfig(
            web=WebPushConfig(
                enabled=vapid is not None,
                vapid_public_key=vapid.public_key_b64 if vapid else None,
            ),
            android=sender.fcm is not None,
        )

    async def register_device(self, viewer: CurrentUser, data: PushDeviceIn) -> PushDeviceOut:
        p256dh = auth = None
        if data.platform is PushPlatform.WEB:
            if data.keys is None:
                raise BadRequestError("Web push needs the subscription keys.", code="missing_keys")
            if not webpush.is_allowed_endpoint(data.token):
                raise BadRequestError(
                    "This push service is not supported.", code="unsupported_push_service"
                )
            if not webpush.valid_client_keys(data.keys.p256dh, data.keys.auth):
                raise BadRequestError("The subscription keys are not valid.", code="invalid_keys")
            p256dh, auth = data.keys.p256dh, data.keys.auth
        elif data.platform is PushPlatform.IOS:
            raise BadRequestError("iOS push is not available yet.", code="unsupported_platform")
        async with self.session.begin():
            device = await self.session.scalar(
                select(PushDevice).where(PushDevice.token == data.token).with_for_update()
            )
            if device is None:
                device = PushDevice(user_id=viewer.id, platform=data.platform, token=data.token)
                self.session.add(device)
            # A browser or phone that signs in to another account moves to that account.
            device.user_id = viewer.id
            device.platform = data.platform
            device.p256dh = p256dh
            device.auth = auth
            device.last_used_at = now()
            await self.session.flush()
            await self.session.refresh(device, ["created_at"])
            return PushDeviceOut(
                id=device.id,
                platform=device.platform,
                created_at=device.created_at,
                last_used_at=device.last_used_at,
            )

    async def remove_device(self, viewer: CurrentUser, token: str) -> None:
        async with self.session.begin():
            device = await self.session.scalar(
                select(PushDevice).where(PushDevice.token == token, PushDevice.user_id == viewer.id)
            )
            if device is not None:
                await self.session.delete(device)

    async def devices(self, viewer: CurrentUser) -> PushDeviceList:
        async with self.session.begin():
            rows = (
                await self.session.execute(
                    select(PushDevice)
                    .where(PushDevice.user_id == viewer.id)
                    .order_by(PushDevice.created_at)
                )
            ).scalars()
            return PushDeviceList(
                items=[
                    PushDeviceOut(
                        id=d.id,
                        platform=d.platform,
                        created_at=d.created_at,
                        last_used_at=d.last_used_at,
                    )
                    for d in rows
                ]
            )

    # ── Unsubscribe ────────────────────────────────────────────────────────

    async def unsubscribe(self, token: str, what: UnsubscribeWhat) -> UnsubscribeOut:
        async with self.session.begin():
            prefs = await self.session.scalar(
                select(UserPreferences)
                .where(UserPreferences.email_unsubscribe_token == token)
                .with_for_update()
            )
            if prefs is None:
                raise NotFoundError("This link is not valid.", code="invalid_unsubscribe_link")
            settings = load_settings(prefs.notification_settings)
            if what == "announcements":
                settings.announcements.email = False
            else:
                for name in type(settings.email).model_fields:
                    setattr(settings.email, name, False)
                settings.announcements.email = False
            prefs.notification_settings = settings.model_dump(mode="json")
        return UnsubscribeOut(what=what)

    # ── Announcements ──────────────────────────────────────────────────────

    async def audience(self) -> AnnouncementAudience:
        active = and_(User.deleted_at.is_(None), User.status == UserStatus.ACTIVE)
        base = (
            select(func.count())
            .select_from(User)
            .outerjoin(UserPreferences, UserPreferences.user_id == User.id)
        )
        async with self.session.begin():
            in_app = await self.session.scalar(base.where(active, _opted("in_app", default=True)))
            push = await self.session.scalar(
                base.where(
                    active,
                    _opted("push", default=False),
                    exists().where(PushDevice.user_id == User.id),
                )
            )
            email = await self.session.scalar(
                base.where(
                    active, _opted("email", default=False), User.email_verified_at.is_not(None)
                )
            )
        config = self.push_config()
        return AnnouncementAudience(
            in_app=int(in_app or 0),
            push=int(push or 0),
            email=int(email or 0),
            push_available=config.web.enabled or config.android,
        )

    async def create_announcement(
        self, staff: CurrentUser, data: AnnouncementIn, meta: RequestMeta
    ) -> AnnouncementOut:
        if not (data.channels.in_app or data.channels.push or data.channels.email):
            raise BadRequestError("Choose at least one channel.", code="no_channels")
        async with self.session.begin():
            announcement = Announcement(
                title=data.title,
                body=data.body,
                url=data.url,
                channels=data.channels.model_dump(),
                created_by=staff.id,
                only_user_id=staff.id if data.only_me else None,
            )
            self.session.add(announcement)
            await self.session.flush()
            await self.session.refresh(announcement, ["created_at"])
            enqueue(self.session, ANNOUNCEMENT_JOB, {"announcement_id": str(announcement.id)})
            audit.record(
                self.session,
                staff,
                meta,
                action="announcement.send_test" if data.only_me else "announcement.send",
                target_type="announcement",
                target_id=announcement.id,
                after={"title": data.title, "channels": data.channels.model_dump()},
            )
            return _announcement_out(announcement)

    async def announcements(self) -> AnnouncementList:
        async with self.session.begin():
            rows = (
                await self.session.execute(
                    select(Announcement)
                    .order_by(Announcement.created_at.desc())
                    .limit(ANNOUNCEMENT_PAGE)
                )
            ).scalars()
            return AnnouncementList(items=[_announcement_out(a) for a in rows])

    async def announcement(self, announcement_id: uuid.UUID) -> AnnouncementOut:
        async with self.session.begin():
            row = await self.session.get(Announcement, announcement_id)
            if row is None:
                raise NotFoundError("Announcement not found.")
            return _announcement_out(row)
