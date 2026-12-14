import argparse
import copy
import json
import random
from collections import Counter
from datetime import datetime
from pathlib import Path
from typing import Any

import httpx
import pytest
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.tools import clear_recipes, daily_traffic, traffic_pool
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
        rng = random.Random(seed)  # noqa: S311
        traffic = Traffic(poster, POOL, state, rng, recipes=(1, 1), actions=(3, 8))
        report = await traffic.run()
        assert report.failed == []
        assert report.browsed > 0

    # Both pool recipes went up once each, with the photo credit, then members' copies.
    assert {"shakshuka", "salad"} <= set(state["posted"])
    assert all("~" in key for key in set(state["posted"]) - {"shakshuka", "salad"})
    shak = (await client.get(f"/v1/recipes/{state['posted']['shakshuka']}")).json()
    assert shak["status"] == "published"
    assert shak["visibility"] == "public"
    assert shak["description"].endswith("Wikimedia Commons")
    assert shak["cover"] is not None
    assert len(state["done"]) == len(set(state["done"]))


async def test_traffic_posts_copies_once_the_pool_is_up_and_prunes_them(
    client: AsyncClient,
    db: AsyncSession,
    run_jobs: RunJobs,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    await _two_accounts(client, db, monkeypatch)
    (tmp_path / "cover.jpg").write_bytes(jpeg_bytes())
    poster = await _poster(client, tmp_path, run_jobs)
    state: dict[str, Any] = {}
    gone: list[str] = []
    for seed in range(5):
        before = dict(state.get("posted", {}))
        rng = random.Random(seed)  # noqa: S311
        report = await Traffic(
            poster, POOL, state, rng, recipes=(3, 3), actions=(0, 0), keep=4
        ).run()
        assert report.failed == []
        gone += [rid for key, rid in before.items() if key not in state["posted"]]
        # Never more than keep plus one run's recipes; the pool originals are never pruned.
        assert len(state["posted"]) <= 4 + 3
        assert {"shakshuka", "salad"} <= set(state["posted"])

    copies = {key: rid for key, rid in state["posted"].items() if "~" in key}
    assert copies
    assert gone
    for rid in gone:
        assert (await client.get(f"/v1/recipes/{rid}")).status_code == 404
    titles, forks = set(), 0
    for rid in copies.values():
        doc = (await client.get(f"/v1/recipes/{rid}")).json()
        assert doc["status"] == "published"
        known = state["recipes"][rid]
        # A copy is always by the other member, never the pool recipe's own author.
        assert known["author"] != state["recipes"][state["posted"][known["key"]]]["author"]
        if doc.get("forked_from_id"):
            forks += 1
        else:
            titles.add(doc["title"])
    marked = [rid for rid in copies.values() if state["recipes"][rid]["copy"].endswith(":fork")]
    assert forks == len(marked)
    assert forks > 0
    assert titles
    assert titles <= {
        v.format(t=t) for v in daily_traffic.VARIANTS["he"] for t in ("שקשוקה", "סלט")
    }
    assert len({m for m in state["done"] if m.startswith("copy:")}) == len(copies)


def _with_photos(pool: dict[str, Any]) -> dict[str, Any]:
    """The same pool, its recipes now with two steps and three photos each."""
    pool = copy.deepcopy(pool)
    for entry in pool["recipes"]:
        entry.pop("cover", None)
        entry["recipe"]["step_sections"][0]["steps"].append({"text": "מגישים חם."})
        entry["photos"] = [
            {"url": name, "alt": entry["recipe"]["title"], "credit": f"Photo: {name}, CC BY 4.0"}
            for name in ("cover.jpg", "step1.jpg", "step2.jpg")
        ]
    return pool


async def test_traffic_adds_photos_to_new_and_earlier_recipes(
    client: AsyncClient,
    db: AsyncSession,
    run_jobs: RunJobs,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    await _two_accounts(client, db, monkeypatch)
    for name in ("cover.jpg", "step1.jpg", "step2.jpg"):
        (tmp_path / name).write_bytes(jpeg_bytes())
    poster = await _poster(client, tmp_path, run_jobs)
    plain = copy.deepcopy(POOL)
    for entry in plain["recipes"]:
        entry.pop("cover", None)
    state: dict[str, Any] = {}

    # An older helper posted both pool recipes with no photos at all.
    rng = random.Random(1)  # noqa: S311
    await Traffic(poster, plain, state, rng, recipes=(2, 2), actions=(0, 0)).run()
    for rid in state["recipes"]:
        state["recipes"][rid].pop("dressed")
        assert (await client.get(f"/v1/recipes/{rid}")).json()["cover"] is None

    monkeypatch.setattr(daily_traffic, "COVER_CHANCE", 1.0)
    monkeypatch.setattr(daily_traffic, "STEP_PHOTO_CHANCE", 1.0)
    pool = _with_photos(POOL)
    validate_pool(pool)
    rng = random.Random(2)  # noqa: S311
    report = await Traffic(poster, pool, state, rng, recipes=(2, 2), actions=(0, 0)).run()
    assert report.failed == []

    # The earlier recipes were edited by their authors, and the new copies came with photos.
    for rid, known in state["recipes"].items():
        assert known["dressed"] is True
        doc = (await client.get(f"/v1/recipes/{rid}")).json()
        if doc.get("forked_from_id"):
            continue
        assert doc["status"] == "published"
        assert doc["cover"] is not None
        steps = [st for sec in doc["step_sections"] for st in sec["steps"]]
        assert any(st.get("media") for st in steps)
        assert "Photo: cover.jpg, CC BY 4.0" in doc["description"]


async def test_a_photo_that_fails_does_not_stop_the_post(
    client: AsyncClient,
    db: AsyncSession,
    run_jobs: RunJobs,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    await _two_accounts(client, db, monkeypatch)
    poster = await _poster(client, tmp_path, run_jobs)  # no photo files: every upload fails
    monkeypatch.setattr(daily_traffic, "COVER_CHANCE", 1.0)
    state: dict[str, Any] = {}
    rng = random.Random(3)  # noqa: S311
    report = await Traffic(
        poster, _with_photos(POOL), state, rng, recipes=(2, 2), actions=(0, 0)
    ).run()
    assert report.failed == []
    assert sum("(without photos)" in line for line in report.done) == 2
    for rid in state["recipes"]:
        doc = (await client.get(f"/v1/recipes/{rid}")).json()
        assert doc["cover"] is None
        assert "CC BY" not in (doc["description"] or "")


def _commons(request: httpx.Request) -> httpx.Response:
    """Wikidata and Commons as the pool builder sees them."""
    params = dict(request.url.params)
    action = params.get("action")
    if action == "wbsearchentities":
        hits = {
            "כנפיים ברוטב": [],
            "כנפיים": [
                {"id": "Q1", "label": "wing", "description": "appendage used for flight"},
                {"id": "Q2", "label": "chicken wings", "description": "chicken dish"},
            ],
        }
        return httpx.Response(200, json={"search": hits.get(params["search"], [])})
    if action == "wbgetentities":

        def value(v: str) -> dict[str, Any]:
            return {"mainsnak": {"datavalue": {"value": v}}}

        claims = {"P18": [value("Wings.jpg")], "P373": [value("Chicken wings")]}
        return httpx.Response(200, json={"entities": {params["ids"]: {"claims": claims}}})
    if params.get("list") == "categorymembers":
        members = [
            {"title": t}
            for t in ("File:Wings.jpg", "File:Plate.jpg", "File:Logo.svg", "File:NC.jpg")
        ]
        return httpx.Response(200, json={"query": {"categorymembers": members}})

    def info(name: str, mime: str, license_name: str) -> dict[str, Any]:
        artist = '<a href="//x">Jane Cook</a> (jane@example.com)'
        meta = {"Artist": {"value": artist}, "LicenseShortName": {"value": license_name}}
        return {
            "title": f"File:{name}",
            "imageinfo": [
                {
                    "mime": mime,
                    "width": 2000,
                    "url": f"https://upload.example/{name}",
                    "thumburl": f"https://upload.example/1280px-{name}",
                    "descriptionurl": f"https://commons.example/wiki/File:{name}",
                    "extmetadata": meta,
                }
            ],
        }

    pages = [
        info("Wings.jpg", "image/jpeg", "CC BY-SA 4.0"),
        info("Plate.jpg", "image/jpeg", "Public domain"),
        info("Logo.svg", "image/svg+xml", "CC0"),
        info("NC.jpg", "image/jpeg", "CC BY-NC 2.0"),
    ]
    return httpx.Response(200, json={"query": {"pages": pages}})


async def test_pool_builder_finds_free_photos_with_credits() -> None:
    async with httpx.AsyncClient(transport=httpx.MockTransport(_commons)) as outside:
        finder = traffic_pool.Finder(outside, pause=0)
        photos = await finder.photos_for("כנפיים ברוטב", "he", 6)
    # The bird's wing is skipped, the dish's own picture comes first, and only free images stay.
    assert finder.matched == {"כנפיים ברוטב": "chicken wings"}
    assert [p["url"] for p in photos] == [
        "https://upload.example/1280px-Wings.jpg",
        "https://upload.example/1280px-Plate.jpg",
    ]
    assert photos[0]["credit"] == (
        "צילום: Jane Cook, CC BY-SA 4.0, דרך Wikimedia Commons: "
        "https://commons.example/wiki/File:Wings.jpg"
    )
    assert traffic_pool.queries("מרק עדשים כתומות") == ["מרק עדשים כתומות", "מרק עדשים", "מרק"]


def test_parse_range() -> None:
    assert daily_traffic.parse_range("6-7") == (6, 7)
    assert daily_traffic.parse_range("5") == (5, 5)
    for bad in ("7-6", "x", "-1"):
        with pytest.raises(argparse.ArgumentTypeError):
            daily_traffic.parse_range(bad)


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
