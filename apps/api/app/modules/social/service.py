"""Social layer: follows, blocks, likes, collections, comments, ratings, cooked posts,
cooking sessions, notifications and reports (PLAN phase 3).

Every public method owns its transaction and checks authorization itself.
"""

import uuid
from collections.abc import Iterable
from dataclasses import dataclass
from datetime import datetime, timedelta
from decimal import Decimal
from typing import Any

from sqlalchemy import and_, delete, exists, func, or_, select, update
from sqlalchemy.dialects.postgresql import insert as pg_insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.auth_deps import CurrentUser
from app.core.clock import now
from app.core.config import Settings
from app.core.errors import BadRequestError, ConflictError, ForbiddenError, NotFoundError
from app.core.ids import new_id
from app.core.pagination import Page, decode_cursor, encode_cursor
from app.modules.emails.jobs import SEND_EMAIL
from app.modules.jobs.outbox import enqueue
from app.modules.media.models import Media, MediaKind, MediaStatus
from app.modules.notifications.dispatch import merge_settings, notify
from app.modules.recipes.models import ModerationState, Recipe
from app.modules.recipes.schemas import MediaRef, ViewerState
from app.modules.recipes.serializers import media_ref
from app.modules.recipes.service import can_view
from app.modules.social import reactions
from app.modules.social.models import (
    Block,
    Collection,
    CollectionItem,
    CollectionVisibility,
    Comment,
    CookedPost,
    CookingSession,
    Follow,
    Like,
    Notification,
    NotificationType,
    Rating,
    Reaction,
    ReactionTarget,
    RecipeSwipe,
    Report,
    ReportTarget,
    SwipeAction,
    UserPreferences,
)
from app.modules.social.reaction_types import ReactionEmoji, ReactionSummary
from app.modules.social.schemas import (
    CollectionIn,
    CollectionOut,
    CollectionUpdate,
    CommentIn,
    CommentOut,
    CookedIn,
    CookedOut,
    CookingSessionIn,
    CookingSessionOut,
    LikeState,
    NotificationOut,
    NotificationSettings,
    RatingState,
    Relationship,
    ReportIn,
    ReportOut,
    SaveState,
    SwipeDecision,
    TimerState,
    UnreadCount,
)
from app.modules.users.models import Role, User, UserStatus
from app.modules.users.schemas import UserSummary
from app.modules.users.service import avatar_urls, to_summary

DEFAULT_COLLECTION_NAME = "שמורים"
COMMENT_EDIT_WINDOW = timedelta(minutes=15)
NEW_ACCOUNT_COMMENT_LIMIT = 10  # comments per hour for accounts younger than a day


async def blocked_ids(session: AsyncSession, viewer_id: uuid.UUID) -> set[uuid.UUID]:
    """Users hidden from the viewer: those they blocked and those who blocked them."""
    rows = await session.execute(
        select(Block.blocker_id, Block.blocked_id).where(
            or_(Block.blocker_id == viewer_id, Block.blocked_id == viewer_id)
        )
    )
    return {b if a == viewer_id else a for a, b in rows.all()}


async def is_blocked_between(session: AsyncSession, a: uuid.UUID, b: uuid.UUID) -> bool:
    return bool(
        await session.scalar(
            select(
                exists().where(
                    or_(
                        and_(Block.blocker_id == a, Block.blocked_id == b),
                        and_(Block.blocker_id == b, Block.blocked_id == a),
                    )
                )
            )
        )
    )


async def viewer_state(
    session: AsyncSession, viewer: CurrentUser | None, recipe: Recipe, can_edit: bool
) -> ViewerState:
    reacted = await reactions.summary(
        session, viewer.id if viewer else None, ReactionTarget.RECIPE, recipe.id
    )
    if viewer is None:
        return ViewerState(can_edit=can_edit, reactions=reacted)
    liked = await session.scalar(
        select(exists().where(Like.user_id == viewer.id, Like.recipe_id == recipe.id))
    )
    saved = await session.scalar(
        select(
            exists().where(
                CollectionItem.recipe_id == recipe.id,
                CollectionItem.collection_id == Collection.id,
                Collection.owner_id == viewer.id,
                Collection.deleted_at.is_(None),
            )
        )
    )
    stars = await session.scalar(
        select(Rating.stars).where(Rating.user_id == viewer.id, Rating.recipe_id == recipe.id)
    )
    return ViewerState(
        can_edit=can_edit, liked=bool(liked), saved=bool(saved), rating=stars, reactions=reacted
    )


def _cursor_filter(column_at: Any, column_id: Any, cursor: str | None) -> Any:
    if not cursor:
        return None
    c = decode_cursor(cursor)
    try:
        at, rid = datetime.fromisoformat(c["at"]), uuid.UUID(str(c["id"]))
    except (KeyError, ValueError) as exc:
        raise BadRequestError("Invalid cursor.", code="invalid_cursor") from exc
    return or_(column_at < at, and_(column_at == at, column_id < rid))


@dataclass
class SocialService:
    session: AsyncSession
    settings: Settings

    # ── Shared helpers ─────────────────────────────────────────────────────

    async def _users(self, ids: Iterable[uuid.UUID | None]) -> dict[uuid.UUID, UserSummary]:
        wanted = {i for i in ids if i is not None}
        if not wanted:
            return {}
        users = list(
            (await self.session.execute(select(User).where(User.id.in_(wanted)))).scalars()
        )
        avatars = await avatar_urls(self.session, self.settings, users)
        return {u.id: to_summary(u, avatars.get(u.id)) for u in users}

    async def _media_refs(self, ids: Iterable[uuid.UUID | None]) -> dict[uuid.UUID, MediaRef]:
        wanted = {i for i in ids if i is not None}
        if not wanted:
            return {}
        rows = (await self.session.execute(select(Media).where(Media.id.in_(wanted)))).scalars()
        return {m.id: media_ref(self.settings, m) for m in rows}

    async def _active_user(self, user_id: uuid.UUID) -> User:
        user = await self.session.scalar(
            select(User).where(User.id == user_id, User.deleted_at.is_(None))
        )
        if user is None:
            raise NotFoundError("User not found.")
        return user

    async def _visible_recipe(
        self, viewer: CurrentUser | None, recipe_id: uuid.UUID, *, for_update: bool = False
    ) -> Recipe:
        query = select(Recipe).where(Recipe.id == recipe_id, Recipe.deleted_at.is_(None))
        if for_update:
            query = query.with_for_update()
        recipe = await self.session.scalar(query)
        if recipe is None or not can_view(recipe, viewer):
            raise NotFoundError("Recipe not found.")
        if viewer is not None and await is_blocked_between(
            self.session, viewer.id, recipe.author_id
        ):
            raise NotFoundError("Recipe not found.")
        return recipe

    async def _own_media(self, viewer: CurrentUser, media_id: uuid.UUID | None) -> None:
        if media_id is None:
            return
        media = await self.session.get(Media, media_id)
        if (
            media is None
            or media.owner_id != viewer.id
            or media.status is not MediaStatus.READY
            or media.kind is not MediaKind.IMAGE
        ):
            raise BadRequestError("Upload the image first.", code="invalid_media")

    async def _notify(
        self,
        user_id: uuid.UUID,
        type_: NotificationType,
        actor_id: uuid.UUID,
        *,
        entity_type: str | None = None,
        entity_id: uuid.UUID | None = None,
        data: dict[str, Any] | None = None,
    ) -> None:
        await notify(
            self.session,
            user_id,
            type_,
            actor_id,
            entity_type=entity_type,
            entity_id=entity_id,
            data=data,
        )

    # ── Follows and blocks ─────────────────────────────────────────────────

    async def relationship(self, viewer: CurrentUser, user_id: uuid.UUID) -> Relationship:
        async with self.session.begin():
            await self._active_user(user_id)
            return await self._relationship(viewer.id, user_id)

    async def _relationship(self, me: uuid.UUID, other: uuid.UUID) -> Relationship:
        following = await self.session.scalar(
            select(exists().where(Follow.follower_id == me, Follow.followee_id == other))
        )
        followed_by = await self.session.scalar(
            select(exists().where(Follow.follower_id == other, Follow.followee_id == me))
        )
        blocked = await self.session.scalar(
            select(exists().where(Block.blocker_id == me, Block.blocked_id == other))
        )
        return Relationship(
            following=bool(following), followed_by=bool(followed_by), blocked=bool(blocked)
        )

    async def follow(self, viewer: CurrentUser, user_id: uuid.UUID) -> Relationship:
        async with self.session.begin():
            if user_id == viewer.id:
                raise BadRequestError("You cannot follow yourself.", code="cannot_follow_self")
            target = await self._active_user(user_id)
            if await is_blocked_between(self.session, viewer.id, user_id):
                raise ForbiddenError("You cannot follow this user.", code="blocked")
            exists_ = await self.session.get(Follow, (viewer.id, user_id))
            if exists_ is None:
                self.session.add(Follow(follower_id=viewer.id, followee_id=user_id))
                target.follower_count += 1
                await self.session.execute(
                    update(User)
                    .where(User.id == viewer.id)
                    .values(following_count=User.following_count + 1)
                )
                await self._notify(user_id, NotificationType.FOLLOW, viewer.id, entity_type="user")
                await self.session.flush()
            return await self._relationship(viewer.id, user_id)

    async def unfollow(self, viewer: CurrentUser, user_id: uuid.UUID) -> Relationship:
        async with self.session.begin():
            await self._active_user(user_id)
            await self._remove_follow(viewer.id, user_id)
            await self.session.flush()
            return await self._relationship(viewer.id, user_id)

    async def _remove_follow(self, follower: uuid.UUID, followee: uuid.UUID) -> None:
        result = await self.session.execute(
            delete(Follow).where(Follow.follower_id == follower, Follow.followee_id == followee)
        )
        if result.rowcount:  # type: ignore[attr-defined]  # CursorResult for DML
            await self.session.execute(
                update(User)
                .where(User.id == followee)
                .values(follower_count=func.greatest(User.follower_count - 1, 0))
            )
            await self.session.execute(
                update(User)
                .where(User.id == follower)
                .values(following_count=func.greatest(User.following_count - 1, 0))
            )

    async def block(self, viewer: CurrentUser, user_id: uuid.UUID) -> Relationship:
        async with self.session.begin():
            if user_id == viewer.id:
                raise BadRequestError("You cannot block yourself.", code="cannot_block_self")
            await self._active_user(user_id)
            if await self.session.get(Block, (viewer.id, user_id)) is None:
                self.session.add(Block(blocker_id=viewer.id, blocked_id=user_id))
                # A block removes follows in both directions.
                await self._remove_follow(viewer.id, user_id)
                await self._remove_follow(user_id, viewer.id)
                await self.session.flush()
            return await self._relationship(viewer.id, user_id)

    async def unblock(self, viewer: CurrentUser, user_id: uuid.UUID) -> Relationship:
        async with self.session.begin():
            await self.session.execute(
                delete(Block).where(Block.blocker_id == viewer.id, Block.blocked_id == user_id)
            )
            await self.session.flush()
            return await self._relationship(viewer.id, user_id)

    async def follow_list(
        self,
        viewer: CurrentUser | None,
        user_id: uuid.UUID,
        *,
        followers: bool,
        cursor: str | None,
        limit: int,
    ) -> Page[UserSummary]:
        async with self.session.begin():
            await self._active_user(user_id)
            other = Follow.follower_id if followers else Follow.followee_id
            mine = Follow.followee_id if followers else Follow.follower_id
            query = (
                select(Follow.created_at, other)
                .join(User, User.id == other)
                .where(mine == user_id, User.deleted_at.is_(None))
            )
            if viewer is not None and (hidden := await blocked_ids(self.session, viewer.id)):
                query = query.where(other.not_in(hidden))
            if (flt := _cursor_filter(Follow.created_at, other, cursor)) is not None:
                query = query.where(flt)
            rows = list(
                (
                    await self.session.execute(
                        query.order_by(Follow.created_at.desc(), other.desc()).limit(limit + 1)
                    )
                ).all()
            )
            more = len(rows) > limit
            rows = rows[:limit]
            users = await self._users(uid for _, uid in rows)
            next_cursor = (
                encode_cursor({"at": rows[-1][0], "id": rows[-1][1]}) if more and rows else None
            )
            return Page[UserSummary](
                items=[users[uid] for _, uid in rows if uid in users], next_cursor=next_cursor
            )

    # ── Likes ──────────────────────────────────────────────────────────────

    async def like(self, viewer: CurrentUser, recipe_id: uuid.UUID, liked: bool) -> LikeState:
        async with self.session.begin():
            recipe = await self._visible_recipe(viewer, recipe_id, for_update=True)
            current = await self.session.get(Like, (viewer.id, recipe.id))
            if liked and current is None:
                self.session.add(Like(user_id=viewer.id, recipe_id=recipe.id))
                recipe.like_count += 1
                await self._notify(
                    recipe.author_id,
                    NotificationType.LIKE,
                    viewer.id,
                    entity_type="recipe",
                    entity_id=recipe.id,
                    data={"recipe_id": str(recipe.id), "recipe_title": recipe.title},
                )
            elif not liked and current is not None:
                await self.session.delete(current)
                recipe.like_count = max(recipe.like_count - 1, 0)
            await self.session.flush()
            return LikeState(liked=liked, like_count=recipe.like_count)

    # ── Reactions ──────────────────────────────────────────────────────────

    async def react(
        self,
        viewer: CurrentUser,
        target_type: ReactionTarget,
        target_id: uuid.UUID,
        emoji: ReactionEmoji | None,
    ) -> ReactionSummary:
        """Set your reaction (replacing any other), or remove it with `emoji=None`."""
        async with self.session.begin():
            await self._check_reaction_target(viewer, target_type, target_id)
            key = (viewer.id, target_type, target_id)
            if emoji is None:
                await self.session.execute(
                    delete(Reaction).where(
                        Reaction.user_id == viewer.id,
                        Reaction.target_type == target_type,
                        Reaction.target_id == target_id,
                    )
                )
            else:
                await self.session.execute(
                    pg_insert(Reaction)
                    .values(
                        user_id=key[0],
                        target_type=target_type,
                        target_id=target_id,
                        emoji=emoji,
                        created_at=now(),
                    )
                    .on_conflict_do_update(
                        index_elements=[Reaction.user_id, Reaction.target_type, Reaction.target_id],
                        set_={"emoji": emoji, "created_at": now()},
                    )
                )
            return await reactions.summary(self.session, viewer.id, target_type, target_id)

    async def _check_reaction_target(
        self, viewer: CurrentUser, target_type: ReactionTarget, target_id: uuid.UUID
    ) -> None:
        """The thing must exist, be visible to you, and not be hidden by moderation."""
        match target_type:
            case ReactionTarget.RECIPE:
                await self._visible_recipe(viewer, target_id)
            case ReactionTarget.COMMENT:
                comment, recipe = await self._comment(target_id)
                if comment.moderation_state != ModerationState.OK:
                    raise NotFoundError("Comment not found.")
                await self._visible_recipe(viewer, recipe.id)
            case ReactionTarget.COOKED_POST:
                post = await self.session.scalar(
                    select(CookedPost).where(
                        CookedPost.id == target_id,
                        CookedPost.deleted_at.is_(None),
                        CookedPost.moderation_state == ModerationState.OK,
                    )
                )
                if post is None:
                    raise NotFoundError("Post not found.")
                await self._visible_recipe(viewer, post.recipe_id)

    # ── Collections ────────────────────────────────────────────────────────

    async def _find_default(self, owner_id: uuid.UUID) -> Collection | None:
        return await self.session.scalar(
            select(Collection).where(
                Collection.owner_id == owner_id,
                Collection.is_default.is_(True),
                Collection.deleted_at.is_(None),
            )
        )

    async def _default_collection(self, owner_id: uuid.UUID) -> Collection:
        found = await self._find_default(owner_id)
        if found is not None:
            return found
        # Two requests can both miss it (the app loads the Saved tab and refreshes the offline
        # copy at once). A plain insert then breaks the one-default index for the second one, so
        # insert only if no other request has, and read back whichever row won.
        await self.session.execute(
            pg_insert(Collection)
            .values(
                id=new_id(),
                owner_id=owner_id,
                name=DEFAULT_COLLECTION_NAME,
                is_default=True,
                created_at=now(),
                updated_at=now(),
            )
            .on_conflict_do_nothing(
                index_elements=[Collection.owner_id],
                index_where=and_(Collection.is_default, Collection.deleted_at.is_(None)),
            )
        )
        found = await self._find_default(owner_id)
        if found is None:  # pragma: no cover - inserted above, or by the request that won
            raise ConflictError("Could not create the Saved collection.")
        return found

    async def _recount_saves(self, recipe: Recipe) -> None:
        count = await self.session.scalar(
            select(func.count(func.distinct(Collection.owner_id)))
            .select_from(CollectionItem)
            .join(Collection, Collection.id == CollectionItem.collection_id)
            .where(CollectionItem.recipe_id == recipe.id, Collection.deleted_at.is_(None))
        )
        recipe.save_count = int(count or 0)

    async def save(self, viewer: CurrentUser, recipe_id: uuid.UUID, saved: bool) -> SaveState:
        """Save to (or remove from) the default collection; unsaving removes it everywhere."""
        async with self.session.begin():
            recipe = await self._visible_recipe(viewer, recipe_id, for_update=True)
            if saved:
                collection = await self._default_collection(viewer.id)
                await self._add_item(collection, recipe)
            else:
                mine = select(Collection.id).where(Collection.owner_id == viewer.id)
                collection_ids = list(
                    (
                        await self.session.execute(
                            select(CollectionItem.collection_id).where(
                                CollectionItem.recipe_id == recipe.id,
                                CollectionItem.collection_id.in_(mine),
                            )
                        )
                    ).scalars()
                )
                for cid in collection_ids:
                    owned = await self.session.get(Collection, cid)
                    if owned is not None:
                        await self._remove_item(owned, recipe)
            await self.session.flush()
            await self._recount_saves(recipe)
            return SaveState(saved=saved, save_count=recipe.save_count)

    async def swipe(
        self, viewer: CurrentUser, recipe_id: uuid.UUID, action: SwipeAction
    ) -> SwipeDecision:
        """Record a swipe. Right also saves to the default collection; left only hides the
        recipe from the deck for a while. Swiping the same recipe again replaces the decision."""
        state = await self.save(viewer, recipe_id, True) if action is SwipeAction.SAVE else None
        async with self.session.begin():
            if state is None:
                recipe = await self._visible_recipe(viewer, recipe_id)
                state = SaveState(
                    saved=await self._is_saved(viewer.id, recipe.id),
                    save_count=recipe.save_count,
                )
            await self.session.execute(
                pg_insert(RecipeSwipe)
                .values(user_id=viewer.id, recipe_id=recipe_id, action=action, created_at=now())
                .on_conflict_do_update(
                    index_elements=[RecipeSwipe.user_id, RecipeSwipe.recipe_id],
                    set_={"action": action, "created_at": now()},
                )
            )
        return SwipeDecision(
            recipe_id=recipe_id, action=action, saved=state.saved, save_count=state.save_count
        )

    async def undo_swipe(self, viewer: CurrentUser, recipe_id: uuid.UUID) -> None:
        """Take back a swipe. If it was a save, the recipe leaves your collections too."""
        async with self.session.begin():
            row = await self.session.get(RecipeSwipe, (viewer.id, recipe_id))
            if row is None:
                raise NotFoundError("No swipe on this recipe.")
            action = row.action
            await self.session.delete(row)
        if action is SwipeAction.SAVE:
            await self.save(viewer, recipe_id, False)

    async def _is_saved(self, user_id: uuid.UUID, recipe_id: uuid.UUID) -> bool:
        mine = select(Collection.id).where(Collection.owner_id == user_id)
        found = await self.session.scalar(
            select(CollectionItem.recipe_id)
            .where(CollectionItem.recipe_id == recipe_id, CollectionItem.collection_id.in_(mine))
            .limit(1)
        )
        return found is not None

    async def _add_item(self, collection: Collection, recipe: Recipe) -> None:
        if await self.session.get(CollectionItem, (collection.id, recipe.id)) is None:
            self.session.add(CollectionItem(collection_id=collection.id, recipe_id=recipe.id))
            collection.item_count += 1
            collection.updated_at = now()
            if collection.cover_media_id is None:
                collection.cover_media_id = recipe.cover_media_id

    async def _remove_item(self, collection: Collection, recipe: Recipe) -> None:
        result = await self.session.execute(
            delete(CollectionItem).where(
                CollectionItem.collection_id == collection.id,
                CollectionItem.recipe_id == recipe.id,
            )
        )
        if result.rowcount:  # type: ignore[attr-defined]  # CursorResult for DML
            collection.item_count = max(collection.item_count - 1, 0)
            collection.updated_at = now()

    async def _collection_out(
        self, rows: list[Collection], contains: set[uuid.UUID] | None = None
    ) -> list[CollectionOut]:
        owners = await self._users(c.owner_id for c in rows)
        media = await self._media_refs(c.cover_media_id for c in rows)
        return [
            CollectionOut(
                id=c.id,
                name=c.name,
                description=c.description,
                visibility=c.visibility,
                is_default=c.is_default,
                item_count=c.item_count,
                cover=media.get(c.cover_media_id) if c.cover_media_id else None,
                owner=owners[c.owner_id],
                contains_recipe=(c.id in contains) if contains is not None else None,
                created_at=c.created_at,
                updated_at=c.updated_at,
            )
            for c in rows
        ]

    async def my_collections(
        self, viewer: CurrentUser, recipe_id: uuid.UUID | None
    ) -> list[CollectionOut]:
        async with self.session.begin():
            await self._default_collection(viewer.id)
            rows = list(
                (
                    await self.session.execute(
                        select(Collection)
                        .where(Collection.owner_id == viewer.id, Collection.deleted_at.is_(None))
                        .order_by(Collection.is_default.desc(), Collection.updated_at.desc())
                        .limit(200)
                    )
                ).scalars()
            )
            contains: set[uuid.UUID] | None = None
            if recipe_id is not None:
                contains = set(
                    (
                        await self.session.execute(
                            select(CollectionItem.collection_id).where(
                                CollectionItem.recipe_id == recipe_id,
                                CollectionItem.collection_id.in_([c.id for c in rows]),
                            )
                        )
                    ).scalars()
                )
            return await self._collection_out(rows, contains)

    async def user_collections(
        self, viewer: CurrentUser | None, user_id: uuid.UUID
    ) -> list[CollectionOut]:
        async with self.session.begin():
            await self._active_user(user_id)
            query = select(Collection).where(
                Collection.owner_id == user_id, Collection.deleted_at.is_(None)
            )
            if viewer is None or viewer.id != user_id:
                query = query.where(Collection.visibility == CollectionVisibility.PUBLIC)
            rows = list(
                (
                    await self.session.execute(
                        query.order_by(Collection.updated_at.desc()).limit(200)
                    )
                ).scalars()
            )
            return await self._collection_out(rows)

    async def create_collection(self, viewer: CurrentUser, data: CollectionIn) -> CollectionOut:
        async with self.session.begin():
            count = await self.session.scalar(
                select(func.count())
                .select_from(Collection)
                .where(Collection.owner_id == viewer.id, Collection.deleted_at.is_(None))
            )
            if (count or 0) >= 200:
                raise ConflictError("You have too many collections.", code="too_many_collections")
            collection = Collection(
                owner_id=viewer.id,
                name=data.name,
                description=data.description or None,
                visibility=data.visibility,
            )
            self.session.add(collection)
            await self.session.flush()
            await self.session.refresh(collection, ["created_at", "updated_at"])
            return (await self._collection_out([collection]))[0]

    async def _collection(
        self, viewer: CurrentUser | None, collection_id: uuid.UUID, *, owner: bool
    ) -> Collection:
        collection = await self.session.scalar(
            select(Collection).where(
                Collection.id == collection_id, Collection.deleted_at.is_(None)
            )
        )
        if collection is None:
            raise NotFoundError("Collection not found.")
        is_owner = viewer is not None and viewer.id == collection.owner_id
        if owner and not is_owner:
            raise NotFoundError("Collection not found.")
        if not is_owner and collection.visibility is not CollectionVisibility.PUBLIC:
            raise NotFoundError("Collection not found.")
        return collection

    async def get_collection(
        self, viewer: CurrentUser | None, collection_id: uuid.UUID
    ) -> CollectionOut:
        async with self.session.begin():
            collection = await self._collection(viewer, collection_id, owner=False)
            return (await self._collection_out([collection]))[0]

    async def update_collection(
        self, viewer: CurrentUser, collection_id: uuid.UUID, data: CollectionUpdate
    ) -> CollectionOut:
        async with self.session.begin():
            collection = await self._collection(viewer, collection_id, owner=True)
            fields = data.model_dump(exclude_unset=True)
            if "name" in fields and data.name is not None:
                collection.name = data.name
            if "description" in fields:
                collection.description = data.description or None
            if "visibility" in fields and data.visibility is not None:
                collection.visibility = data.visibility
            collection.updated_at = now()
            await self.session.flush()
            return (await self._collection_out([collection]))[0]

    async def delete_collection(self, viewer: CurrentUser, collection_id: uuid.UUID) -> None:
        async with self.session.begin():
            collection = await self._collection(viewer, collection_id, owner=True)
            if collection.is_default:
                raise ConflictError(
                    "The default collection cannot be deleted.", code="default_collection"
                )
            recipe_ids = list(
                (
                    await self.session.execute(
                        select(CollectionItem.recipe_id).where(
                            CollectionItem.collection_id == collection.id
                        )
                    )
                ).scalars()
            )
            collection.deleted_at = now()
            await self.session.execute(
                delete(CollectionItem).where(CollectionItem.collection_id == collection.id)
            )
            await self.session.flush()
            for rid in recipe_ids:
                recipe = await self.session.get(Recipe, rid)
                if recipe is not None:
                    await self._recount_saves(recipe)

    async def set_collection_item(
        self, viewer: CurrentUser, collection_id: uuid.UUID, recipe_id: uuid.UUID, present: bool
    ) -> CollectionOut:
        async with self.session.begin():
            collection = await self._collection(viewer, collection_id, owner=True)
            recipe = await self._visible_recipe(viewer, recipe_id, for_update=True)
            if present:
                await self._add_item(collection, recipe)
            else:
                await self._remove_item(collection, recipe)
            await self.session.flush()
            await self._recount_saves(recipe)
            return (await self._collection_out([collection]))[0]

    async def collection_recipe_ids(
        self,
        viewer: CurrentUser | None,
        collection_id: uuid.UUID,
        *,
        cursor: str | None,
        limit: int,
    ) -> tuple[list[uuid.UUID], str | None]:
        """Recipe ids in a collection, newest first (the router renders the summaries)."""
        async with self.session.begin():
            collection = await self._collection(viewer, collection_id, owner=False)
            query = select(CollectionItem.added_at, CollectionItem.recipe_id).where(
                CollectionItem.collection_id == collection.id
            )
            if (
                flt := _cursor_filter(CollectionItem.added_at, CollectionItem.recipe_id, cursor)
            ) is not None:
                query = query.where(flt)
            rows = list(
                (
                    await self.session.execute(
                        query.order_by(
                            CollectionItem.added_at.desc(), CollectionItem.recipe_id.desc()
                        ).limit(limit + 1)
                    )
                ).all()
            )
            more = len(rows) > limit
            rows = rows[:limit]
            next_cursor = (
                encode_cursor({"at": rows[-1][0], "id": rows[-1][1]}) if more and rows else None
            )
            return [rid for _, rid in rows], next_cursor

    # ── Comments ───────────────────────────────────────────────────────────

    def _comment_out(
        self,
        c: Comment,
        users: dict[uuid.UUID, UserSummary],
        recipe: Recipe,
        viewer: CurrentUser | None,
        replies: list[CommentOut] | None = None,
        reactions: dict[uuid.UUID, ReactionSummary] | None = None,
    ) -> CommentOut:
        is_mine = viewer is not None and viewer.id == c.author_id
        return CommentOut(
            id=c.id,
            recipe_id=c.recipe_id,
            parent_id=c.parent_id,
            author=users[c.author_id],
            body=c.body,
            is_pinned=c.is_pinned,
            is_recipe_author=c.author_id == recipe.author_id,
            can_edit=is_mine and now() - c.created_at <= COMMENT_EDIT_WINDOW,
            can_delete=bool(
                is_mine
                or (viewer is not None and (viewer.id == recipe.author_id or viewer.is_staff))
            ),
            edited_at=c.edited_at,
            created_at=c.created_at,
            reactions=(reactions or {}).get(c.id, ReactionSummary()),
            replies=replies or [],
        )

    async def list_comments(
        self, viewer: CurrentUser | None, recipe_id: uuid.UUID, *, cursor: str | None, limit: int
    ) -> Page[CommentOut]:
        """Top-level comments (pinned first, then oldest first) with all their replies."""
        async with self.session.begin():
            recipe = await self._visible_recipe(viewer, recipe_id)
            visible = and_(
                Comment.recipe_id == recipe.id,
                Comment.deleted_at.is_(None),
                Comment.moderation_state == ModerationState.OK,
            )
            hidden = await blocked_ids(self.session, viewer.id) if viewer else set()
            if hidden:
                visible = and_(visible, Comment.author_id.not_in(hidden))
            query = select(Comment).where(visible, Comment.parent_id.is_(None))
            offset = int(decode_cursor(cursor).get("offset", 0)) if cursor else 0
            top = list(
                (
                    await self.session.execute(
                        query.order_by(
                            Comment.is_pinned.desc(), Comment.created_at.asc(), Comment.id.asc()
                        )
                        .offset(offset)
                        .limit(limit + 1)
                    )
                ).scalars()
            )
            more = len(top) > limit
            top = top[:limit]
            replies = list(
                (
                    await self.session.execute(
                        select(Comment)
                        .where(visible, Comment.parent_id.in_([c.id for c in top]))
                        .order_by(Comment.created_at.asc())
                    )
                ).scalars()
            )
            users = await self._users([c.author_id for c in [*top, *replies]])
            reacted = await reactions.summaries(
                self.session,
                viewer.id if viewer else None,
                ReactionTarget.COMMENT,
                [c.id for c in [*top, *replies]],
            )
            by_parent: dict[uuid.UUID, list[CommentOut]] = {}
            for r in replies:
                by_parent.setdefault(r.parent_id, []).append(  # type: ignore[arg-type]
                    self._comment_out(r, users, recipe, viewer, reactions=reacted)
                )
            items = [
                self._comment_out(c, users, recipe, viewer, by_parent.get(c.id), reacted)
                for c in top
            ]
            return Page[CommentOut](
                items=items,
                next_cursor=encode_cursor({"offset": offset + limit}) if more else None,
            )

    async def add_comment(
        self, viewer: CurrentUser, recipe_id: uuid.UUID, data: CommentIn
    ) -> CommentOut:
        async with self.session.begin():
            recipe = await self._visible_recipe(viewer, recipe_id, for_update=True)
            await self._check_comment_spam(viewer)
            parent: Comment | None = None
            if data.parent_id is not None:
                parent = await self.session.scalar(
                    select(Comment).where(
                        Comment.id == data.parent_id,
                        Comment.recipe_id == recipe.id,
                        Comment.deleted_at.is_(None),
                    )
                )
                if parent is None:
                    raise NotFoundError("Comment not found.", code="parent_not_found")
                if parent.parent_id is not None:  # replying to a reply: attach to its thread
                    root = await self.session.get(Comment, parent.parent_id)
                    if root is None:  # pragma: no cover - FK guarantees it
                        raise NotFoundError("Comment not found.", code="parent_not_found")
                    parent = root
            comment = Comment(
                recipe_id=recipe.id,
                author_id=viewer.id,
                parent_id=parent.id if parent else None,
                body=data.body,
            )
            self.session.add(comment)
            recipe.comment_count += 1
            await self.session.flush()
            await self.session.refresh(comment, ["created_at"])
            data_ = {
                "recipe_id": str(recipe.id),
                "recipe_title": recipe.title,
                "comment_excerpt": data.body[:120],
            }
            if parent is not None and parent.author_id != viewer.id:
                await self._notify(
                    parent.author_id,
                    NotificationType.REPLY,
                    viewer.id,
                    entity_type="comment",
                    entity_id=comment.id,
                    data=data_,
                )
            if parent is None or parent.author_id != recipe.author_id:
                await self._notify(
                    recipe.author_id,
                    NotificationType.COMMENT,
                    viewer.id,
                    entity_type="comment",
                    entity_id=comment.id,
                    data=data_,
                )
            users = await self._users([viewer.id])
            return self._comment_out(comment, users, recipe, viewer)

    async def _check_comment_spam(self, viewer: CurrentUser) -> None:
        user = await self.session.get(User, viewer.id)
        if user is None or now() - user.created_at > timedelta(days=1):
            return
        recent = await self.session.scalar(
            select(func.count())
            .select_from(Comment)
            .where(Comment.author_id == viewer.id, Comment.created_at > now() - timedelta(hours=1))
        )
        if (recent or 0) >= NEW_ACCOUNT_COMMENT_LIMIT:
            raise ForbiddenError(
                "New accounts can post a limited number of comments per hour.",
                code="comment_limit",
            )

    async def _comment(self, comment_id: uuid.UUID) -> tuple[Comment, Recipe]:
        comment = await self.session.scalar(
            select(Comment).where(Comment.id == comment_id, Comment.deleted_at.is_(None))
        )
        if comment is None:
            raise NotFoundError("Comment not found.")
        recipe = await self.session.get(Recipe, comment.recipe_id)
        if recipe is None or recipe.deleted_at is not None:
            raise NotFoundError("Comment not found.")
        return comment, recipe

    async def edit_comment(
        self, viewer: CurrentUser, comment_id: uuid.UUID, body: str
    ) -> CommentOut:
        async with self.session.begin():
            comment, recipe = await self._comment(comment_id)
            if comment.author_id != viewer.id:
                raise NotFoundError("Comment not found.")
            if now() - comment.created_at > COMMENT_EDIT_WINDOW:
                raise ForbiddenError(
                    "Comments can be edited for 15 minutes.", code="edit_window_closed"
                )
            comment.body = body
            comment.edited_at = now()
            await self.session.flush()
            reacted = await reactions.summaries(
                self.session, viewer.id, ReactionTarget.COMMENT, [comment.id]
            )
            return self._comment_out(
                comment, await self._users([viewer.id]), recipe, viewer, reactions=reacted
            )

    async def delete_comment(self, viewer: CurrentUser, comment_id: uuid.UUID) -> None:
        async with self.session.begin():
            comment, recipe = await self._comment(comment_id)
            allowed = viewer.id in (comment.author_id, recipe.author_id) or viewer.is_staff
            if not allowed:
                raise NotFoundError("Comment not found.")
            removed = 1 + int(
                await self.session.scalar(
                    select(func.count())
                    .select_from(Comment)
                    .where(Comment.parent_id == comment.id, Comment.deleted_at.is_(None))
                )
                or 0
            )
            stamp = now()
            comment.deleted_at = stamp
            await self.session.execute(
                update(Comment)
                .where(Comment.parent_id == comment.id, Comment.deleted_at.is_(None))
                .values(deleted_at=stamp)
            )
            await self.session.execute(
                update(Recipe)
                .where(Recipe.id == recipe.id)
                .values(comment_count=func.greatest(Recipe.comment_count - removed, 0))
            )

    async def pin_comment(
        self, viewer: CurrentUser, comment_id: uuid.UUID, pinned: bool
    ) -> CommentOut:
        async with self.session.begin():
            comment, recipe = await self._comment(comment_id)
            if recipe.author_id != viewer.id:
                raise ForbiddenError("Only the recipe's author can pin comments.")
            if comment.parent_id is not None:
                raise BadRequestError("Only top-level comments can be pinned.", code="not_top")
            if pinned:
                await self.session.execute(
                    update(Comment)
                    .where(Comment.recipe_id == recipe.id, Comment.is_pinned.is_(True))
                    .values(is_pinned=False)
                )
            comment.is_pinned = pinned
            await self.session.flush()
            users = await self._users([comment.author_id])
            reacted = await reactions.summaries(
                self.session, viewer.id, ReactionTarget.COMMENT, [comment.id]
            )
            return self._comment_out(comment, users, recipe, viewer, reactions=reacted)

    # ── Ratings ────────────────────────────────────────────────────────────

    async def _refresh_rating(self, recipe: Recipe) -> None:
        avg, count = (
            await self.session.execute(
                select(func.avg(Rating.stars), func.count()).where(Rating.recipe_id == recipe.id)
            )
        ).one()
        recipe.rating_count = int(count or 0)
        recipe.rating_avg = Decimal(avg).quantize(Decimal("0.01")) if avg is not None else None

    async def rate(
        self, viewer: CurrentUser, recipe_id: uuid.UUID, stars: int | None
    ) -> RatingState:
        async with self.session.begin():
            recipe = await self._visible_recipe(viewer, recipe_id, for_update=True)
            if recipe.author_id == viewer.id and stars is not None:
                raise ForbiddenError("You cannot rate your own recipe.", code="own_recipe")
            current = await self.session.get(Rating, (viewer.id, recipe.id))
            if stars is None:
                if current is not None:
                    await self.session.delete(current)
            elif current is None:
                self.session.add(Rating(user_id=viewer.id, recipe_id=recipe.id, stars=stars))
            else:
                current.stars = stars
            await self.session.flush()
            await self._refresh_rating(recipe)
            return RatingState(
                rating=stars, rating_avg=recipe.rating_avg, rating_count=recipe.rating_count
            )

    # ── Cooked posts ───────────────────────────────────────────────────────

    async def list_cooked(
        self, viewer: CurrentUser | None, recipe_id: uuid.UUID, *, cursor: str | None, limit: int
    ) -> Page[CookedOut]:
        async with self.session.begin():
            recipe = await self._visible_recipe(viewer, recipe_id)
            query = select(CookedPost).where(
                CookedPost.recipe_id == recipe.id,
                CookedPost.deleted_at.is_(None),
                CookedPost.moderation_state == ModerationState.OK,
            )
            if viewer is not None and (hidden := await blocked_ids(self.session, viewer.id)):
                query = query.where(CookedPost.user_id.not_in(hidden))
            if (flt := _cursor_filter(CookedPost.created_at, CookedPost.id, cursor)) is not None:
                query = query.where(flt)
            rows = list(
                (
                    await self.session.execute(
                        query.order_by(CookedPost.created_at.desc(), CookedPost.id.desc()).limit(
                            limit + 1
                        )
                    )
                ).scalars()
            )
            more = len(rows) > limit
            rows = rows[:limit]
            return Page[CookedOut](
                items=await self._cooked_out(rows, viewer),
                next_cursor=encode_cursor({"at": rows[-1].created_at, "id": rows[-1].id})
                if more and rows
                else None,
            )

    async def _cooked_out(
        self, rows: list[CookedPost], viewer: CurrentUser | None
    ) -> list[CookedOut]:
        users = await self._users(p.user_id for p in rows)
        media = await self._media_refs(p.media_id for p in rows)
        reacted = await reactions.summaries(
            self.session,
            viewer.id if viewer else None,
            ReactionTarget.COOKED_POST,
            [p.id for p in rows],
        )
        return [
            CookedOut(
                id=p.id,
                recipe_id=p.recipe_id,
                user=users[p.user_id],
                note=p.note,
                photo=media.get(p.media_id) if p.media_id else None,
                created_at=p.created_at,
                reactions=reacted.get(p.id, ReactionSummary()),
            )
            for p in rows
        ]

    async def add_cooked(
        self, viewer: CurrentUser, recipe_id: uuid.UUID, data: CookedIn
    ) -> CookedOut:
        async with self.session.begin():
            recipe = await self._visible_recipe(viewer, recipe_id, for_update=True)
            await self._own_media(viewer, data.media_id)
            post = CookedPost(
                recipe_id=recipe.id,
                user_id=viewer.id,
                note=data.note or None,
                media_id=data.media_id,
            )
            self.session.add(post)
            recipe.cooked_count += 1
            await self._notify(
                recipe.author_id,
                NotificationType.COOKED,
                viewer.id,
                entity_type="recipe",
                entity_id=recipe.id,
                data={"recipe_id": str(recipe.id), "recipe_title": recipe.title},
            )
            await self.session.flush()
            await self.session.refresh(post, ["created_at"])
            return (await self._cooked_out([post], viewer))[0]

    async def delete_cooked(self, viewer: CurrentUser, post_id: uuid.UUID) -> None:
        async with self.session.begin():
            post = await self.session.scalar(
                select(CookedPost).where(CookedPost.id == post_id, CookedPost.deleted_at.is_(None))
            )
            if post is None or (post.user_id != viewer.id and not viewer.is_staff):
                raise NotFoundError("Post not found.")
            post.deleted_at = now()
            await self.session.execute(
                update(Recipe)
                .where(Recipe.id == post.recipe_id)
                .values(cooked_count=func.greatest(Recipe.cooked_count - 1, 0))
            )

    # ── Cooking sessions ───────────────────────────────────────────────────

    @staticmethod
    def _session_out(row: CookingSession) -> CookingSessionOut:
        return CookingSessionOut(
            recipe_id=row.recipe_id,
            servings=row.servings,
            measurement_system=row.measurement_system,
            current_step_id=row.current_step_id,
            checked_ingredient_ids=list(row.checked_ingredient_ids),
            completed_step_ids=list(row.completed_step_ids),
            timers=[TimerState.model_validate(t) for t in row.timers],
            updated_at=row.updated_at,
        )

    async def get_cooking_session(
        self, viewer: CurrentUser, recipe_id: uuid.UUID
    ) -> CookingSessionOut:
        async with self.session.begin():
            await self._visible_recipe(viewer, recipe_id)
            row = await self.session.get(CookingSession, (viewer.id, recipe_id))
            if row is None:
                raise NotFoundError("No cooking session for this recipe.", code="no_session")
            return self._session_out(row)

    async def put_cooking_session(
        self, viewer: CurrentUser, recipe_id: uuid.UUID, data: CookingSessionIn
    ) -> CookingSessionOut:
        async with self.session.begin():
            await self._visible_recipe(viewer, recipe_id)
            row = await self.session.get(CookingSession, (viewer.id, recipe_id))
            if row is None:
                row = CookingSession(user_id=viewer.id, recipe_id=recipe_id)
                self.session.add(row)
            row.servings = data.servings
            row.measurement_system = data.measurement_system
            row.current_step_id = data.current_step_id
            row.checked_ingredient_ids = list(dict.fromkeys(data.checked_ingredient_ids))
            row.completed_step_ids = list(dict.fromkeys(data.completed_step_ids))
            row.timers = [t.model_dump(mode="json") for t in data.timers]
            row.updated_at = now()
            await self.session.flush()
            return self._session_out(row)

    async def delete_cooking_session(self, viewer: CurrentUser, recipe_id: uuid.UUID) -> None:
        async with self.session.begin():
            await self.session.execute(
                delete(CookingSession).where(
                    CookingSession.user_id == viewer.id, CookingSession.recipe_id == recipe_id
                )
            )

    # ── Notifications ──────────────────────────────────────────────────────

    async def notifications(
        self, viewer: CurrentUser, *, cursor: str | None, limit: int
    ) -> Page[NotificationOut]:
        async with self.session.begin():
            query = select(Notification).where(Notification.user_id == viewer.id)
            if hidden := await blocked_ids(self.session, viewer.id):
                query = query.where(
                    or_(Notification.actor_id.is_(None), Notification.actor_id.not_in(hidden))
                )
            if (
                flt := _cursor_filter(Notification.created_at, Notification.id, cursor)
            ) is not None:
                query = query.where(flt)
            rows = list(
                (
                    await self.session.execute(
                        query.order_by(
                            Notification.created_at.desc(), Notification.id.desc()
                        ).limit(limit + 1)
                    )
                ).scalars()
            )
            more = len(rows) > limit
            rows = rows[:limit]
            users = await self._users(n.actor_id for n in rows)
            items = [
                NotificationOut(
                    id=n.id,
                    type=n.type,
                    actor=users.get(n.actor_id) if n.actor_id else None,
                    entity_type=n.entity_type,
                    entity_id=n.entity_id,
                    data=n.data,
                    read=n.read_at is not None,
                    created_at=n.created_at,
                )
                for n in rows
            ]
            return Page[NotificationOut](
                items=items,
                next_cursor=encode_cursor({"at": rows[-1].created_at, "id": rows[-1].id})
                if more and rows
                else None,
            )

    async def unread_count(self, viewer: CurrentUser) -> UnreadCount:
        async with self.session.begin():
            count = await self.session.scalar(
                select(func.count())
                .select_from(Notification)
                .where(Notification.user_id == viewer.id, Notification.read_at.is_(None))
            )
            return UnreadCount(unread=int(count or 0))

    async def notification_settings(self, viewer: CurrentUser) -> NotificationSettings:
        async with self.session.begin():
            stored = await self.session.scalar(
                select(UserPreferences.notification_settings).where(
                    UserPreferences.user_id == viewer.id
                )
            )
        return NotificationSettings.model_validate(stored or {})

    async def update_notification_settings(
        self, viewer: CurrentUser, data: NotificationSettings
    ) -> NotificationSettings:
        async with self.session.begin():
            row = await self.session.get(UserPreferences, viewer.id)
            if row is None:
                row = UserPreferences(user_id=viewer.id)
                self.session.add(row)
            row.notification_settings = merge_settings(row.notification_settings, data)
            return NotificationSettings.model_validate(row.notification_settings)

    async def mark_read(self, viewer: CurrentUser, ids: list[uuid.UUID] | None) -> UnreadCount:
        async with self.session.begin():
            query = update(Notification).where(
                Notification.user_id == viewer.id, Notification.read_at.is_(None)
            )
            if ids is not None:
                query = query.where(Notification.id.in_(ids))
            await self.session.execute(query.values(read_at=now()))
        return await self.unread_count(viewer)

    # ── Reports ────────────────────────────────────────────────────────────

    async def report(self, viewer: CurrentUser, data: ReportIn) -> ReportOut:
        async with self.session.begin():
            await self._check_report_target(viewer, data.target_type, data.target_id)
            duplicate = await self.session.scalar(
                select(Report).where(
                    Report.reporter_id == viewer.id,
                    Report.target_type == data.target_type,
                    Report.target_id == data.target_id,
                    Report.resolved_at.is_(None),
                )
            )
            if duplicate is not None:
                if data.urgent and not duplicate.urgent:
                    await self._alert_staff(duplicate)
                    duplicate.urgent = True
                return ReportOut(
                    id=duplicate.id, status=duplicate.status.value, created_at=duplicate.created_at
                )
            report = Report(
                reporter_id=viewer.id,
                target_type=data.target_type,
                target_id=data.target_id,
                reason=data.reason,
                details=data.details or None,
                urgent=data.urgent,
            )
            if data.urgent:
                await self._alert_staff(report)
            self.session.add(report)
            await self.session.flush()
            await self.session.refresh(report, ["created_at"])
            return ReportOut(id=report.id, status=report.status.value, created_at=report.created_at)

    async def _alert_staff(self, report: Report) -> None:
        """Email every active staff member about an urgent report. Once per piece of content:
        another urgent report on the same content while one is still waiting sends nothing.
        The email names the reason only; staff open the queue to see what was reported."""
        already = await self.session.scalar(
            select(
                exists().where(
                    Report.target_type == report.target_type,
                    Report.target_id == report.target_id,
                    Report.urgent.is_(True),
                    Report.resolved_at.is_(None),
                )
            )
        )
        if already:
            return
        staff = await self.session.execute(
            select(User.email, User.display_name, User.locale).where(
                User.role.in_([Role.MODERATOR, Role.ADMIN, Role.SUPER_ADMIN]),
                User.status == UserStatus.ACTIVE,
                User.deleted_at.is_(None),
                User.email_verified_at.is_not(None),
            )
        )
        for email, name, locale in staff:
            enqueue(
                self.session,
                SEND_EMAIL,
                {
                    "to": email,
                    "template": "urgent_report",
                    "locale": locale,
                    "params": {
                        "name": name,
                        "reason": report.reason.value,
                        "link": f"{self.settings.web_base_url}/staff",
                    },
                },
            )

    async def _check_report_target(
        self, viewer: CurrentUser, target: ReportTarget, target_id: uuid.UUID
    ) -> None:
        match target:
            case ReportTarget.RECIPE:
                await self._visible_recipe(viewer, target_id)
            case ReportTarget.USER:
                await self._active_user(target_id)
            case ReportTarget.COMMENT:
                await self._comment(target_id)
            case ReportTarget.COOKED_POST:
                found = await self.session.scalar(
                    select(exists().where(CookedPost.id == target_id))
                )
                if not found:
                    raise NotFoundError("Post not found.")
