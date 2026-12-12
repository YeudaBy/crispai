"""Live-looking test data for the staging server (`python -m app.cli seed-staging`).

Creates eight test people (reserved example.com addresses, already verified) and has them
use the site through the same services the API calls: publish recipes, fork, follow, like,
save, rate, comment and reply, post "I cooked this", and report a few things so the
moderation queue has work in it. Dates are spread over the last weeks so lists and feeds look
lived in.

Safe to re-run: people and recipes are matched by email and title, and the activity runs only
once. It refuses to run in production.
"""

import asyncio
import json
import random
import secrets
import uuid
from collections.abc import AsyncIterator, Iterable
from contextlib import asynccontextmanager
from dataclasses import dataclass, field
from datetime import datetime, timedelta
from pathlib import Path
from typing import Any

from sqlalchemy import func, select, update
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.core.auth_deps import CurrentUser
from app.core.clock import now
from app.core.config import Environment, Settings
from app.core.ids import new_id
from app.core.security.passwords import hash_password
from app.modules.auth.models import AuthIdentity, AuthProvider, RefreshToken
from app.modules.media.models import Media, MediaStatus
from app.modules.media.processing import process_image
from app.modules.media.service import original_key, variant_key
from app.modules.media.storage import Storage, build_storage
from app.modules.recipes.models import Recipe, RecipeRevision, RecipeStatus, Visibility
from app.modules.recipes.service import RecipeService, fork_input
from app.modules.social.models import (
    Collection,
    CollectionItem,
    Comment,
    CookedPost,
    Follow,
    Like,
    Notification,
    Rating,
    Report,
    ReportReason,
    ReportTarget,
)
from app.modules.social.schemas import CommentIn, CookedIn, ReportIn
from app.modules.social.service import SocialService
from app.modules.taxonomy.models import Category, Cuisine
from app.modules.users.models import ActivityVisibility, Role, User
from app.seed.recipes import RECIPES, SeedRecipe
from app.seed.seed import recipe_input
from app.seed.staging_content import (
    ACTIVITY_VISIBILITY,
    COMMENTS,
    COOKED_NOTES,
    ENGLISH_COMMENTS,
    ENGLISH_COOKED_NOTES,
    EXISTING_AUTHORS,
    FORKS,
    PERSONAS,
    RUDE_COMMENT,
    SPAM_COMMENTS,
    SPAM_COOKED_NOTE,
    SPAM_RECIPE_TITLE,
    SPAMMER,
    STAGING_RECIPES,
    CommentPool,
    Persona,
)

RANDOM_SEED = 20261211
PHOTOS_DIR = Path(__file__).parent / "photos"
"""Freely licensed photos, one per recipe title; sources and licenses are in credits.json."""


@dataclass
class StagingSeedResult:
    users_created: int = 0
    recipes_created: int = 0
    forks_created: int = 0
    activity_ran: bool = False
    follows: int = 0
    likes: int = 0
    saves: int = 0
    ratings: int = 0
    comments: int = 0
    replies: int = 0
    cooked_posts: int = 0
    reports: int = 0
    photos: int = 0
    passwords: dict[str, str] = field(default_factory=dict)
    """email -> password, only for accounts created or reset in this run."""


@dataclass(frozen=True)
class _Posted:
    id: uuid.UUID
    title: str
    author: str  # persona key
    seed: SeedRecipe
    at: datetime

    @property
    def kind(self) -> str:
        cats = set(self.seed.categories)
        if cats & {"baking", "dessert"}:
            return "baked"
        if cats & {"salad", "sauce", "drink", "breakfast"}:
            return "fresh"
        return "cooked"


def _viewer(user: User) -> CurrentUser:
    return CurrentUser(
        id=user.id,
        role=user.role,
        is_verified=True,
        session_id=user.id,
        amr=("seed",),
        locale=user.locale,
    )


def _all_recipes() -> list[tuple[str, SeedRecipe]]:
    by_title = {r.title: r for r in RECIPES}
    return [(key, by_title[title]) for title, key in EXISTING_AUTHORS.items()] + list(
        STAGING_RECIPES
    )


class _Seeder:
    def __init__(self, sessionmaker: async_sessionmaker[AsyncSession], settings: Settings) -> None:
        self.sessionmaker = sessionmaker
        self.settings = settings
        self.rng = random.Random(RANDOM_SEED)  # noqa: S311 - test data, not security
        self.now = now()
        self.users: dict[str, User] = {}
        self.result = StagingSeedResult()

    # ── helpers ────────────────────────────────────────────────────────────

    def between(self, start: datetime, end: datetime | None = None) -> datetime:
        end = end or self.now - timedelta(minutes=20)
        if end <= start:
            return start
        span = (end - start).total_seconds()
        return start + timedelta(seconds=self.rng.uniform(0, span))

    @asynccontextmanager
    async def social(self) -> AsyncIterator[SocialService]:
        async with self.sessionmaker() as session:
            yield SocialService(session=session, settings=self.settings)

    @asynccontextmanager
    async def recipes(self) -> AsyncIterator[RecipeService]:
        async with self.sessionmaker() as session:
            yield RecipeService(session=session, settings=self.settings)

    async def execute(self, *statements: Any) -> None:
        async with self.sessionmaker() as session, session.begin():
            for statement in statements:
                await session.execute(statement)

    async def date_notifications(self, actor: str, since: datetime, at: datetime) -> None:
        """Move the notifications an action just created to the time the action "happened"."""
        await self.execute(
            update(Notification)
            .where(
                Notification.actor_id == self.users[actor].id,
                Notification.created_at >= since,
            )
            .values(created_at=at)
        )

    async def db_now(self) -> datetime:
        async with self.sessionmaker() as session:
            value = await session.scalar(select(func.clock_timestamp()))
        assert value is not None  # noqa: S101 - Postgres always answers
        return value  # type: ignore[no-any-return]

    # ── people ─────────────────────────────────────────────────────────────

    async def ensure_users(self, reset_passwords: bool) -> None:
        async with self.sessionmaker() as session, session.begin():
            for persona in PERSONAS:
                user = await session.scalar(select(User).where(User.email == persona.email))
                if user is None:
                    user = await self._create_user(session, persona)
                elif reset_passwords:
                    await self._reset_password(session, user, persona)
                user.activity_visibility = ActivityVisibility(
                    ACTIVITY_VISIBILITY.get(persona.key, ActivityVisibility.PUBLIC.value)
                )
                self.users[persona.key] = user

    async def _create_user(self, session: AsyncSession, persona: Persona) -> User:
        taken = await session.scalar(select(User.id).where(User.handle == persona.handle))
        if taken is not None:
            raise ValueError(
                f"@{persona.handle} belongs to another account; the test people were not created."
            )
        joined = self.now - timedelta(days=persona.days_on_site, hours=self.rng.randint(0, 20))
        user = User(
            email=persona.email,
            handle=persona.handle,
            display_name=persona.display_name,
            bio=persona.bio,
            default_avatar=persona.avatar,
            locale=persona.locale,
            role=Role.MEMBER,
            email_verified_at=joined + timedelta(minutes=4),
            last_seen_at=self.now - timedelta(hours=self.rng.randint(1, 30)),
            created_at=joined,
            updated_at=joined,
        )
        session.add(user)
        await session.flush()
        password = secrets.token_urlsafe(12)
        session.add(
            AuthIdentity(
                user_id=user.id,
                provider=AuthProvider.PASSWORD,
                provider_subject=persona.email,
                password_hash=hash_password(password),
            )
        )
        self.result.users_created += 1
        self.result.passwords[persona.email] = password
        return user

    async def _reset_password(self, session: AsyncSession, user: User, persona: Persona) -> None:
        password = secrets.token_urlsafe(12)
        identity = await session.scalar(
            select(AuthIdentity).where(
                AuthIdentity.user_id == user.id, AuthIdentity.provider == AuthProvider.PASSWORD
            )
        )
        if identity is None:
            session.add(
                AuthIdentity(
                    user_id=user.id,
                    provider=AuthProvider.PASSWORD,
                    provider_subject=persona.email,
                    password_hash=hash_password(password),
                )
            )
        else:
            identity.password_hash = hash_password(password)
        await session.execute(
            update(RefreshToken)
            .where(RefreshToken.user_id == user.id, RefreshToken.revoked_at.is_(None))
            .values(revoked_at=self.now)
        )
        self.result.passwords[persona.email] = password

    # ── recipes ────────────────────────────────────────────────────────────

    async def ensure_recipes(self) -> list[_Posted]:
        async with self.sessionmaker() as session:
            categories = {c.slug: c.id for c in (await session.execute(select(Category))).scalars()}
            cuisines = {c.slug: c.id for c in (await session.execute(select(Cuisine))).scalars()}
        existing = await self._published()
        planned = _all_recipes()
        # Spread the first publication of each recipe over the last six weeks, oldest first.
        days_ago = sorted((self.rng.uniform(1, 44) for _ in planned), reverse=True)
        for (key, seed_recipe), days in zip(planned, days_ago, strict=True):
            if seed_recipe.title in existing.get(key, {}):
                continue
            author = self.users[key]
            if key == SPAMMER:
                days = self.rng.uniform(2, 3)
            viewer = _viewer(author)
            async with self.recipes() as service:
                doc = await service.create(viewer, recipe_input(seed_recipe, categories, cuisines))
            async with self.recipes() as service:
                await service.publish(viewer, doc.id, None)
            at = max(self.now - timedelta(days=days), author.created_at + timedelta(days=1))
            await self._date_recipe(doc.id, at)
            self.result.recipes_created += 1

        seeds = {r.title: (key, r) for key, r in planned}
        posted = await self._published()
        out: list[_Posted] = []
        for key, titles in posted.items():
            for title, (rid, at) in titles.items():
                if title in seeds:
                    out.append(_Posted(rid, title, key, seeds[title][1], at))
        out.extend(await self.ensure_forks(posted, seeds))
        return sorted(out, key=lambda p: p.at)

    async def _published(self) -> dict[str, dict[str, tuple[uuid.UUID, datetime]]]:
        keys = {u.id: k for k, u in self.users.items()}
        async with self.sessionmaker() as session:
            rows = await session.execute(
                select(Recipe.author_id, Recipe.title, Recipe.id, Recipe.published_at).where(
                    Recipe.author_id.in_(keys),
                    Recipe.deleted_at.is_(None),
                    Recipe.status == RecipeStatus.PUBLISHED,
                )
            )
            out: dict[str, dict[str, tuple[uuid.UUID, datetime]]] = {}
            for author_id, title, rid, published_at in rows:
                out.setdefault(keys[author_id], {})[title] = (rid, published_at or self.now)
            return out

    async def _date_recipe(self, recipe_id: uuid.UUID, at: datetime) -> None:
        await self.execute(
            update(Recipe)
            .where(Recipe.id == recipe_id)
            .values(created_at=at, updated_at=at, published_at=at),
            update(RecipeRevision)
            .where(RecipeRevision.recipe_id == recipe_id)
            .values(created_at=at),
        )

    async def ensure_forks(
        self,
        posted: dict[str, dict[str, tuple[uuid.UUID, datetime]]],
        seeds: dict[str, tuple[str, SeedRecipe]],
    ) -> list[_Posted]:
        out: list[_Posted] = []
        for key, original_title, title, description in FORKS:
            original_author, original_seed = seeds[original_title]
            original = posted.get(original_author, {}).get(original_title)
            if original is None:
                continue
            mine = posted.get(key, {}).get(title)
            if mine is not None:
                out.append(_Posted(mine[0], title, key, original_seed, mine[1]))
                continue
            viewer = _viewer(self.users[key])
            since = await self.db_now()
            async with self.recipes() as service:
                forked = await service.fork(viewer, original[0])
            data = fork_input(forked).model_copy(
                update={"title": title, "description": description, "visibility": Visibility.PUBLIC}
            )
            async with self.recipes() as service:
                saved = await service.replace(viewer, forked.id, data, forked.version)
            async with self.recipes() as service:
                await service.publish(viewer, saved.id, None)
            at = self.between(original[1] + timedelta(days=1))
            await self._date_recipe(forked.id, at)
            await self.date_notifications(key, since, at)
            self.result.forks_created += 1
            out.append(_Posted(forked.id, title, key, original_seed, at))
        return out

    # ── photos ─────────────────────────────────────────────────────────────

    async def attach_photos(self, posted: list[_Posted], photos_dir: Path) -> None:
        """Give every seeded recipe without a cover the photo listed for its dish (re-runnable).

        Forks get their own copy of the original's photo, owned by the person who forked.
        """
        credits_file = photos_dir / "credits.json"
        if not credits_file.is_file():
            return
        listed: dict[str, dict[str, str]] = json.loads(credits_file.read_text("utf-8"))
        by_title = {entry["recipe"]: name for name, entry in listed.items()}
        async with self.sessionmaker() as session:
            covered = set(
                (
                    await session.execute(
                        select(Recipe.id).where(
                            Recipe.id.in_([p.id for p in posted]),
                            Recipe.cover_media_id.is_not(None),
                        )
                    )
                ).scalars()
            )
        storage = build_storage(self.settings)
        for recipe in posted:
            name = by_title.get(recipe.seed.title)
            if recipe.id in covered or name is None or not (photos_dir / name).is_file():
                continue
            owner = self.users[recipe.author]
            media_id = await self._store_photo(storage, owner, photos_dir / name, recipe.title)
            await self.execute(
                update(Recipe).where(Recipe.id == recipe.id).values(cover_media_id=media_id)
            )
            self.result.photos += 1

    async def _store_photo(
        self, storage: Storage, owner: User, path: Path, alt_text: str
    ) -> uuid.UUID:
        """The same steps as an upload plus the media job: re-encoded variants, no original."""
        data = await asyncio.to_thread(path.read_bytes)
        image = await asyncio.to_thread(process_image, data)
        media_id = new_id()
        variants: dict[str, Any] = {}
        for variant in image.variants:
            key = variant_key(owner.id, media_id, variant.name)
            await storage.write(key, variant.data, content_type="image/webp")
            variants[variant.name] = {"key": key, "w": variant.width, "h": variant.height}
        async with self.sessionmaker() as session, session.begin():
            session.add(
                Media(
                    id=media_id,
                    owner_id=owner.id,
                    storage_key=original_key(owner.id, media_id),
                    mime_type=image.mime_type,
                    bytes=len(data),
                    width=image.width,
                    height=image.height,
                    blurhash=image.blurhash,
                    variants=variants,
                    status=MediaStatus.READY,
                    alt_text=alt_text,
                )
            )
        return media_id

    # ── activity ───────────────────────────────────────────────────────────

    async def activity_done(self) -> bool:
        ids = [u.id for u in self.users.values()]
        async with self.sessionmaker() as session:
            found = await session.scalar(
                select(func.count()).select_from(Comment).where(Comment.author_id.in_(ids))
            )
        return bool(found)

    def honest(self, *, besides: Iterable[str] = ()) -> list[str]:
        skip = {SPAMMER, *besides}
        return [p.key for p in PERSONAS if p.key not in skip]

    def start_for(self, key: str, recipe: _Posted, hours: float = 1) -> datetime:
        return max(recipe.at, self.users[key].created_at) + timedelta(hours=hours)

    async def run_activity(self, posted: list[_Posted]) -> None:
        self.result.activity_ran = True
        honest_recipes = [p for p in posted if p.author != SPAMMER]
        await self.follows()
        await self.likes_saves_ratings(honest_recipes)
        rude_id = await self.comments(honest_recipes)
        spam_comment_ids, spam_post_id = await self.spam(honest_recipes)
        await self.cooked(honest_recipes)
        spam_recipe = next(p for p in posted if p.title == SPAM_RECIPE_TITLE)
        legit = next(p for p in posted if p.title == "עוף בזיגוג סילאן")
        await self.reports(
            [
                ("michal", ReportTarget.COMMENT, spam_comment_ids[0], ReportReason.SPAM, "פרסומת"),
                ("shira", ReportTarget.COMMENT, spam_comment_ids[0], ReportReason.SPAM, None),
                ("dana", ReportTarget.COMMENT, spam_comment_ids[1], ReportReason.SPAM, None),
                (
                    "yossi",
                    ReportTarget.USER,
                    self.users[SPAMMER].id,
                    ReportReason.SPAM,
                    "מפרסם מבצעים בתגובות על כל מתכון",
                ),
                (
                    "avi",
                    ReportTarget.RECIPE,
                    spam_recipe.id,
                    ReportReason.COPYRIGHT,
                    "ראיתי את המתכון הזה מילה במילה באתר אחר",
                ),
                ("omer", ReportTarget.COOKED_POST, spam_post_id, ReportReason.SPAM, None),
                (
                    "shira",
                    ReportTarget.COMMENT,
                    rude_id,
                    ReportReason.ABUSE,
                    "לא נעים, זה מתכון טבעוני",
                ),
                (
                    "hannah",
                    ReportTarget.RECIPE,
                    legit.id,
                    ReportReason.OTHER,
                    "I think the cooking time in step 3 is too short?",
                ),
            ]
        )

    async def follows(self) -> None:
        for key in self.honest():
            for other in self.rng.sample(self.honest(besides=[key]), self.rng.randint(3, 5)):
                await self._follow(key, other)
        for other in self.honest():
            await self._follow(SPAMMER, other)

    async def _follow(self, key: str, other: str) -> None:
        me, them = self.users[key], self.users[other]
        since = await self.db_now()
        async with self.social() as service:
            await service.follow(_viewer(me), them.id)
        at = self.between(max(me.created_at, them.created_at) + timedelta(days=1))
        await self.execute(
            update(Follow)
            .where(Follow.follower_id == me.id, Follow.followee_id == them.id)
            .values(created_at=at)
        )
        await self.date_notifications(key, since, at)
        self.result.follows += 1

    async def likes_saves_ratings(self, recipes: list[_Posted]) -> None:
        for key in self.honest():
            user = self.users[key]
            for recipe in recipes:
                if recipe.author == key:
                    continue
                if self.rng.random() < 0.38:
                    since = await self.db_now()
                    async with self.social() as service:
                        await service.like(_viewer(user), recipe.id, True)
                    at = self.between(self.start_for(key, recipe))
                    await self.execute(
                        update(Like)
                        .where(Like.user_id == user.id, Like.recipe_id == recipe.id)
                        .values(created_at=at)
                    )
                    await self.date_notifications(key, since, at)
                    self.result.likes += 1
                if self.rng.random() < 0.16:
                    async with self.social() as service:
                        await service.save(_viewer(user), recipe.id, True)
                    at = self.between(self.start_for(key, recipe))
                    default = (
                        select(Collection.id)
                        .where(Collection.owner_id == user.id, Collection.is_default.is_(True))
                        .scalar_subquery()
                    )
                    await self.execute(
                        update(CollectionItem)
                        .where(
                            CollectionItem.collection_id == default,
                            CollectionItem.recipe_id == recipe.id,
                        )
                        .values(added_at=at)
                    )
                    self.result.saves += 1
                if self.rng.random() < 0.28:
                    stars = self.rng.choice((5, 5, 5, 4, 4, 4, 3))
                    async with self.social() as service:
                        await service.rate(_viewer(user), recipe.id, stars)
                    at = self.between(self.start_for(key, recipe))
                    await self.execute(
                        update(Rating)
                        .where(Rating.user_id == user.id, Rating.recipe_id == recipe.id)
                        .values(created_at=at, updated_at=at)
                    )
                    self.result.ratings += 1

    async def _comment(
        self, key: str, recipe: _Posted, body: str, at: datetime, parent: uuid.UUID | None = None
    ) -> uuid.UUID:
        user = self.users[key]
        since = await self.db_now()
        async with self.social() as service:
            out = await service.add_comment(
                _viewer(user), recipe.id, CommentIn(body=body, parent_id=parent)
            )
        await self.execute(
            update(Comment).where(Comment.id == out.id).values(created_at=at, updated_at=at)
        )
        await self.date_notifications(key, since, at)
        return out.id

    async def comments(self, recipes: list[_Posted]) -> uuid.UUID:
        for recipe in recipes:
            pool: CommentPool = (
                ENGLISH_COMMENTS if recipe.seed.language == "en" else COMMENTS[recipe.kind]
            )
            count = self.rng.choice((0, 1, 1, 2, 2, 3, 3, 4))
            people = self.rng.sample(self.honest(besides=[recipe.author]), count)
            lines = self.rng.sample(pool, count)
            times = sorted(self.between(self.start_for(p, recipe, 2)) for p in people)
            for person, (body, answer), at in zip(people, lines, times, strict=True):
                comment_id = await self._comment(person, recipe, body, at)
                self.result.comments += 1
                if answer is not None and self.rng.random() < 0.75:
                    reply_at = min(
                        at + timedelta(hours=self.rng.uniform(0.5, 20)),
                        self.now - timedelta(minutes=10),
                    )
                    await self._comment(recipe.author, recipe, answer, reply_at, comment_id)
                    self.result.replies += 1
        key, title, body = RUDE_COMMENT
        target = next(p for p in recipes if p.title == title)
        rude_id = await self._comment(key, target, body, self.between(self.now - timedelta(days=2)))
        self.result.comments += 1
        return rude_id

    async def _cooked(self, key: str, recipe: _Posted, note: str | None, at: datetime) -> uuid.UUID:
        user = self.users[key]
        since = await self.db_now()
        async with self.social() as service:
            out = await service.add_cooked(_viewer(user), recipe.id, CookedIn(note=note))
        await self.execute(update(CookedPost).where(CookedPost.id == out.id).values(created_at=at))
        await self.date_notifications(key, since, at)
        self.result.cooked_posts += 1
        return out.id

    async def cooked(self, recipes: list[_Posted]) -> None:
        for key in self.honest():
            options = [r for r in recipes if r.author != key]
            for recipe in self.rng.sample(options, self.rng.randint(2, 4)):
                notes = (
                    ENGLISH_COOKED_NOTES
                    if self.users[key].locale == "en"
                    else COOKED_NOTES[recipe.kind]
                )
                await self._cooked(
                    key,
                    recipe,
                    self.rng.choice(notes),
                    self.between(self.start_for(key, recipe, 6)),
                )

    async def spam(self, recipes: list[_Posted]) -> tuple[list[uuid.UUID], uuid.UUID]:
        async with self.sessionmaker() as session:
            rows = await session.execute(
                select(Recipe.id, Recipe.like_count).where(Recipe.id.in_([r.id for r in recipes]))
            )
            liked: dict[uuid.UUID, int] = {row[0]: row[1] for row in rows}
        popular = sorted(recipes, key=lambda r: liked.get(r.id, 0), reverse=True)
        recent = self.now - timedelta(days=3)
        ids = []
        for recipe, body in zip(popular, SPAM_COMMENTS, strict=False):
            ids.append(await self._comment(SPAMMER, recipe, body, self.between(recent)))
            self.result.comments += 1
        post_id = await self._cooked(
            SPAMMER, popular[len(SPAM_COMMENTS)], SPAM_COOKED_NOTE, self.between(recent)
        )
        return ids, post_id

    async def reports(
        self, items: list[tuple[str, ReportTarget, uuid.UUID, ReportReason, str | None]]
    ) -> None:
        for key, target, target_id, reason, details in items:
            user = self.users[key]
            data = ReportIn(target_type=target, target_id=target_id, reason=reason, details=details)
            async with self.social() as service:
                out = await service.report(_viewer(user), data)
            at = self.between(self.now - timedelta(hours=30))
            await self.execute(update(Report).where(Report.id == out.id).values(created_at=at))
            self.result.reports += 1


async def seed_staging(
    sessionmaker: async_sessionmaker[AsyncSession],
    settings: Settings,
    *,
    reset_passwords: bool = False,
    photos_dir: Path = PHOTOS_DIR,
) -> StagingSeedResult:
    if settings.app_env is Environment.PRODUCTION:
        raise RuntimeError(
            "seed-staging fills a server with test data; it never runs in production."
        )
    seeder = _Seeder(sessionmaker, settings)
    await seeder.ensure_users(reset_passwords)
    posted = await seeder.ensure_recipes()
    await seeder.attach_photos(posted, photos_dir)
    if not await seeder.activity_done():
        await seeder.run_activity(posted)
    return seeder.result
