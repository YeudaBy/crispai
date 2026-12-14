"""Ingredients that authors add when the catalog has no match.

A new ingredient starts `pending`: its author can link recipe lines to it and sees it at once,
while everyone else sees those lines without a catalog link. Staff approve it (it joins the
catalog for everyone) or reject it, optionally pointing its lines at an existing ingredient.
"""

import secrets
import uuid
from dataclasses import dataclass

from sqlalchemy import func, select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.auth_deps import CurrentUser
from app.core.config import Settings
from app.core.errors import ConflictError, FieldError, NotFoundError, ValidationFailedError
from app.modules.ingredients.catalog import CATEGORIES
from app.modules.ingredients.domain.matcher import normalize
from app.modules.ingredients.schemas import (
    AdminIngredientSuggestion,
    ApproveSuggestionIn,
    IngredientRef,
    IngredientSuggestIn,
    RejectSuggestionIn,
    SuggestionStatus,
)
from app.modules.ingredients.service import (
    build_snapshot,
    catalog_snapshot,
    own_suggestions,
    text_locale,
    to_item,
    to_ref,
)
from app.modules.moderation.audit import RequestMeta, record
from app.modules.recipes.models import RecipeIngredient
from app.modules.taxonomy.models import IngredientCatalog
from app.modules.users.models import User
from app.modules.users.service import to_summary

# Enough for a busy author; more waiting at once usually means something is wrong.
MAX_PENDING = 50


def _invalid(field: str, code: str, message: str) -> ValidationFailedError:
    return ValidationFailedError(
        message, errors=[FieldError(loc=["body", field], code=code, message=message)]
    )


def _check_category(category: str | None) -> None:
    if category is not None and category not in CATEGORIES:
        raise _invalid("category", "unknown_category", "Unknown category.")


@dataclass(frozen=True, slots=True)
class Suggested:
    ingredient: IngredientRef
    created: bool


async def suggest(
    session: AsyncSession, settings: Settings, user: CurrentUser, body: IngredientSuggestIn
) -> Suggested:
    """Adds an ingredient for this author, or returns the one that already has this name."""
    _check_category(body.category)
    locale = text_locale(body.name)
    key = normalize(body.name)
    if not key:
        raise _invalid("name", "empty_name", "Write a name.")
    snapshot = await catalog_snapshot(session)
    found = snapshot.match(body.name)
    if found is not None and found[1].confidence >= 1.0 and normalize(found[1].text) == key:
        return Suggested(to_ref(settings, found[0], snapshot, locale), created=False)

    mine = await own_suggestions(session, user.id)
    for item in mine.values():
        if any(normalize(name) == key for name in item.names.values()):
            return Suggested(to_ref(settings, item, snapshot, locale, pending=True), created=False)
    if len(mine) >= MAX_PENDING:
        raise ConflictError(
            "Too many new ingredients are waiting for review. Try again once some are approved.",
            code="too_many_pending",
        )

    row = IngredientCatalog(
        slug=f"user-{secrets.token_hex(6)}",
        names={locale: body.name},
        category=body.category,
        status=SuggestionStatus.PENDING.value,
        created_by_id=user.id,
    )
    session.add(row)
    await session.flush()
    return Suggested(to_ref(settings, to_item(row), snapshot, locale, pending=True), created=True)


async def search_own(
    session: AsyncSession, settings: Settings, user_id: uuid.UUID, q: str, locale: str, limit: int
) -> list[IngredientRef]:
    """This author's waiting ingredients that match a search."""
    mine = await own_suggestions(session, user_id)
    if not mine:
        return []
    snapshot = await catalog_snapshot(session)
    index = build_snapshot(mine.values()).index
    return [
        to_ref(settings, mine[key], snapshot, locale, pending=True)
        for key in index.search(q, limit)
    ]


# ── Staff review ───────────────────────────────────────────────────────────


async def _linked_lines(session: AsyncSession, ids: list[uuid.UUID]) -> dict[uuid.UUID, int]:
    if not ids:
        return {}
    rows = await session.execute(
        select(RecipeIngredient.ingredient_id, func.count())
        .where(RecipeIngredient.ingredient_id.in_(ids))
        .group_by(RecipeIngredient.ingredient_id)
    )
    return {key: count for key, count in rows.all() if key is not None}


async def _to_admin(
    session: AsyncSession,
    settings: Settings,
    rows: list[IngredientCatalog],
) -> list[AdminIngredientSuggestion]:
    snapshot = await catalog_snapshot(session)
    counts = await _linked_lines(session, [r.id for r in rows])
    author_ids = {r.created_by_id for r in rows if r.created_by_id}
    authors = (
        {
            u.id: u
            for u in (await session.execute(select(User).where(User.id.in_(author_ids)))).scalars()
        }
        if author_ids
        else {}
    )
    out: list[AdminIngredientSuggestion] = []
    for row in rows:
        similar_ids: list[uuid.UUID] = []
        for name in row.names.values():
            for key in snapshot.index.search(name, 3):
                if key not in similar_ids and key != row.id:
                    similar_ids.append(key)
        author = authors.get(row.created_by_id) if row.created_by_id else None
        out.append(
            AdminIngredientSuggestion(
                id=row.id,
                slug=row.slug,
                names=dict(row.names),
                category=row.category,
                status=SuggestionStatus(row.status),
                created_at=row.created_at,
                created_by=to_summary(author) if author else None,
                lines=counts.get(row.id, 0),
                similar=[
                    to_ref(settings, snapshot.items[key], snapshot, "he") for key in similar_ids[:3]
                ],
            )
        )
    return out


async def list_suggestions(
    session: AsyncSession, settings: Settings, status: SuggestionStatus, limit: int
) -> list[AdminIngredientSuggestion]:
    """Ingredients authors added. Waiting ones oldest first, the rest newest first."""
    order = (
        IngredientCatalog.created_at.asc()
        if status is SuggestionStatus.PENDING
        else IngredientCatalog.updated_at.desc()
    )
    rows = (
        await session.execute(
            select(IngredientCatalog)
            .where(
                IngredientCatalog.created_by_id.is_not(None),
                IngredientCatalog.status == status.value,
            )
            .order_by(order, IngredientCatalog.id)
            .limit(limit)
        )
    ).scalars()
    return await _to_admin(session, settings, list(rows))


async def _pending(session: AsyncSession, suggestion_id: uuid.UUID) -> IngredientCatalog:
    row = await session.get(IngredientCatalog, suggestion_id, with_for_update=True)
    if row is None or row.created_by_id is None:
        raise NotFoundError("No such suggestion.")
    if row.status != SuggestionStatus.PENDING.value:
        raise ConflictError("This suggestion was already reviewed.", code="already_reviewed")
    return row


def _snapshot_of(row: IngredientCatalog) -> dict[str, object]:
    return {
        "names": dict(row.names),
        "category": row.category,
        "parent_id": str(row.parent_id) if row.parent_id else None,
        "status": row.status,
    }


async def approve(
    session: AsyncSession,
    settings: Settings,
    staff: CurrentUser,
    meta: RequestMeta,
    suggestion_id: uuid.UUID,
    body: ApproveSuggestionIn,
) -> AdminIngredientSuggestion:
    row = await _pending(session, suggestion_id)
    _check_category(body.category)
    if body.parent_id is not None:
        snapshot = await catalog_snapshot(session)
        if body.parent_id not in snapshot.items:
            raise _invalid("parent_id", "unknown_ingredient", "Unknown catalog ingredient.")
    before = _snapshot_of(row)
    names = dict(row.names)
    if body.name_he:
        names["he"] = body.name_he
    if body.name_en:
        names["en"] = body.name_en
    row.names = names
    if body.category is not None:
        row.category = body.category
    if body.parent_id is not None:
        row.parent_id = body.parent_id
    row.status = SuggestionStatus.ACTIVE.value
    record(
        session,
        staff,
        meta,
        action="ingredient.approve",
        target_type="ingredient",
        target_id=row.id,
        before=before,
        after=_snapshot_of(row),
    )
    await session.flush()
    return (await _to_admin(session, settings, [row]))[0]


async def reject(
    session: AsyncSession,
    settings: Settings,
    staff: CurrentUser,
    meta: RequestMeta,
    suggestion_id: uuid.UUID,
    body: RejectSuggestionIn,
) -> AdminIngredientSuggestion:
    row = await _pending(session, suggestion_id)
    target = body.merge_into_id
    if target is not None and target not in (await catalog_snapshot(session)).items:
        raise _invalid("merge_into_id", "unknown_ingredient", "Unknown catalog ingredient.")
    before = _snapshot_of(row)
    # Lines keep the author's intent when there is a same-meaning ingredient. Otherwise they
    # go back to "never looked up", so the next catalog sync can match them on its own.
    await session.execute(
        update(RecipeIngredient)
        .where(RecipeIngredient.ingredient_id == row.id)
        .values(
            ingredient_id=target,
            match_source="author" if target is not None else None,
        )
    )
    row.status = SuggestionStatus.REJECTED.value
    record(
        session,
        staff,
        meta,
        action="ingredient.reject",
        target_type="ingredient",
        target_id=row.id,
        before=before,
        after={**_snapshot_of(row), "merge_into_id": str(target) if target else None},
    )
    await session.flush()
    return (await _to_admin(session, settings, [row]))[0]
