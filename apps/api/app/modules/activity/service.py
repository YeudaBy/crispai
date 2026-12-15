"""Activity feed, fanned out on read (docs/product-spec.md § Feeds).

Each member picks who sees their activity (`users.activity_visibility`):

- `public`: everyone, with their name.
- `followers`: only people who follow them, with their name. Strangers never see it.
- `anonymous`: everyone, as "someone". Kept out of the following feed, where a short list of
  followed people would give the name away.

You always see your own activity with your name. Blocks hide activity both ways, and the
recipe has to be public, published and not under review.
"""

import uuid
from dataclasses import dataclass
from datetime import datetime
from typing import Any

from sqlalchemy import and_, exists, literal, or_, select, union_all
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.auth_deps import CurrentUser
from app.core.config import Settings
from app.core.errors import BadRequestError, ForbiddenError, NotFoundError, UnauthorizedError
from app.core.pagination import Page, decode_cursor, encode_cursor
from app.modules.activity.schemas import (
    ActivityItem,
    ActivityKind,
    ActivityRecipe,
    ActivityScope,
)
from app.modules.media.models import Media
from app.modules.recipes.models import ModerationState, Recipe, RecipeStatus, Visibility
from app.modules.recipes.schemas import MediaRef
from app.modules.recipes.serializers import media_ref
from app.modules.social import reactions
from app.modules.social.models import Comment, CookedPost, Follow, ReactionTarget
from app.modules.social.reaction_types import ReactionSummary
from app.modules.social.service import blocked_ids, is_blocked_between
from app.modules.users.models import ActivityVisibility, User, UserStatus
from app.modules.users.schemas import UserSummary
from app.modules.users.service import avatar_urls, to_summary

TEXT_LIMIT = 280

# What a reaction on a feed item is about.
_REACTION_TARGET = {
    ActivityKind.COOKED: ReactionTarget.COOKED_POST,
    ActivityKind.COMMENTED: ReactionTarget.COMMENT,
    ActivityKind.PUBLISHED: ReactionTarget.RECIPE,
}


def _events() -> Any:
    """Every activity row as (kind, id, actor_id, recipe_id, at), before visibility rules."""
    cooked = select(
        literal(ActivityKind.COOKED.value).label("kind"),
        CookedPost.id.label("id"),
        CookedPost.user_id.label("actor_id"),
        CookedPost.recipe_id.label("recipe_id"),
        CookedPost.created_at.label("at"),
    ).where(CookedPost.deleted_at.is_(None), CookedPost.moderation_state == ModerationState.OK)
    published = select(
        literal(ActivityKind.PUBLISHED.value).label("kind"),
        Recipe.id.label("id"),
        Recipe.author_id.label("actor_id"),
        Recipe.id.label("recipe_id"),
        Recipe.published_at.label("at"),
    ).where(Recipe.published_at.is_not(None))
    commented = select(
        literal(ActivityKind.COMMENTED.value).label("kind"),
        Comment.id.label("id"),
        Comment.author_id.label("actor_id"),
        Comment.recipe_id.label("recipe_id"),
        Comment.created_at.label("at"),
    ).where(Comment.deleted_at.is_(None), Comment.moderation_state == ModerationState.OK)
    return union_all(cooked, published, commented).subquery("events")


def _base_query() -> tuple[Any, Any, Any]:
    """Events by active members on recipes anyone may see, before audience rules."""
    ev = _events()
    actor = User.__table__.alias("actor")
    query = (
        select(ev.c.kind, ev.c.id, ev.c.actor_id, ev.c.recipe_id, ev.c.at)
        .join(actor, actor.c.id == ev.c.actor_id)
        .join(Recipe, Recipe.id == ev.c.recipe_id)
        .where(
            Recipe.status == RecipeStatus.PUBLISHED,
            Recipe.visibility == Visibility.PUBLIC,
            Recipe.moderation_state == ModerationState.OK,
            Recipe.deleted_at.is_(None),
            actor.c.deleted_at.is_(None),
            actor.c.status == UserStatus.ACTIVE,
            # An author answering on their own recipe is conversation, not news.
            or_(
                ev.c.kind != ActivityKind.COMMENTED.value,
                ev.c.actor_id != Recipe.author_id,
            ),
        )
    )
    return query, ev, actor.c.activity_visibility


def _shorten(text: str | None) -> str | None:
    if not text or not text.strip():
        return None
    text = " ".join(text.split())
    return text if len(text) <= TEXT_LIMIT else text[: TEXT_LIMIT - 1].rstrip() + "…"


@dataclass
class ActivityService:
    session: AsyncSession
    settings: Settings

    async def feed(
        self,
        viewer: CurrentUser | None,
        scope: ActivityScope,
        *,
        cursor: str | None,
        limit: int,
    ) -> Page[ActivityItem]:
        async with self.session.begin():
            query, ev, vis = _base_query()
            followed = (
                select(Follow.followee_id).where(Follow.follower_id == viewer.id)
                if viewer is not None
                else None
            )
            is_me = ev.c.actor_id == viewer.id if viewer is not None else literal(False)
            if scope is ActivityScope.FOLLOWING:
                if followed is None:
                    raise UnauthorizedError("Sign in to see people you follow.")
                query = query.where(
                    or_(
                        is_me,
                        and_(
                            ev.c.actor_id.in_(followed),
                            vis.in_(
                                [
                                    ActivityVisibility.PUBLIC.value,
                                    ActivityVisibility.FOLLOWERS.value,
                                ]
                            ),
                        ),
                    )
                )
            else:
                allowed = [
                    vis == ActivityVisibility.PUBLIC.value,
                    vis == ActivityVisibility.ANONYMOUS.value,
                ]
                if followed is not None:
                    allowed += [
                        is_me,
                        and_(
                            vis == ActivityVisibility.FOLLOWERS.value,
                            ev.c.actor_id.in_(followed),
                        ),
                    ]
                query = query.where(or_(*allowed))
            return await self._page(viewer, query, ev, vis, cursor=cursor, limit=limit)

    async def user_feed(
        self,
        viewer: CurrentUser | None,
        user_id: uuid.UUID,
        *,
        cursor: str | None,
        limit: int,
    ) -> Page[ActivityItem]:
        """One member's activity, for their profile page.

        Their own `activity_visibility` decides who may read it: `public` is open to everyone,
        `followers` to people who follow them. `anonymous` activity is never listed under a
        name, so only the member themselves sees this list.
        """
        async with self.session.begin():
            user = await self.session.scalar(
                select(User).where(
                    User.id == user_id,
                    User.deleted_at.is_(None),
                    User.status == UserStatus.ACTIVE,
                )
            )
            if user is None:
                raise NotFoundError("User not found.")
            is_me = viewer is not None and viewer.id == user_id
            if not is_me:
                if viewer is not None and await is_blocked_between(
                    self.session, viewer.id, user_id
                ):
                    raise NotFoundError("User not found.")
                if user.activity_visibility == ActivityVisibility.ANONYMOUS:
                    raise ForbiddenError(
                        "This member keeps their activity anonymous.", code="activity_anonymous"
                    )
                if user.activity_visibility == ActivityVisibility.FOLLOWERS:
                    follows = viewer is not None and bool(
                        await self.session.scalar(
                            select(
                                exists().where(
                                    Follow.follower_id == viewer.id,
                                    Follow.followee_id == user_id,
                                )
                            )
                        )
                    )
                    if not follows:
                        raise ForbiddenError(
                            "This member shares their activity with followers only.",
                            code="activity_followers_only",
                        )
            query, ev, _ = _base_query()
            query = query.where(ev.c.actor_id == user_id)
            if viewer is not None and (hidden := await blocked_ids(self.session, viewer.id)):
                query = query.where(Recipe.author_id.not_in(hidden))
            # Everyone who gets this far may see the name, so list it as public.
            return await self._page(
                viewer,
                query,
                ev,
                literal(ActivityVisibility.PUBLIC.value),
                cursor=cursor,
                limit=limit,
                blocks=False,
            )

    async def _page(
        self,
        viewer: CurrentUser | None,
        query: Any,
        ev: Any,
        vis: Any,
        *,
        cursor: str | None,
        limit: int,
        blocks: bool = True,
    ) -> Page[ActivityItem]:
        if blocks and viewer is not None and (hidden := await blocked_ids(self.session, viewer.id)):
            query = query.where(ev.c.actor_id.not_in(hidden), Recipe.author_id.not_in(hidden))
        if cursor:
            at, eid = _decode(cursor)
            query = query.where(or_(ev.c.at < at, and_(ev.c.at == at, ev.c.id < eid)))
        rows = list(
            (
                await self.session.execute(
                    query.add_columns(vis.label("visibility"))
                    .order_by(ev.c.at.desc(), ev.c.id.desc())
                    .limit(limit + 1)
                )
            ).all()
        )
        more = len(rows) > limit
        rows = rows[:limit]
        items = await self._hydrate(viewer, rows)
        next_cursor = (
            encode_cursor({"at": rows[-1].at, "id": rows[-1].id}) if more and rows else None
        )
        return Page[ActivityItem](items=items, next_cursor=next_cursor)

    async def _hydrate(self, viewer: CurrentUser | None, rows: list[Any]) -> list[ActivityItem]:
        if not rows:
            return []
        recipes = {
            r.id: r
            for r in (
                await self.session.execute(
                    select(Recipe).where(Recipe.id.in_({row.recipe_id for row in rows}))
                )
            ).scalars()
        }
        cooked_ids = [row.id for row in rows if row.kind == ActivityKind.COOKED.value]
        comment_ids = [row.id for row in rows if row.kind == ActivityKind.COMMENTED.value]
        cooked = (
            {
                p.id: p
                for p in (
                    await self.session.execute(
                        select(CookedPost).where(CookedPost.id.in_(cooked_ids))
                    )
                ).scalars()
            }
            if cooked_ids
            else {}
        )
        comments = (
            {
                c.id: c
                for c in (
                    await self.session.execute(select(Comment).where(Comment.id.in_(comment_ids)))
                ).scalars()
            }
            if comment_ids
            else {}
        )

        def named(row: Any) -> bool:
            return row.visibility != ActivityVisibility.ANONYMOUS.value or (
                viewer is not None and row.actor_id == viewer.id
            )

        user_ids = {r.author_id for r in recipes.values()} | {
            row.actor_id for row in rows if named(row)
        }
        users = await self._users(user_ids)
        media = await self._media(
            [r.cover_media_id for r in recipes.values()] + [p.media_id for p in cooked.values()]
        )

        viewer_id = viewer.id if viewer else None
        reacted = {
            target: await reactions.summaries(
                self.session,
                viewer_id,
                target,
                [row.id for row in rows if _REACTION_TARGET[ActivityKind(row.kind)] is target],
            )
            for target in set(_REACTION_TARGET.values())
        }

        items: list[ActivityItem] = []
        for row in rows:
            kind = ActivityKind(row.kind)
            recipe = recipes[row.recipe_id]
            photo: MediaRef | None = None
            text: str | None = None
            if row.kind == ActivityKind.COOKED.value:
                post = cooked[row.id]
                photo = media.get(post.media_id) if post.media_id else None
                text = _shorten(post.note)
            elif row.kind == ActivityKind.COMMENTED.value:
                text = _shorten(comments[row.id].body)
            items.append(
                ActivityItem(
                    id=f"{row.kind}:{row.id}",
                    kind=kind,
                    actor=users.get(row.actor_id) if named(row) else None,
                    recipe=ActivityRecipe(
                        id=recipe.id,
                        slug=recipe.slug,
                        title=recipe.title,
                        language=recipe.language,
                        cover=media.get(recipe.cover_media_id) if recipe.cover_media_id else None,
                        author=users[recipe.author_id],
                    ),
                    photo=photo,
                    text=text,
                    target_id=row.id,
                    reactions=reacted[_REACTION_TARGET[kind]].get(row.id, ReactionSummary()),
                    created_at=row.at,
                )
            )
        return items

    async def _users(self, ids: set[uuid.UUID]) -> dict[uuid.UUID, UserSummary]:
        if not ids:
            return {}
        users = list((await self.session.execute(select(User).where(User.id.in_(ids)))).scalars())
        avatars = await avatar_urls(self.session, self.settings, users)
        return {u.id: to_summary(u, avatars.get(u.id)) for u in users}

    async def _media(self, ids: list[uuid.UUID | None]) -> dict[uuid.UUID, MediaRef]:
        wanted = {i for i in ids if i is not None}
        if not wanted:
            return {}
        rows = (await self.session.execute(select(Media).where(Media.id.in_(wanted)))).scalars()
        return {m.id: media_ref(self.settings, m) for m in rows}


def _decode(cursor: str) -> tuple[datetime, uuid.UUID]:
    c = decode_cursor(cursor)
    try:
        return datetime.fromisoformat(c["at"]), uuid.UUID(str(c["id"]))
    except (KeyError, ValueError, TypeError) as exc:
        raise BadRequestError("Invalid cursor.", code="invalid_cursor") from exc
