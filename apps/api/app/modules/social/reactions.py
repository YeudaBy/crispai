"""Emoji reactions: one per person per recipe, comment or cooked post."""

import uuid
from collections.abc import Iterable

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.social.models import Reaction, ReactionTarget
from app.modules.social.reaction_types import ReactionCount, ReactionEmoji, ReactionSummary

_ORDER = list(ReactionEmoji)


async def summaries(
    session: AsyncSession,
    viewer_id: uuid.UUID | None,
    target_type: ReactionTarget,
    ids: Iterable[uuid.UUID],
) -> dict[uuid.UUID, ReactionSummary]:
    """Reaction counts (and the viewer's own) for many items of one kind, in two queries.
    Items nobody reacted to are left out; use `ReactionSummary()` for them."""
    wanted = list(set(ids))
    if not wanted:
        return {}
    where = (Reaction.target_type == target_type, Reaction.target_id.in_(wanted))
    rows = await session.execute(
        select(Reaction.target_id, Reaction.emoji, func.count())
        .where(*where)
        .group_by(Reaction.target_id, Reaction.emoji)
    )
    counts: dict[uuid.UUID, list[ReactionCount]] = {}
    for target_id, emoji, count in rows:
        counts.setdefault(target_id, []).append(ReactionCount(emoji=emoji, count=count))
    mine: dict[uuid.UUID, ReactionEmoji] = {}
    if viewer_id is not None and counts:
        own = await session.execute(
            select(Reaction.target_id, Reaction.emoji).where(*where, Reaction.user_id == viewer_id)
        )
        mine = dict(own.all())
    return {
        target_id: ReactionSummary(
            counts=sorted(items, key=lambda c: (-c.count, _ORDER.index(c.emoji))),
            mine=mine.get(target_id),
        )
        for target_id, items in counts.items()
    }


async def summary(
    session: AsyncSession,
    viewer_id: uuid.UUID | None,
    target_type: ReactionTarget,
    target_id: uuid.UUID,
) -> ReactionSummary:
    found = await summaries(session, viewer_id, target_type, [target_id])
    return found.get(target_id, ReactionSummary())
