"""Recipe use-cases: create, full-document replace (diffed by id), publish, archive,
visibility, delete, read (with scaling), lists and revisions."""

import hashlib
import re
import unicodedata
import uuid
from collections.abc import Iterable
from dataclasses import dataclass, field
from datetime import datetime, timedelta
from decimal import Decimal
from typing import Any

from sqlalchemy import ARRAY, String, and_, case, cast, func, literal, or_, select
from sqlalchemy.dialects.postgresql import array as pg_array
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.auth_deps import CurrentUser
from app.core.cache import ResponseCache, disabled_cache, schema_fingerprint
from app.core.clock import now
from app.core.config import Settings
from app.core.errors import (
    BadRequestError,
    FieldError,
    ForbiddenError,
    NotFoundError,
    PreconditionFailedError,
    ValidationFailedError,
)
from app.core.ids import new_id
from app.core.pagination import Page, decode_cursor, encode_cursor
from app.modules.ingredients.service import AUTO_LINK_MIN, catalog_snapshot, own_suggestions
from app.modules.media.models import Media, MediaKind, MediaStatus
from app.modules.recipes import repository
from app.modules.recipes.domain.quantities import format_number
from app.modules.recipes.domain.scaling import scale_factor
from app.modules.recipes.domain.units import UNITS_BY_CODE, MeasurementSystem
from app.modules.recipes.models import (
    Difficulty,
    IngredientSection,
    ModerationState,
    Recipe,
    RecipeEquipment,
    RecipeIngredient,
    RecipeMedia,
    RecipeRevision,
    RecipeStatus,
    RecipeStep,
    StepSection,
    StepTimer,
    Visibility,
    recipe_categories,
)
from app.modules.recipes.schemas import (
    IngredientMatch,
    RecipeDocument,
    RecipeIn,
    RecipeSaveResult,
    RecipeSummary,
    Revision,
    RevisionDetail,
    SwipeCard,
    SwipeDeck,
    ViewerState,
)
from app.modules.recipes.serializers import RenderContext, to_document, to_summary_out
from app.modules.taxonomy.models import Category, Cuisine, DietaryFlag, Tag
from app.modules.users.models import User
from app.modules.users.service import avatar_urls

SNAPSHOT_SCHEMA_VERSION = 1
MAX_SCALE_SERVINGS = Decimal(1000)

Loc = list[str | int]


def slugify(title: str) -> str:
    ascii_text = unicodedata.normalize("NFKD", title).encode("ascii", "ignore").decode()
    slug = re.sub(r"[^a-z0-9]+", "-", ascii_text.lower()).strip("-")[:80].strip("-")
    return slug or "recipe"


def tag_slug(text: str) -> str:
    return re.sub(r"\s+", "-", text.strip().casefold())[:30]


def search_text(data: RecipeIn) -> str:
    """The text that `GET /recipes?q=` matches: title, description, tags, ingredient names."""
    parts = [data.title, data.description or "", *data.tags]
    parts += [i.name for s in data.ingredient_sections for i in s.items]
    return normalize_search(" ".join(parts))


def normalize_search(text: str) -> str:
    text = unicodedata.normalize("NFKC", text).casefold()
    # Drop Hebrew niqqud and other combining marks so "עגבנייה" matches with or without them.
    text = "".join(c for c in unicodedata.normalize("NFD", text) if not unicodedata.combining(c))
    return re.sub(r"\s+", " ", text).strip()


def parse_if_match(value: str | None) -> int | None:
    if value is None:
        return None
    cleaned = value.strip().removeprefix("W/").strip('"')
    return int(cleaned) if cleaned.isdigit() else -1


def etag(version: int) -> str:
    return f'"{version}"'


def can_view(recipe: Recipe, viewer: CurrentUser | None) -> bool:
    if viewer is not None and (viewer.id == recipe.author_id or viewer.is_staff):
        return True
    return (
        recipe.status is RecipeStatus.PUBLISHED
        and recipe.visibility in (Visibility.PUBLIC, Visibility.UNLISTED)
        and recipe.moderation_state is ModerationState.OK
    )


def _public_listing_filter() -> Any:
    return and_(
        Recipe.status == RecipeStatus.PUBLISHED,
        Recipe.visibility == Visibility.PUBLIC,
        Recipe.moderation_state == ModerationState.OK,
        Recipe.deleted_at.is_(None),
    )


@dataclass(frozen=True, slots=True)
class SearchQuery:
    text: str | None = None
    category: str | None = None
    cuisine: str | None = None
    diet: list[str] = field(default_factory=list)
    difficulty: Difficulty | None = None
    max_minutes: int | None = None
    sort: str = "popular"  # "popular" | "new" | "trending" | "rating" | "quick"
    author_ids: list[uuid.UUID] | None = None
    cursor: str | None = None
    limit: int = 20


def _apply_filters(query: Any, q: "SearchQuery") -> Any:
    """Category, cuisine, diet, difficulty and hands-on time, shared by search and the deck."""
    if q.category:
        query = query.where(
            Recipe.id.in_(
                select(recipe_categories.c.recipe_id)
                .join(Category, Category.id == recipe_categories.c.category_id)
                .where(Category.slug == q.category)
            )
        )
    if q.cuisine:
        query = query.where(
            Recipe.cuisine_id.in_(select(Cuisine.id).where(Cuisine.slug == q.cuisine))
        )
    if q.diet:
        wanted = cast(pg_array(q.diet), ARRAY(String(32)))
        query = query.where(Recipe.dietary_flags.op("@>")(wanted))
    if q.difficulty:
        query = query.where(Recipe.difficulty == q.difficulty)
    if q.max_minutes:
        # Hands-on time only: waiting (rising, chilling, the oven) doesn't count. Prep time
        # is the hands-on part we have today; a recipe without one falls back to cook time.
        hands_on = func.coalesce(Recipe.prep_minutes, Recipe.cook_minutes)
        query = query.where(hands_on > 0, hands_on <= q.max_minutes)
    if q.author_ids is not None:
        query = query.where(Recipe.author_id.in_(q.author_ids))
    return query


SKIP_DAYS = 30
"""A skipped recipe comes back to that person's deck after this many days."""
MAX_DECK_EXCLUDE = 200
DECK_CANDIDATES = 3
DECK_INGREDIENTS = 6


def _spread_authors(rows: list[Recipe]) -> list[Recipe]:
    """Keep the score order, but avoid two cards in a row from the same cook when possible."""
    out: list[Recipe] = []
    rest = list(rows)
    while rest:
        pick = next(
            (i for i, r in enumerate(rest) if not out or r.author_id != out[-1].author_id), 0
        )
        out.append(rest.pop(pick))
    return out


def fork_input(doc: RecipeDocument) -> RecipeIn:
    """A new private draft with the same content (ids become temporary ids)."""

    def tmp(value: uuid.UUID) -> str:
        return f"tmp_{value.hex}"

    return RecipeIn.model_validate(
        {
            "title": doc.title[:120],
            "description": doc.description,
            "language": doc.language if doc.language in ("en", "he") else "he",
            "cover_media_id": None,
            "servings": {"amount": doc.servings.amount, "unit": doc.servings.unit},
            "times": {
                "prep_minutes": doc.times.prep_minutes,
                "cook_minutes": doc.times.cook_minutes,
                "rest_minutes": doc.times.rest_minutes,
            },
            "difficulty": doc.difficulty,
            "cuisine_id": doc.cuisine.id if doc.cuisine else None,
            "category_ids": [c.id for c in doc.categories],
            "tags": doc.tags,
            "dietary_flags": doc.dietary_flags,
            "ingredient_sections": [
                {
                    "title": sec.title,
                    "items": [
                        {
                            "id": tmp(i.id),
                            "quantity": {"min": i.quantity.min, "max": i.quantity.max}
                            if i.quantity
                            else None,
                            "unit_code": i.unit.code if i.unit else None,
                            "unit_text": i.unit_text,
                            "name": i.name,
                            "note": i.note,
                            "optional": i.optional,
                            "raw_text": i.raw_text,
                            "ingredient_id": i.ingredient_id,
                        }
                        for i in sec.items
                    ],
                }
                for sec in doc.ingredient_sections
            ],
            "step_sections": [
                {
                    "title": sec.title,
                    "steps": [
                        {
                            "text": st.text,
                            "temperature_c": st.temperature_c,
                            "minutes": st.minutes,
                            "time_kind": st.time_kind,
                            "timers": [
                                {"label": t.label, "duration_seconds": t.duration_seconds}
                                for t in st.timers
                            ],
                            "ingredient_ids": [tmp(i) for i in st.ingredient_ids],
                        }
                        for st in sec.steps
                    ],
                }
                for sec in doc.step_sections
            ],
            "equipment": [{"name": e.name, "equipment_id": e.equipment_id} for e in doc.equipment],
            "tips": doc.tips,
            "source": {"type": "other", "name": doc.author.display_name},
            "visibility": "private",
        }
    )


_Link = tuple[uuid.UUID | None, str | None]


@dataclass
class _Builder:
    """Applies a RecipeIn onto a (new or loaded) Recipe, keeping child ids stable."""

    session: AsyncSession
    recipe: Recipe
    author_id: uuid.UUID
    errors: list[FieldError] = field(default_factory=list)
    id_map: dict[str, uuid.UUID] = field(default_factory=dict)
    _seen: set[str] = field(default_factory=set)

    def error(self, loc: Loc, code: str, message: str) -> None:
        self.errors.append(FieldError(loc=["body", *loc], code=code, message=message))

    def _take[T](
        self, client_id: uuid.UUID | str | None, existing: dict[uuid.UUID, T], loc: Loc, make: Any
    ) -> T:
        key = str(client_id) if client_id is not None else None
        if key is not None:
            if key in self._seen:
                self.error(loc, "duplicate_id", "This id is used more than once.")
            self._seen.add(key)
        if isinstance(client_id, uuid.UUID):
            if client_id in existing:
                return existing[client_id]
            self.error(loc, "unknown_id", "This id does not belong to this recipe.")
        obj: T = make(id=new_id())
        if isinstance(client_id, str):
            self.id_map[client_id] = obj.id  # type: ignore[attr-defined]
        return obj

    async def apply(self, data: RecipeIn) -> None:
        r = self.recipe
        r.title = data.title
        r.slug = slugify(data.title)
        r.description = data.description or None
        r.language = data.language
        r.servings_amount = data.servings.amount
        r.servings_unit = data.servings.unit
        r.prep_minutes = data.times.prep_minutes
        r.cook_minutes = data.times.cook_minutes
        r.rest_minutes = data.times.rest_minutes
        r.difficulty = data.difficulty
        r.tips = data.tips or None
        r.links = [{"url": str(u)} for u in dict.fromkeys(data.links)]
        r.source_type = data.source.type
        r.source_url = str(data.source.url) if data.source.url else None
        r.source_name = data.source.name
        r.visibility = data.visibility

        await self._apply_taxonomy(data)
        await self._apply_media(data)
        links = await self._catalog_links(data)
        items_by_key = self._apply_ingredients(data, links)
        self._apply_steps(data, items_by_key)
        r.equipment = [
            RecipeEquipment(name=e.name, equipment_id=e.equipment_id, position=i)
            for i, e in enumerate(data.equipment)
        ]
        r.search_text = search_text(data)

    async def _apply_taxonomy(self, data: RecipeIn) -> None:
        r = self.recipe
        r.cuisine_id = None
        if data.cuisine_id is not None:
            cuisine = await self.session.get(Cuisine, data.cuisine_id)
            if cuisine is None or not cuisine.is_active:
                self.error(["cuisine_id"], "unknown_cuisine", "Unknown cuisine.")
            else:
                r.cuisine_id = cuisine.id

        categories = (
            (
                await self.session.execute(
                    select(Category).where(
                        Category.id.in_(data.category_ids), Category.is_active.is_(True)
                    )
                )
            )
            .scalars()
            .all()
            if data.category_ids
            else []
        )
        found = {c.id for c in categories}
        for i, cid in enumerate(data.category_ids):
            if cid not in found:
                self.error(["category_ids", i], "unknown_category", "Unknown category.")
        r.categories = sorted(categories, key=lambda c: data.category_ids.index(c.id))

        known_flags = set(
            (
                await self.session.execute(
                    select(DietaryFlag.code).where(DietaryFlag.code.in_(data.dietary_flags))
                )
            ).scalars()
        )
        for i, code in enumerate(data.dietary_flags):
            if code not in known_flags:
                self.error(["dietary_flags", i], "unknown_dietary_flag", "Unknown dietary flag.")
        r.dietary_flags = [c for c in data.dietary_flags if c in known_flags]

        r.tags = await self._resolve_tags(data.tags)

    async def _resolve_tags(self, texts: list[str]) -> list[Tag]:
        wanted: dict[str, str] = {}
        for text in texts:
            slug = tag_slug(text)
            if slug:
                wanted.setdefault(slug, text.strip())
        if not wanted:
            return []
        existing = {
            t.slug.casefold(): t
            for t in (
                await self.session.execute(select(Tag).where(Tag.slug.in_(list(wanted))))
            ).scalars()
        }
        tags: list[Tag] = []
        for i, (slug, text) in enumerate(wanted.items()):
            tag = existing.get(slug)
            if tag is not None and tag.merged_into_id is not None:
                tag = await self.session.get(Tag, tag.merged_into_id)
            if tag is not None and tag.is_blocked:
                self.error(["tags", i], "tag_blocked", "This tag is not allowed.")
                continue
            if tag is None:
                tag = Tag(id=new_id(), slug=slug, name=text)
                self.session.add(tag)
            if tag not in tags:
                tags.append(tag)
        return tags

    async def _apply_media(self, data: RecipeIn) -> None:
        refs: list[tuple[Loc, uuid.UUID]] = []
        if data.cover_media_id:
            refs.append((["cover_media_id"], data.cover_media_id))
        refs += [(["gallery_media_ids", i], m) for i, m in enumerate(data.gallery_media_ids)]
        for si, section in enumerate(data.step_sections):
            for ti, step in enumerate(section.steps):
                if step.media_id:
                    refs.append((["step_sections", si, "steps", ti, "media_id"], step.media_id))
        ids = {m for _, m in refs}
        kinds: dict[uuid.UUID, MediaKind] = {}
        if ids:
            rows = await self.session.execute(
                select(Media.id, Media.kind).where(
                    Media.id.in_(ids), Media.owner_id == self.author_id
                )
            )
            kinds = dict(rows.all())
        owned = set(kinds)
        for loc, media_id in refs:
            if media_id not in owned:
                self.error(loc, "unknown_media", "Upload the image before attaching it.")
            elif loc[0] != "step_sections" and kinds[media_id] is not MediaKind.IMAGE:
                # Videos explain a single step; covers and galleries are photos.
                owned.discard(media_id)
                self.error(loc, "video_not_allowed", "Only a recipe step can have a video.")

        r = self.recipe
        r.cover_media_id = data.cover_media_id if data.cover_media_id in owned else None
        current = {g.media_id: g for g in r.gallery}
        gallery: list[RecipeMedia] = []
        for position, media_id in enumerate(m for m in data.gallery_media_ids if m in owned):
            row = current.get(media_id) or RecipeMedia(media_id=media_id)
            row.position = position
            gallery.append(row)
        r.gallery = gallery

    async def _catalog_links(self, data: RecipeIn) -> dict[tuple[int, int], _Link]:
        """Each line's catalog item and how it was chosen (see `RecipeIngredient.match_source`)."""
        catalog = await catalog_snapshot(self.session)
        # The author may link lines to ingredients they added that still wait for approval.
        picked = {
            line.ingredient_id
            for section_in in data.ingredient_sections
            for line in section_in.items
            if line.ingredient_id is not None and not line.unlinked
        }
        own = (
            await own_suggestions(self.session, self.author_id)
            if picked - catalog.items.keys()
            else {}
        )
        links: dict[tuple[int, int], _Link] = {}
        for si, section_in in enumerate(data.ingredient_sections):
            for ii, line in enumerate(section_in.items):
                found = catalog.match(line.name)
                auto = found[0].id if found and found[1].confidence >= AUTO_LINK_MIN else None
                if line.unlinked:
                    links[(si, ii)] = (None, "none")
                elif line.ingredient_id is not None:
                    if line.ingredient_id not in catalog.items and line.ingredient_id not in own:
                        loc: Loc = ["ingredient_sections", si, "items", ii, "ingredient_id"]
                        self.error(loc, "unknown_ingredient", "Unknown catalog ingredient.")
                        links[(si, ii)] = (None, None)
                    else:
                        source = "auto" if line.ingredient_id == auto else "author"
                        links[(si, ii)] = (line.ingredient_id, source)
                elif auto is not None:
                    links[(si, ii)] = (auto, "auto")
                else:
                    links[(si, ii)] = (None, None)
        return links

    def _apply_ingredients(
        self, data: RecipeIn, links: dict[tuple[int, int], _Link]
    ) -> dict[str, RecipeIngredient]:
        r = self.recipe
        sections = {s.id: s for s in r.ingredient_sections}
        items = {i.id: i for s in r.ingredient_sections for i in s.items}
        # Detach every line first: a line may move to another (possibly new) section, and a
        # section that is dropped must not take moved lines with it (delete-orphan cascade).
        for old in r.ingredient_sections:
            old.items = []
        by_key: dict[str, RecipeIngredient] = {}
        new_sections: list[IngredientSection] = []
        for si, section_in in enumerate(data.ingredient_sections):
            loc: Loc = ["ingredient_sections", si]
            section = self._take(section_in.id, sections, [*loc, "id"], IngredientSection)
            section.title = section_in.title or None
            section.position = si
            section_items: list[RecipeIngredient] = []
            for ii, line in enumerate(section_in.items):
                iloc: Loc = [*loc, "items", ii]
                item = self._take(line.id, items, [*iloc, "id"], RecipeIngredient)
                if line.unit_code is not None and line.unit_code not in UNITS_BY_CODE:
                    self.error([*iloc, "unit_code"], "unknown_unit", "Unknown unit.")
                item.position = ii
                item.quantity_min = line.quantity.min if line.quantity else None
                item.quantity_max = line.quantity.max if line.quantity else None
                item.unit_code = line.unit_code if line.unit_code in UNITS_BY_CODE else None
                item.unit_text = None if item.unit_code else line.unit_text
                item.name = line.name
                item.note = line.note or None
                item.is_optional = line.optional
                item.ingredient_id, item.match_source = links.get((si, ii), (None, None))
                item.parse_confidence = line.parse_confidence
                item.raw_text = line.raw_text or _compose_raw(line.model_dump())
                section_items.append(item)
                by_key[str(line.id) if line.id is not None else f"#{si}.{ii}"] = item
                by_key[str(item.id)] = item
            section.items = section_items
            new_sections.append(section)
        r.ingredient_sections = new_sections
        return by_key

    def _apply_steps(self, data: RecipeIn, items_by_key: dict[str, RecipeIngredient]) -> None:
        r = self.recipe
        sections = {s.id: s for s in r.step_sections}
        steps = {st.id: st for s in r.step_sections for st in s.steps}
        timers = {t.id: t for st in steps.values() for t in st.timers}
        for old in r.step_sections:  # see _apply_ingredients: steps may move between sections
            old.steps = []
        new_sections: list[StepSection] = []
        for si, section_in in enumerate(data.step_sections):
            loc: Loc = ["step_sections", si]
            section = self._take(section_in.id, sections, [*loc, "id"], StepSection)
            section.title = section_in.title or None
            section.position = si
            section_steps: list[RecipeStep] = []
            for ti, step_in in enumerate(section_in.steps):
                sloc: Loc = [*loc, "steps", ti]
                step = self._take(step_in.id, steps, [*sloc, "id"], RecipeStep)
                step.position = ti
                step.text = step_in.text
                step.media_id = step_in.media_id
                step.temperature_c = step_in.temperature_c
                step.minutes = step_in.minutes
                step.time_kind = step_in.time_kind
                step_timers: list[StepTimer] = []
                for xi, timer_in in enumerate(step_in.timers):
                    timer = self._take(timer_in.id, timers, [*sloc, "timers", xi, "id"], StepTimer)
                    timer.position = xi
                    timer.label = timer_in.label
                    timer.duration_seconds = timer_in.duration_seconds
                    step_timers.append(timer)
                step.timers = step_timers
                linked: list[RecipeIngredient] = []
                for ri, ref in enumerate(step_in.ingredient_ids):
                    item = items_by_key.get(str(ref))
                    if item is None:
                        self.error(
                            [*sloc, "ingredient_ids", ri],
                            "unknown_ingredient_ref",
                            "This step links to an ingredient that is not in the recipe.",
                        )
                    elif item not in linked:
                        linked.append(item)
                step.ingredients = linked
                section_steps.append(step)
            section.steps = section_steps
            new_sections.append(section)
        r.step_sections = new_sections


def _compose_raw(line: dict[str, Any]) -> str:
    parts: list[str] = []
    quantity = line.get("quantity")
    if quantity:
        low, high = quantity["min"], quantity.get("max")
        text = format_number(low, exact=True)
        parts.append(text + (f"–{format_number(high, exact=True)}" if high else ""))
    if line.get("unit_code"):
        parts.append(str(line["unit_code"]))
    elif line.get("unit_text"):
        parts.append(str(line["unit_text"]))
    parts.append(str(line["name"]))
    text = " ".join(parts)
    return f"{text}, {line['note']}" if line.get("note") else text


# Cached anonymous responses carry this, so a deploy that changes their shape starts afresh.
_CACHE_VERSION = schema_fingerprint(RecipeDocument, Page[RecipeSummary])


def _recipe_cache_key(recipe_id: uuid.UUID) -> str:
    return f"rc:{_CACHE_VERSION}:recipe:{recipe_id}"


def _list_cache_key(generation: int, q: "SearchQuery") -> str:
    parts = [
        q.text or "",
        q.category or "",
        q.cuisine or "",
        ",".join(sorted(q.diet)),
        q.difficulty.value if q.difficulty else "",
        str(q.max_minutes or ""),
        q.sort,
        "-" if q.author_ids is None else ",".join(sorted(str(a) for a in q.author_ids)),
        q.cursor or "",
        str(q.limit),
    ]
    digest = hashlib.sha256("\x1f".join(parts).encode()).hexdigest()[:32]
    return f"rc:{_CACHE_VERSION}:list:{generation}:{digest}"


def _cache_stamp(
    version: int, status: Any, visibility: Any, moderation: Any, updated_at: datetime | None
) -> str:
    """What must still hold for a cached anonymous recipe page to be served."""
    return f"{version}|{status.value}|{visibility.value}|{moderation.value}|{updated_at}"


@dataclass
class RecipeService:
    session: AsyncSession
    settings: Settings
    # Shared answers for signed-out visitors (Valkey). Off unless the router passes one.
    cache: ResponseCache = field(default_factory=disabled_cache)

    async def _changed(self, recipe_id: uuid.UUID) -> None:
        """After a committed write: drop the cached page and refresh the public lists."""
        await self.cache.delete(_recipe_cache_key(recipe_id))
        await self.cache.bump_lists()

    # ── Writes ─────────────────────────────────────────────────────────────

    async def create(self, viewer: CurrentUser, data: RecipeIn) -> RecipeSaveResult:
        async with self.session.begin():
            recipe = Recipe(id=new_id(), author_id=viewer.id, version=1)
            recipe.ingredient_sections, recipe.step_sections = [], []
            recipe.equipment, recipe.gallery, recipe.categories, recipe.tags = [], [], [], []
            builder = _Builder(self.session, recipe, viewer.id)
            await builder.apply(data)
            if builder.errors:
                raise ValidationFailedError(_count(builder.errors), errors=builder.errors)
            self.session.add(recipe)
            await self.session.flush()
            return await self._save_result(recipe, viewer, builder.id_map)

    async def replace(
        self, viewer: CurrentUser, recipe_id: uuid.UUID, data: RecipeIn, if_match: int
    ) -> RecipeSaveResult:
        async with self.session.begin():
            recipe = await self._editable(viewer, recipe_id, if_match)
            builder = _Builder(self.session, recipe, recipe.author_id)
            await builder.apply(data)
            if builder.errors:
                raise ValidationFailedError(_count(builder.errors), errors=builder.errors)
            recipe.version += 1
            await self.session.flush()
            if recipe.status is RecipeStatus.PUBLISHED:
                await self._refresh_author_count(recipe.author_id)
            result = await self._save_result(recipe, viewer, builder.id_map)
        await self._changed(recipe_id)
        return result

    async def publish(
        self, viewer: CurrentUser, recipe_id: uuid.UUID, if_match: int | None
    ) -> RecipeDocument:
        if self.settings.publish_requires_verified_email and not viewer.is_verified:
            raise ForbiddenError("Verify your email address to do this.", code="email_not_verified")
        async with self.session.begin():
            recipe = await self._editable(viewer, recipe_id, if_match)
            problems: list[FieldError] = []
            if not any(s.items for s in recipe.ingredient_sections):
                problems.append(
                    FieldError(
                        loc=["ingredient_sections"],
                        code="missing_ingredients",
                        message="Add at least one ingredient.",
                    )
                )
            if not any(s.steps for s in recipe.step_sections):
                problems.append(
                    FieldError(
                        loc=["step_sections"],
                        code="missing_steps",
                        message="Add at least one step.",
                    )
                )
            if problems:
                raise ValidationFailedError("The recipe is not ready to publish.", errors=problems)

            recipe.status = RecipeStatus.PUBLISHED
            recipe.published_at = recipe.published_at or now()
            recipe.version += 1
            await self.session.flush()
            author = await self._author(recipe)
            snapshot = to_document(recipe, author, await self._ctx(recipe, viewer, can_edit=False))
            self.session.add(
                RecipeRevision(
                    recipe_id=recipe.id,
                    revision_number=await repository.next_revision_number(self.session, recipe.id),
                    snapshot=snapshot.model_dump(mode="json"),
                    schema_version=SNAPSHOT_SCHEMA_VERSION,
                    created_by=viewer.id,
                    created_at=now(),
                )
            )
            await self._refresh_author_count(recipe.author_id)
            document = to_document(recipe, author, await self._ctx(recipe, viewer))
        await self._changed(recipe_id)
        return document

    async def archive(
        self, viewer: CurrentUser, recipe_id: uuid.UUID, if_match: int | None
    ) -> RecipeDocument:
        async with self.session.begin():
            recipe = await self._editable(viewer, recipe_id, if_match)
            recipe.status = RecipeStatus.ARCHIVED
            recipe.version += 1
            await self.session.flush()
            await self._refresh_author_count(recipe.author_id)
            document = to_document(
                recipe, await self._author(recipe), await self._ctx(recipe, viewer)
            )
        await self._changed(recipe_id)
        return document

    async def set_visibility(
        self,
        viewer: CurrentUser,
        recipe_id: uuid.UUID,
        visibility: Visibility,
        if_match: int | None,
    ) -> RecipeDocument:
        async with self.session.begin():
            recipe = await self._editable(viewer, recipe_id, if_match)
            recipe.visibility = visibility
            recipe.version += 1
            await self.session.flush()
            await self._refresh_author_count(recipe.author_id)
            document = to_document(
                recipe, await self._author(recipe), await self._ctx(recipe, viewer)
            )
        await self._changed(recipe_id)
        return document

    async def delete(self, viewer: CurrentUser, recipe_id: uuid.UUID) -> None:
        async with self.session.begin():
            recipe = await self._editable(viewer, recipe_id, None)
            recipe.deleted_at = now()
            await self.session.flush()
            await self._refresh_author_count(recipe.author_id)
        await self._changed(recipe_id)

    # ── Reads ──────────────────────────────────────────────────────────────

    async def get(
        self,
        viewer: CurrentUser | None,
        recipe_id: uuid.UUID,
        *,
        servings: Decimal | None = None,
        system: MeasurementSystem | None = None,
    ) -> RecipeDocument:
        shared = viewer is None and servings is None and system is None and self.cache.enabled
        if shared:
            cached = await self._cached_document(recipe_id)
            if cached is not None:
                return cached
        recipe = await repository.load_aggregate(self.session, recipe_id)
        if recipe is None or not can_view(recipe, viewer):
            raise NotFoundError("Recipe not found.")
        # Units follow the viewer's settings unless the request asks for a system explicitly.
        if system is None and viewer is not None:
            system = viewer.measurement_system
        if viewer is not None and viewer.id != recipe.author_id:
            from app.modules.social.service import is_blocked_between

            if await is_blocked_between(self.session, viewer.id, recipe.author_id):
                raise NotFoundError("Recipe not found.")
        ctx = await self._ctx(recipe, viewer, servings=servings, system=system)
        document = to_document(recipe, await self._author(recipe), ctx)
        document = document.model_copy(
            update={"viewer": await self._viewer_state(recipe, viewer, ctx.can_edit)}
        )
        # Keep it only once every photo and clip is ready: the worker finishing one doesn't
        # change the recipe's version, so a page cached before then would miss it.
        if shared and all(m.status is MediaStatus.READY for m in ctx.media.values()):
            stamp = _cache_stamp(
                recipe.version,
                recipe.status,
                recipe.visibility,
                recipe.moderation_state,
                recipe.updated_at,
            )
            await self.cache.set(
                _recipe_cache_key(recipe_id),
                stamp.encode() + b"\n" + document.model_dump_json().encode(),
            )
        return document

    async def _cached_document(self, recipe_id: uuid.UUID) -> RecipeDocument | None:
        """A signed-out visitor's copy of the page, if it is still current.

        One small query checks that the recipe is unchanged and still public; stats (likes,
        saves) may lag by up to the cache's TTL.
        """
        raw = await self.cache.get(_recipe_cache_key(recipe_id))
        if raw is None:
            return None
        stamp, _, body = raw.partition(b"\n")
        row = (
            await self.session.execute(
                select(
                    Recipe.version,
                    Recipe.status,
                    Recipe.visibility,
                    Recipe.moderation_state,
                    Recipe.updated_at,
                ).where(Recipe.id == recipe_id, Recipe.deleted_at.is_(None))
            )
        ).one_or_none()
        if row is None or stamp.decode() != _cache_stamp(*row):
            return None
        try:
            return RecipeDocument.model_validate_json(body)
        except ValueError:
            return None

    async def _viewer_state(
        self, recipe: Recipe, viewer: CurrentUser | None, can_edit: bool
    ) -> ViewerState:
        from app.modules.social.service import viewer_state

        return await viewer_state(self.session, viewer, recipe, can_edit)

    # ── Discovery (PLAN 2.5, 3.6) ──────────────────────────────────────────

    async def search(self, viewer: CurrentUser | None, q: SearchQuery) -> Page[RecipeSummary]:
        # Signed-out visitors all see the same lists, so keep them for a short while.
        generation = await self.cache.lists_generation() if viewer is None else None
        if generation is None:
            return await self._search(viewer, q)
        key = _list_cache_key(generation, q)
        if (raw := await self.cache.get(key)) is not None:
            try:
                return Page[RecipeSummary].model_validate_json(raw)
            except ValueError:
                pass
        page = await self._search(viewer, q)
        # Lists change more often than one recipe does: half the TTL, at least 10 seconds.
        await self.cache.set(
            key,
            page.model_dump_json().encode(),
            ttl_seconds=max(10, self.cache.ttl_seconds // 2),
        )
        return page

    async def _search(self, viewer: CurrentUser | None, q: SearchQuery) -> Page[RecipeSummary]:
        query = select(Recipe).where(_public_listing_filter())
        query = await self._hide_blocked(query, viewer)
        for term in normalize_search(q.text or "").split()[:8]:
            query = query.where(Recipe.search_text.contains(term, autoescape=True))
        query = _apply_filters(query, q)
        if q.sort == "new":
            return await self._keyset_page(query, viewer, q.cursor, q.limit)
        if q.sort == "trending":
            age_hours = func.extract("epoch", func.now() - Recipe.published_at) / 3600
            score = (
                Recipe.like_count
                + 2 * Recipe.save_count
                + 3 * Recipe.cooked_count
                + Recipe.comment_count
                + 1
            ) / func.power(age_hours + 2, 1.5)
            order: list[Any] = [score.desc(), Recipe.id.desc()]
        elif q.sort == "rating":
            order = [
                Recipe.rating_avg.desc().nulls_last(),
                Recipe.rating_count.desc(),
                Recipe.published_at.desc(),
                Recipe.id.desc(),
            ]
        elif q.sort == "quick":
            total = (
                func.coalesce(Recipe.prep_minutes, 0)
                + func.coalesce(Recipe.cook_minutes, 0)
                + func.coalesce(Recipe.rest_minutes, 0)
            )
            # A recipe with no times at all goes last rather than first.
            order = [
                case((total == 0, 1), else_=0),
                total.asc(),
                Recipe.published_at.desc(),
                Recipe.id.desc(),
            ]
        else:  # popular
            order = [
                Recipe.is_featured.desc(),
                (Recipe.like_count + 2 * Recipe.save_count + 3 * Recipe.cooked_count).desc(),
                Recipe.published_at.desc(),
                Recipe.id.desc(),
            ]
        offset = int(decode_cursor(q.cursor).get("offset", 0)) if q.cursor else 0
        rows = list(
            (
                await self.session.execute(query.order_by(*order).offset(offset).limit(q.limit + 1))
            ).scalars()
        )
        return await self._page(rows, q.limit, viewer, lambda _r: {"offset": offset + q.limit})

    async def by_ingredients(
        self, viewer: CurrentUser | None, have: list[str], *, cursor: str | None, limit: int
    ) -> Page[IngredientMatch]:
        """Recipes that use the most of what you have and need the fewest extra lines."""
        terms = list(dict.fromkeys(t for t in (normalize_search(h) for h in have) if t))[:12]
        if not terms:
            return Page[IngredientMatch](items=[], next_cursor=None)
        name = func.lower(RecipeIngredient.name)
        hits = [case((name.contains(t, autoescape=True), 1), else_=0) for t in terms]
        line_hit = func.greatest(*hits) if len(hits) > 1 else hits[0]
        per_term = [func.max(h).label(f"t{i}") for i, h in enumerate(hits)]
        required = RecipeIngredient.is_optional.is_(False)
        matched_terms = sum((func.max(h) for h in hits), start=literal(0))
        total = func.count().filter(required)
        missing = total - func.coalesce(func.sum(line_hit).filter(required), 0)
        stats_q = (
            select(
                IngredientSection.recipe_id,
                total.label("total"),
                missing.label("missing"),
                *per_term,
            )
            .join(RecipeIngredient, RecipeIngredient.section_id == IngredientSection.id)
            .group_by(IngredientSection.recipe_id)
            .having(matched_terms > 0)
            .subquery()
        )
        query = (
            select(Recipe, stats_q)
            .join(stats_q, stats_q.c.recipe_id == Recipe.id)
            .where(_public_listing_filter())
        )
        query = await self._hide_blocked(query, viewer)
        score = sum((stats_q.c[f"t{i}"] for i in range(len(terms))), start=literal(0))
        offset = int(decode_cursor(cursor).get("offset", 0)) if cursor else 0
        rows = (
            await self.session.execute(
                query.order_by(
                    score.desc(), stats_q.c.missing.asc(), Recipe.like_count.desc(), Recipe.id
                )
                .offset(offset)
                .limit(limit + 1)
            )
        ).all()
        more = len(rows) > limit
        rows = rows[:limit]
        page = await self._page([r[0] for r in rows], len(rows) or 1, viewer, lambda _r: {})
        items = [
            IngredientMatch(
                recipe=summary,
                matched=[have_t for i, have_t in enumerate(terms) if getattr(row, f"t{i}")],
                missing_count=max(int(row.missing or 0), 0),
                total_count=int(row.total or 0),
            )
            for summary, row in zip(page.items, rows, strict=True)
        ]
        return Page[IngredientMatch](
            items=items, next_cursor=encode_cursor({"offset": offset + limit}) if more else None
        )

    async def feed_following(
        self, viewer: CurrentUser, *, cursor: str | None, limit: int
    ) -> Page[RecipeSummary]:
        from app.modules.social.models import Follow

        followed = select(Follow.followee_id).where(Follow.follower_id == viewer.id)
        query = select(Recipe).where(_public_listing_filter(), Recipe.author_id.in_(followed))
        return await self._keyset_page(query, viewer, cursor, limit)

    async def swipe_deck(
        self,
        viewer: CurrentUser | None,
        q: SearchQuery,
        *,
        exclude: Iterable[uuid.UUID] = (),
    ) -> SwipeDeck:
        """Cards for "מה בא לי?": public recipes the viewer hasn't decided on yet.

        Leaves out the viewer's own recipes, what they already saved, what they swiped right
        on and what they skipped in the last SKIP_DAYS days. Popular and fresh recipes come
        first, recipes with a photo get a boost, and a random factor keeps each deck different.
        """
        from app.modules.social.models import Collection, CollectionItem, RecipeSwipe, SwipeAction

        query = select(Recipe).where(_public_listing_filter())
        query = await self._hide_blocked(query, viewer)
        query = _apply_filters(query, q)
        skipped = list(dict.fromkeys(exclude))[:MAX_DECK_EXCLUDE]
        if skipped:
            query = query.where(Recipe.id.not_in(skipped))
        if viewer is not None:
            saved = (
                select(CollectionItem.recipe_id)
                .join(Collection, Collection.id == CollectionItem.collection_id)
                .where(Collection.owner_id == viewer.id, Collection.deleted_at.is_(None))
            )
            decided = select(RecipeSwipe.recipe_id).where(
                RecipeSwipe.user_id == viewer.id,
                or_(
                    RecipeSwipe.action == SwipeAction.SAVE,
                    RecipeSwipe.created_at > now() - timedelta(days=SKIP_DAYS),
                ),
            )
            query = query.where(
                Recipe.author_id != viewer.id,
                Recipe.id.not_in(saved),
                Recipe.id.not_in(decided),
            )
        age_hours = func.extract("epoch", func.now() - Recipe.published_at) / 3600
        score = (
            (Recipe.like_count + 2 * Recipe.save_count + 3 * Recipe.cooked_count + 2)
            / func.power(age_hours + 48, 0.5)
            * case((Recipe.cover_media_id.is_(None), 0.6), else_=1.0)
            * (0.4 + func.random())
        )
        rows = list(
            (
                await self.session.execute(
                    query.order_by(score.desc()).limit(q.limit * DECK_CANDIDATES)
                )
            ).scalars()
        )
        rows = _spread_authors(rows)[: q.limit]
        if not rows:
            return SwipeDeck(items=[])
        page = await self._page(rows, len(rows), viewer, lambda _r: {})
        ids = [r.id for r in rows]
        categories: dict[uuid.UUID, str] = {}
        for rid, slug in await self.session.execute(
            select(recipe_categories.c.recipe_id, Category.slug)
            .join(Category, Category.id == recipe_categories.c.category_id)
            .where(recipe_categories.c.recipe_id.in_(ids))
            .order_by(recipe_categories.c.recipe_id, Category.position, Category.slug)
        ):
            categories.setdefault(rid, slug)
        lines: dict[uuid.UUID, list[str]] = {}
        for rid, text in await self.session.execute(
            select(IngredientSection.recipe_id, RecipeIngredient.raw_text)
            .join(RecipeIngredient, RecipeIngredient.section_id == IngredientSection.id)
            .where(IngredientSection.recipe_id.in_(ids))
            .order_by(
                IngredientSection.recipe_id, IngredientSection.position, RecipeIngredient.position
            )
        ):
            lines.setdefault(rid, []).append(text)
        steps = dict(
            (
                await self.session.execute(
                    select(StepSection.recipe_id, func.count(RecipeStep.id))
                    .join(RecipeStep, RecipeStep.section_id == StepSection.id)
                    .where(StepSection.recipe_id.in_(ids))
                    .group_by(StepSection.recipe_id)
                )
            ).all()
        )
        return SwipeDeck(
            items=[
                SwipeCard(
                    recipe=summary,
                    category=categories.get(row.id),
                    ingredients=lines.get(row.id, [])[:DECK_INGREDIENTS],
                    ingredient_count=len(lines.get(row.id, [])),
                    step_count=int(steps.get(row.id, 0)),
                    dietary_flags=list(row.dietary_flags or []),
                )
                for summary, row in zip(page.items, rows, strict=True)
            ]
        )

    async def by_ids(
        self, viewer: CurrentUser | None, ids: list[uuid.UUID], next_cursor: str | None
    ) -> Page[RecipeSummary]:
        """Summaries for ids in the given order, skipping recipes the viewer cannot see."""
        rows = {
            r.id: r
            for r in (
                await self.session.execute(
                    select(Recipe).where(Recipe.id.in_(ids), Recipe.deleted_at.is_(None))
                )
            ).scalars()
        }
        visible = [rows[i] for i in ids if i in rows and can_view(rows[i], viewer)]
        page = await self._page(visible, len(visible) or 1, viewer, lambda _r: {})
        return Page[RecipeSummary](items=page.items, next_cursor=next_cursor)

    async def _hide_blocked(self, query: Any, viewer: CurrentUser | None) -> Any:
        if viewer is None:
            return query
        from app.modules.social.service import blocked_ids

        hidden = await blocked_ids(self.session, viewer.id)
        return query.where(Recipe.author_id.not_in(hidden)) if hidden else query

    async def _keyset_page(
        self, query: Any, viewer: CurrentUser | None, cursor: str | None, limit: int
    ) -> Page[RecipeSummary]:
        query = await self._hide_blocked(query, viewer)
        if cursor:
            c = decode_cursor(cursor)
            try:
                at, rid = datetime.fromisoformat(c["at"]), uuid.UUID(str(c["id"]))
            except (KeyError, ValueError) as exc:
                raise BadRequestError("Invalid cursor.", code="invalid_cursor") from exc
            query = query.where(
                or_(Recipe.published_at < at, and_(Recipe.published_at == at, Recipe.id < rid))
            )
        rows = list(
            (
                await self.session.execute(
                    query.order_by(Recipe.published_at.desc(), Recipe.id.desc()).limit(limit + 1)
                )
            ).scalars()
        )
        return await self._page(rows, limit, viewer, lambda r: {"at": r.published_at, "id": r.id})

    # ── Fork (PLAN 3.5) ────────────────────────────────────────────────────

    async def fork(self, viewer: CurrentUser, recipe_id: uuid.UUID) -> RecipeSaveResult:
        source = await repository.load_aggregate(self.session, recipe_id)
        if (
            source is None
            or not can_view(source, viewer)
            or source.status is not RecipeStatus.PUBLISHED
        ):
            raise NotFoundError("Recipe not found.")
        await self.session.commit()
        document = await self.get(viewer, recipe_id)
        await self.session.commit()
        data = fork_input(document)
        result = await self.create(viewer, data)
        async with self.session.begin():
            revision_id = await self.session.scalar(
                select(RecipeRevision.id)
                .where(RecipeRevision.recipe_id == recipe_id)
                .order_by(RecipeRevision.revision_number.desc())
                .limit(1)
            )
            forked = await self.session.get(Recipe, result.id)
            original = await self.session.get(Recipe, recipe_id, with_for_update=True)
            if forked is None or original is None:  # pragma: no cover - just created/loaded
                raise NotFoundError("Recipe not found.")
            forked.forked_from_id = recipe_id
            forked.forked_from_revision_id = revision_id
            original.fork_count += 1
            if original.author_id != viewer.id:
                from app.modules.notifications.dispatch import notify
                from app.modules.social.models import NotificationType

                await notify(
                    self.session,
                    original.author_id,
                    NotificationType.FORK,
                    viewer.id,
                    entity_type="recipe",
                    entity_id=forked.id,
                    data={"recipe_id": str(original.id), "recipe_title": original.title},
                )
        return result.model_copy(update={"forked_from_id": recipe_id})

    async def list_by_author(
        self, viewer: CurrentUser | None, handle: str, *, cursor: str | None, limit: int
    ) -> Page[RecipeSummary]:
        author = await self.session.scalar(
            select(User).where(User.handle == handle.lower(), User.deleted_at.is_(None))
        )
        if author is None:
            raise NotFoundError("User not found.")
        query = select(Recipe).where(Recipe.author_id == author.id, _public_listing_filter())
        if cursor:
            c = decode_cursor(cursor)
            at, rid = datetime.fromisoformat(c["at"]), uuid.UUID(c["id"])
            query = query.where(
                or_(Recipe.published_at < at, and_(Recipe.published_at == at, Recipe.id < rid))
            )
        rows = list(
            (
                await self.session.execute(
                    query.order_by(Recipe.published_at.desc(), Recipe.id.desc()).limit(limit + 1)
                )
            ).scalars()
        )
        return await self._page(rows, limit, viewer, lambda r: {"at": r.published_at, "id": r.id})

    async def list_mine(
        self, viewer: CurrentUser, *, status: RecipeStatus | None, cursor: str | None, limit: int
    ) -> Page[RecipeSummary]:
        query = select(Recipe).where(Recipe.author_id == viewer.id, Recipe.deleted_at.is_(None))
        if status is not None:
            query = query.where(Recipe.status == status)
        if cursor:
            c = decode_cursor(cursor)
            at, rid = datetime.fromisoformat(c["at"]), uuid.UUID(c["id"])
            query = query.where(
                or_(Recipe.updated_at < at, and_(Recipe.updated_at == at, Recipe.id < rid))
            )
        rows = list(
            (
                await self.session.execute(
                    query.order_by(Recipe.updated_at.desc(), Recipe.id.desc()).limit(limit + 1)
                )
            ).scalars()
        )
        return await self._page(rows, limit, viewer, lambda r: {"at": r.updated_at, "id": r.id})

    async def revisions(self, viewer: CurrentUser, recipe_id: uuid.UUID) -> list[Revision]:
        await self._owned(viewer, recipe_id)
        rows = (
            await self.session.execute(
                select(RecipeRevision)
                .where(RecipeRevision.recipe_id == recipe_id)
                .order_by(RecipeRevision.revision_number.desc())
            )
        ).scalars()
        return [Revision(revision_number=r.revision_number, created_at=r.created_at) for r in rows]

    async def revision(
        self, viewer: CurrentUser, recipe_id: uuid.UUID, number: int
    ) -> RevisionDetail:
        await self._owned(viewer, recipe_id)
        row = await self.session.scalar(
            select(RecipeRevision).where(
                RecipeRevision.recipe_id == recipe_id, RecipeRevision.revision_number == number
            )
        )
        if row is None:
            raise NotFoundError("Revision not found.")
        return RevisionDetail(
            revision_number=row.revision_number,
            created_at=row.created_at,
            snapshot=RecipeDocument.model_validate(row.snapshot),
        )

    # ── Internals ──────────────────────────────────────────────────────────

    async def _owned(self, viewer: CurrentUser, recipe_id: uuid.UUID) -> Recipe:
        recipe = await self.session.scalar(
            select(Recipe).where(Recipe.id == recipe_id, Recipe.deleted_at.is_(None))
        )
        if recipe is None or recipe.author_id != viewer.id:
            raise NotFoundError("Recipe not found.")
        return recipe

    async def _editable(
        self, viewer: CurrentUser, recipe_id: uuid.UUID, if_match: int | None
    ) -> Recipe:
        recipe = await repository.load_aggregate(self.session, recipe_id, for_update=True)
        # Only the author edits; others get 404 so private recipes stay invisible.
        if recipe is None or recipe.author_id != viewer.id:
            raise NotFoundError("Recipe not found.")
        if if_match is not None and if_match != recipe.version:
            raise PreconditionFailedError(
                "The recipe was changed elsewhere. Reload it and try again.",
                code="version_conflict",
                extra={"current_version": recipe.version},
            )
        return recipe

    async def _author(self, recipe: Recipe) -> User:
        author = await self.session.get(User, recipe.author_id)
        if author is None:  # pragma: no cover - FK guarantees it
            raise NotFoundError("Recipe not found.")
        return author

    async def _ctx(
        self,
        recipe: Recipe,
        viewer: CurrentUser | None,
        *,
        can_edit: bool | None = None,
        servings: Decimal | None = None,
        system: MeasurementSystem | None = None,
    ) -> RenderContext:
        media_ids = {recipe.cover_media_id, *(g.media_id for g in recipe.gallery)}
        media_ids |= {st.media_id for s in recipe.step_sections for st in s.steps}
        media_ids.discard(None)
        media = await self._media(media_ids)  # type: ignore[arg-type]
        cuisine = await self.session.get(Cuisine, recipe.cuisine_id) if recipe.cuisine_id else None
        author = await self._author(recipe)
        factor = None
        if servings is not None:
            factor = scale_factor(recipe.servings_amount, min(servings, MAX_SCALE_SERVINGS))
        catalog = await catalog_snapshot(self.session)
        # Lines linked to an ingredient outside the catalog: one the author added that waits
        # for approval (shown to them only) or one that was turned down.
        unknown = any(
            i.ingredient_id is not None and i.ingredient_id not in catalog.items
            for s in recipe.ingredient_sections
            for i in s.items
        )
        return RenderContext(
            settings=self.settings,
            locale=viewer.locale if viewer else recipe.language,
            content_locale=recipe.language,
            media=media,
            cuisine=cuisine,
            can_edit=can_edit
            if can_edit is not None
            else bool(viewer and viewer.id == recipe.author_id),
            scale_factor=factor,
            scale_servings=servings,
            system=system,
            avatars=await avatar_urls(self.session, self.settings, [author]),
            catalog=catalog,
            own_ingredients=await own_suggestions(self.session, viewer.id)
            if viewer is not None and viewer.id == recipe.author_id and unknown
            else {},
        )

    async def _media(self, ids: Iterable[uuid.UUID]) -> dict[uuid.UUID, Media]:
        wanted = list(ids)
        if not wanted:
            return {}
        rows = (await self.session.execute(select(Media).where(Media.id.in_(wanted)))).scalars()
        return {m.id: m for m in rows}

    async def _save_result(
        self, recipe: Recipe, viewer: CurrentUser, id_map: dict[str, uuid.UUID]
    ) -> RecipeSaveResult:
        # Reload so collection ordering and server defaults reflect the database.
        await self.session.refresh(recipe, ["created_at", "updated_at"])
        document = to_document(recipe, await self._author(recipe), await self._ctx(recipe, viewer))
        return RecipeSaveResult(**document.model_dump(), id_map=id_map)

    async def _page(
        self,
        rows: list[Recipe],
        limit: int,
        viewer: CurrentUser | None,
        key: Any,
    ) -> Page[RecipeSummary]:
        has_more = len(rows) > limit
        rows = rows[:limit]
        authors = (
            {
                u.id: u
                for u in (
                    await self.session.execute(
                        select(User).where(User.id.in_({r.author_id for r in rows}))
                    )
                ).scalars()
            }
            if rows
            else {}
        )
        media = await self._media(r.cover_media_id for r in rows if r.cover_media_id)
        ctx = RenderContext(
            settings=self.settings,
            locale=viewer.locale if viewer else "he",
            content_locale="he",  # summaries contain no ingredient lines
            media=media,
            avatars=await avatar_urls(self.session, self.settings, authors.values()),
        )
        items = [to_summary_out(r, authors[r.author_id], ctx) for r in rows]
        next_cursor = encode_cursor(key(rows[-1])) if has_more and rows else None
        return Page[RecipeSummary](items=items, next_cursor=next_cursor)

    async def _refresh_author_count(self, author_id: uuid.UUID) -> None:
        count = await self.session.scalar(
            select(func.count())
            .select_from(Recipe)
            .where(Recipe.author_id == author_id, _public_listing_filter())
        )
        author = await self.session.get(User, author_id)
        if author is not None:
            author.recipe_count = int(count or 0)


def _count(errors: list[FieldError]) -> str:
    n = len(errors)
    return f"{n} field{'s are' if n != 1 else ' is'} invalid."
