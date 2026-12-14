import json
import random
from collections import Counter
from datetime import datetime
from pathlib import Path
from typing import Any

import pytest
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.tools import clear_recipes, daily_traffic
from app.tools.clear_recipes import clear, load_accounts
from app.tools.daily_traffic import ISRAEL, Traffic, is_shabbat, validate_pool
from app.tools.post_content import PlanError, Poster
from tests.conftest import RunJobs
from tests.helpers import DEFAULT_PASSWORD, bearer, verified_session
from tests.images import jpeg_bytes

ACCOUNTS = {
    "dana": {"login": "dana@example.com", "password_env": "DANA_PASSWORD"},
    "avi": {"login": "avi_cohen", "password_env": "AVI_PASSWORD"},
}


def _recipe(title: str) -> dict[str, Any]:
    return {
        "title": title,
        "language": "he",
        "ingredient_sections": [{"items": [{"raw_text": "6 ביצים", "name": "ביצים"}]}],
        "step_sections": [{"steps": [{"text": "מטגנים בצל ומוסיפים עגבניות."}]}],
    }


POOL: dict[str, Any] = {
    "recipes": [
        {
            "key": "shakshuka",
            "author": "dana",
            "kind": "cooked",
            "categories": ["breakfast"],
            "recipe": _recipe("שקשוקה"),
            "cover": "cover.jpg",
            "credit": "צילום: Joe Mahoney, CC BY 2.0, Wikimedia Commons",
        },
        {"key": "salad", "author": "avi", "kind": "fresh", "recipe": _recipe("סלט")},
    ],
    "comments": {"he": {"cooked": [["כמה חריף?", "קצת"]], "fresh": [["טעים!", None]]}},
    "cooked_notes": {"he": {"cooked": ["יצא מעולה"], "fresh": ["רענן"]}},
    "replies": {"he": ["תודה!"]},
    "cooked_photos": {"shakshuka": [{"url": "cover.jpg", "alt": "שקשוקה במחבת"}]},
}


async def _two_accounts(
    client: AsyncClient, db: AsyncSession, monkeypatch: pytest.MonkeyPatch
) -> None:
    await verified_session(client, db)
    await verified_session(client, db, email="avi@example.com", display_name="Avi Cohen")
    monkeypatch.setenv("DANA_PASSWORD", DEFAULT_PASSWORD)
    monkeypatch.setenv("AVI_PASSWORD", DEFAULT_PASSWORD)


async def _poster(client: AsyncClient, tmp_path: Path, run_jobs: RunJobs) -> Poster:
    async def process() -> None:
        await run_jobs()

    poster = Poster(client, {"accounts": ACCOUNTS, "steps": []}, base_dir=tmp_path, wait=process)
    await poster.sign_in_all()
    return poster


async def test_traffic_posts_from_the_pool_and_acts_like_members(
    client: AsyncClient,
    db: AsyncSession,
    run_jobs: RunJobs,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    await _two_accounts(client, db, monkeypatch)
    (tmp_path / "cover.jpg").write_bytes(jpeg_bytes())
    validate_pool(POOL)
    poster = await _poster(client, tmp_path, run_jobs)
    state: dict[str, Any] = {}

    for seed in range(6):
        traffic = Traffic(poster, POOL, state, random.Random(seed), recipe_chance=1.0)  # noqa: S311
        report = await traffic.run()
        assert report.failed == []
        assert report.browsed > 0

    # Both pool recipes went up once each, with the photo credit, and nothing twice.
    assert set(state["posted"]) == {"shakshuka", "salad"}
    shak = (await client.get(f"/v1/recipes/{state['posted']['shakshuka']}")).json()
    assert shak["status"] == "published"
    assert shak["visibility"] == "public"
    assert shak["description"].endswith("Wikimedia Commons")
    assert shak["cover"] is not None
    mine = await client.get("/v1/me/recipes", headers=bearer(poster.accounts["dana"].token))
    assert [r["title"] for r in mine.json()["items"]] == ["שקשוקה"]
    assert len(state["done"]) == len(set(state["done"]))

    # A run with nothing left in the pool still browses and acts.
    rng = random.Random(99)  # noqa: S311
    report = await Traffic(poster, POOL, state, rng, recipe_chance=1.0).run()
    assert report.failed == []
    assert len(state["posted"]) == 2


async def test_clear_removes_recipe_content_and_keeps_accounts(
    client: AsyncClient,
    db: AsyncSession,
    run_jobs: RunJobs,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    await _two_accounts(client, db, monkeypatch)
    other = await verified_session(client, db, email="real@example.com", display_name="Real User")
    real = (
        await client.post(
            "/v1/recipes",
            json={**_recipe("עוגת שמרים"), "visibility": "public"},
            headers=bearer(other["access_token"]),
        )
    ).json()
    await client.post(
        f"/v1/recipes/{real['id']}/publish",
        headers={**bearer(other["access_token"]), "If-Match": f'"{real["version"]}"'},
    )
    poster = await _poster(client, tmp_path, run_jobs)
    await poster.run_steps(
        [
            {"as": "dana", "do": "recipe", "ref": "a", "recipe": _recipe("שקשוקה")},
            {
                "as": "dana",
                "do": "recipe",
                "ref": "d",
                "recipe": _recipe("טיוטה"),
                "publish": False,
            },
            {"as": "avi", "do": "fork", "recipe": "a", "ref": "f"},
            {"as": "avi", "do": "comment", "recipe": "a", "body": "יפה"},
            {"as": "avi", "do": "comment", "recipe": real["id"], "body": "נראה טוב"},
            {"as": "dana", "do": "cooked", "recipe": real["id"], "note": "הכנתי"},
            {"as": "dana", "do": "like", "recipe": real["id"]},
            {"as": "avi", "do": "rate", "recipe": real["id"], "stars": 4},
            {"as": "avi", "do": "follow", "user": "dana_levi"},
        ]
    )

    counts: Counter[str] = Counter()
    await clear(poster, counts)

    assert counts["recipes"] == 3
    assert counts["comments"] == 1
    assert counts["cooked posts"] == 1
    listed = (await client.get("/v1/recipes", params={"sort": "new"})).json()["items"]
    assert [r["id"] for r in listed] == [real["id"]]
    comments = (await client.get(f"/v1/recipes/{real['id']}/comments")).json()["items"]
    assert comments == []
    assert (await client.get(f"/v1/recipes/{real['id']}/cooked")).json()["items"] == []
    dana = poster.accounts["dana"]
    seen = await client.get(f"/v1/recipes/{real['id']}", headers=bearer(dana.token))
    assert seen.json()["viewer"]["liked"] is False
    # Accounts and follows stay.
    assert (await client.get("/v1/users/dana_levi")).status_code == 200
    following = await client.get(f"/v1/users/{poster.accounts['avi'].user_id}/following")
    assert [u["handle"] for u in following.json()["items"]] == ["dana_levi"]

    again: Counter[str] = Counter()
    await clear(poster, again)
    assert again["recipes"] == 0


def test_shabbat_is_friday_afternoon_to_saturday_night() -> None:
    assert is_shabbat(datetime(2026, 12, 19, 10, 0, tzinfo=ISRAEL))  # Saturday
    assert is_shabbat(datetime(2026, 12, 18, 16, 0, tzinfo=ISRAEL))  # Friday afternoon
    assert not is_shabbat(datetime(2026, 12, 18, 11, 0, tzinfo=ISRAEL))  # Friday morning
    assert not is_shabbat(datetime(2026, 12, 20, 9, 0, tzinfo=ISRAEL))  # Sunday


def test_pool_and_accounts_are_checked(tmp_path: Path) -> None:
    with pytest.raises(PlanError, match="unique 'key'"):
        validate_pool({"recipes": [{"recipe": {}}]})
    with pytest.raises(PlanError, match="needs a 'credit'"):
        validate_pool({"recipes": [{"key": "a", "recipe": {}, "cover": "x.jpg"}]})
    path = tmp_path / "accounts.json"
    path.write_text(json.dumps({"accounts": ACCOUNTS}), encoding="utf-8")
    assert load_accounts(path) == ACCOUNTS
    path.write_text("[]", encoding="utf-8")
    with pytest.raises(PlanError, match="object of accounts"):
        load_accounts(path)


def test_clis_check_their_input(tmp_path: Path, capsys: pytest.CaptureFixture[str]) -> None:
    assert clear_recipes.main([str(tmp_path / "missing.json"), "--base-url", "http://x"]) == 1
    (tmp_path / "accounts.json").write_text(json.dumps(ACCOUNTS), encoding="utf-8")
    (tmp_path / "pool.json").write_text(json.dumps({"recipes": "no"}), encoding="utf-8")
    code = daily_traffic.main([str(tmp_path), "--base-url", "http://x"])
    out = capsys.readouterr()
    assert code == 1 or "Shabbat" in out.out
