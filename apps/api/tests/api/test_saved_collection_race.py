"""Two requests that both find no "Saved" collection must not break the one-default index."""

from typing import Any

import pytest
from httpx import AsyncClient
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.social.models import Collection
from app.modules.social.service import SocialService
from tests.helpers import bearer, verified_session


async def test_default_collection_created_by_another_request(
    client: AsyncClient, db: AsyncSession, monkeypatch: pytest.MonkeyPatch
) -> None:
    session = await verified_session(client, db, handle="saver", email="saver@example.com")
    token = session["access_token"]
    # The other request: it created the default collection first.
    assert (await client.get("/v1/collections", headers=bearer(token))).status_code == 200

    # This request looked before the other one finished, so its first look finds nothing.
    real = SocialService._find_default
    calls = 0

    async def first_look_misses(self: SocialService, owner_id: Any) -> Collection | None:
        nonlocal calls
        calls += 1
        return None if calls == 1 else await real(self, owner_id)

    monkeypatch.setattr(SocialService, "_find_default", first_look_misses)
    r = await client.get("/v1/collections", headers=bearer(token))
    assert r.status_code == 200, r.text
    assert [c["is_default"] for c in r.json()] == [True]
    count = await db.scalar(
        select(func.count()).select_from(Collection).where(Collection.is_default.is_(True))
    )
    assert count == 1
