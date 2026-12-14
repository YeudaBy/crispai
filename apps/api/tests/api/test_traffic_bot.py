"""The staging traffic bot: members acting through the public API, with Claude and photos faked."""

import json
import random
from datetime import datetime
from pathlib import Path
from typing import Any

import httpx
import pytest
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.tools import traffic_bot
from app.tools.post_content import Poster
from app.tools.traffic_bot import (
    ISRAEL,
    Catalog,
    Members,
    Photos,
    Report,
    Writer,
    WriterError,
    build_body,
    is_shabbat,
    parse_accounts,
)
from tests.conftest import RunJobs
from tests.helpers import DEFAULT_PASSWORD, verified_session
from tests.images import jpeg_bytes

ACCOUNTS = parse_accounts("dana@example.com=DANA_PASSWORD,avi_cohen=AVI_PASSWORD")


def _recipe(title: str) -> dict[str, Any]:
    """What Claude would return for a recipe."""
    return {
        "title": title,
        "description": "ככה סבתא שלי הייתה מכינה.",
        "photo_search": ["shakshuka"],
        "difficulty": "easy",
        "servings": 4,
        "servings_unit": "מנות",
        "prep_minutes": 10,
        "cook_minutes": 20,
        "rest_minutes": 0,
        "category": "breakfast",
        "cuisine": "",
        "dietary_flags": ["vegetarian", "not_a_flag"],
        "tags": ["ביצים", "#hashtag"],
        "ingredient_sections": [
            {
                "title": "",
                "items": [
                    {"amount": 6, "amount_max": 0, "unit": "", "name": "ביצים", "note": ""},
                    {"amount": 2, "amount_max": 3, "unit": "tbsp", "name": "שמן", "note": ""},
                    {
                        "amount": 1,
                        "amount_max": 0,
                        "unit": "חופן גדול",
                        "name": "עגבניות",
                        "note": "",
                    },
                    {"amount": 0, "amount_max": 0, "unit": "", "name": "מלח", "note": "לפי הטעם"},
                ],
            }
        ],
        "step_sections": [
            {
                "title": "",
                "steps": [
                    {
                        "text": "מטגנים בצל ומוסיפים עגבניות.",
                        "minutes": 10,
                        "time_kind": "cook",
                        "temperature_c": 0,
                        "timer_minutes": 10,
                    },
                    {
                        "text": "שוברים פנימה את הביצים ומכסים.",
                        "minutes": 0,
                        "time_kind": "",
                        "temperature_c": 0,
                        "timer_minutes": 0,
                    },
                ],
            }
        ],
        "tips": "",
    }


def _claude(calls: list[dict[str, Any]], *, stop: str = "end_turn") -> httpx.MockTransport:
    """A fake Messages API: a recipe, or one text per numbered job."""
    titles = iter(f"שקשוקה {n}" for n in range(1, 100))

    def handle(request: httpx.Request) -> httpx.Response:
        body = json.loads(request.content)
        calls.append(body)
        schema = body["output_config"]["format"]["schema"]
        if "texts" in schema["properties"]:
            jobs = body["messages"][0]["content"].splitlines()
            out: dict[str, Any] = {"texts": [f"תגובה {n}" for n in range(len(jobs))]}
        else:
            out = _recipe(next(titles))
        return httpx.Response(
            200,
            json={
                "content": [{"type": "text", "text": json.dumps(out, ensure_ascii=False)}],
                "stop_reason": stop,
                "usage": {"input_tokens": 1000, "output_tokens": 2000},
            },
        )

    return httpx.MockTransport(handle)


class LocalPhotos(Photos):
    """Photos from local files, so the tests never reach the internet."""

    def __init__(self) -> None:
        pass

    async def find(self, terms: list[str], language: str, limit: int = 4) -> list[dict[str, str]]:
        return [
            {"url": name, "alt": "shakshuka", "credit": f"Photo: {name}, CC BY 4.0"}
            for name in ("cover.jpg", "step1.jpg", "step2.jpg")
        ][:limit]


async def _members(
    client: AsyncClient,
    db: AsyncSession,
    run_jobs: RunJobs,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
    calls: list[dict[str, Any]],
    **kwargs: Any,
) -> Members:
    await verified_session(client, db)
    await verified_session(client, db, email="avi@example.com", display_name="Avi Cohen")
    monkeypatch.setenv("DANA_PASSWORD", DEFAULT_PASSWORD)
    monkeypatch.setenv("AVI_PASSWORD", DEFAULT_PASSWORD)
    for name in ("cover.jpg", "step1.jpg", "step2.jpg"):
        (tmp_path / name).write_bytes(jpeg_bytes())

    async def process() -> None:
        await run_jobs()

    plan = {"accounts": ACCOUNTS, "steps": []}
    poster = Poster(client, plan, base_dir=tmp_path, wait=process)
    await poster.sign_in_all()
    writer = Writer(httpx.AsyncClient(transport=_claude(calls)), "test-key", Report())
    rng = random.Random(7)  # noqa: S311 - test traffic
    return Members(poster, writer, LocalPhotos(), rng, **kwargs)


async def test_members_post_recipes_with_photos_and_talk_to_each_other(
    client: AsyncClient,
    db: AsyncSession,
    run_jobs: RunJobs,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    monkeypatch.setattr(traffic_bot, "COVER_CHANCE", 1.0)
    monkeypatch.setattr(traffic_bot, "FORK_SHARE", 0.0)
    calls: list[dict[str, Any]] = []
    members = await _members(
        client, db, run_jobs, tmp_path, monkeypatch, calls, recipes=(3, 3), actions=(0, 0)
    )
    report = await members.run()
    assert report.failed == []
    assert sum(" posted " in line for line in report.done) == 3

    feed = (await client.get("/v1/recipes", params={"sort": "new"})).json()["items"]
    assert len(feed) == 3
    doc = (await client.get(f"/v1/recipes/{feed[0]['id']}")).json()
    assert doc["status"] == "published"
    assert doc["cover"] is not None
    assert "Photo: cover.jpg, CC BY 4.0" in doc["description"]
    assert doc["dietary_flags"] == ["vegetarian"]
    assert doc["tags"] == ["ביצים"]
    items = doc["ingredient_sections"][0]["items"]
    assert items[1]["unit"]["code"] == "tbsp"
    assert items[2]["unit_text"] == "חופן גדול"
    assert items[3]["quantity"] is None
    step = doc["step_sections"][0]["steps"][0]
    assert step["timers"][0]["duration_seconds"] == 600
    assert step["time_kind"] == "cook"
    assert report.tokens_out == 2000 * len(calls)
    assert report.cost > 0
    # Each recipe asked Claude to avoid the titles already on the site.
    assert "שקשוקה 1" in calls[-1]["messages"][0]["content"]

    # A second run: now there are recipes to like, rate, comment on and cook.
    members.recipes = (0, 0)
    members.actions = (30, 30)
    report = await members.run()
    assert report.failed == []
    assert any(" commented on " in line for line in report.done)
    comments = (await client.get(f"/v1/recipes/{feed[0]['id']}/comments")).json()["items"]
    for comment in comments:
        assert comment["body"].startswith("תגובה")


async def test_members_go_back_and_add_photos_to_bare_recipes(
    client: AsyncClient,
    db: AsyncSession,
    run_jobs: RunJobs,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    calls: list[dict[str, Any]] = []
    members = await _members(
        client, db, run_jobs, tmp_path, monkeypatch, calls, recipes=(0, 0), actions=(0, 0)
    )
    await members.poster.run_steps(
        [{"as": "dana@example.com", "do": "recipe", "recipe": {**_plain(), "title": "סלט"}}]
    )
    rid = (await client.get("/v1/recipes")).json()["items"][0]["id"]
    assert (await client.get(f"/v1/recipes/{rid}")).json()["cover"] is None

    report = await members.run()
    assert report.failed == []
    assert any("added photos to סלט" in line for line in report.done)
    doc = (await client.get(f"/v1/recipes/{rid}")).json()
    assert doc["status"] == "published"
    assert doc["cover"] is not None
    assert doc["description"].startswith("Photo: cover.jpg, CC BY 4.0")
    # The dish's English name for the photo search came from Claude.
    assert "photo archive" in calls[0]["messages"][0]["content"]


async def test_members_delete_their_oldest_recipes_past_the_limit(
    client: AsyncClient,
    db: AsyncSession,
    run_jobs: RunJobs,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    calls: list[dict[str, Any]] = []
    members = await _members(
        client, db, run_jobs, tmp_path, monkeypatch, calls, recipes=(0, 0), actions=(0, 0), keep=1
    )
    await members.poster.run_steps(
        [
            {"as": "dana@example.com", "do": "recipe", "recipe": {**_plain(), "title": "ראשון"}},
            {"as": "avi_cohen", "do": "recipe", "recipe": {**_plain(), "title": "שני"}},
        ]
    )
    monkeypatch.setattr(traffic_bot, "COVER_CHANCE", 0.0)
    report = await members.run()
    assert sum("deleted an old recipe" in line for line in report.done) == 1
    titles = [r["title"] for r in (await client.get("/v1/recipes")).json()["items"]]
    assert titles == ["שני"]


def _plain() -> dict[str, Any]:
    return {
        "language": "he",
        "ingredient_sections": [{"items": [{"name": "עגבניות"}]}],
        "step_sections": [{"steps": [{"text": "חותכים ומערבבים."}]}],
    }


def test_build_body_drops_what_is_out_of_range() -> None:
    catalog = Catalog(categories={"breakfast": "c1"}, flags={"vegan"}, units={"g"})
    catalog.unit_words["gram"] = "g"
    data = _recipe("x" * 200)
    data["ingredient_sections"][0]["items"][0].update(unit="gram", amount=-3)
    data["step_sections"][0]["steps"][0].update(temperature_c=9000, minutes=99999)
    data["servings"] = 0
    body = build_body(data, "he", catalog)
    assert len(body["title"]) == 120
    item = body["ingredient_sections"][0]["items"][0]
    assert item == {"name": "ביצים", "unit_code": "g"}
    step = body["step_sections"][0]["steps"][0]
    assert "temperature_c" not in step
    assert "minutes" not in step
    assert body["servings"]["amount"] == 4
    assert body["category_ids"] == ["c1"]

    data["step_sections"] = []
    with pytest.raises(WriterError):
        build_body(data, "he", catalog)


async def test_writer_reports_a_refusal() -> None:
    calls: list[dict[str, Any]] = []
    writer = Writer(httpx.AsyncClient(transport=_claude(calls, stop="refusal")), "k", Report())
    with pytest.raises(WriterError, match="refusal"):
        await writer.texts(["Hebrew: say hi"])
    sent = calls[0]
    assert sent["model"] == traffic_bot.MODEL
    assert sent["output_config"]["effort"] == "low"


COMMONS = {
    "query": {
        "pages": {
            "1": {
                "index": 2,
                "title": "File:Shakshuka in a pan.jpg",
                "imageinfo": [
                    {
                        "mime": "image/jpeg",
                        "width": 2000,
                        "url": "https://upload.example/full.jpg",
                        "thumburl": "https://upload.example/1280.jpg",
                        "descriptionurl": "https://commons.example/File:Shakshuka",
                        "extmetadata": {
                            "LicenseShortName": {"value": "CC BY-SA 4.0"},
                            "Artist": {"value": '<a href="x">Ruth Cook</a>'},
                        },
                    }
                ],
            },
            "2": {
                "index": 1,
                "title": "File:Some singer.jpg",
                "imageinfo": [
                    {
                        "mime": "image/jpeg",
                        "width": 2000,
                        "url": "https://upload.example/singer.jpg",
                        "extmetadata": {"LicenseShortName": {"value": "CC0"}},
                    }
                ],
            },
            "3": {
                "index": 3,
                "title": "File:Shakshuka closeup.jpg",
                "imageinfo": [
                    {
                        "mime": "image/jpeg",
                        "width": 2000,
                        "url": "https://upload.example/closed.jpg",
                        "extmetadata": {"LicenseShortName": {"value": "All rights reserved"}},
                    }
                ],
            },
        }
    }
}

OPENVERSE = {
    "results": [
        {
            "url": "https://openverse.example/soup.jpg",
            "creator": "Sam",
            "license": "by",
            "license_version": "2.0",
            "foreign_landing_url": "https://flickr.example/soup",
            "title": "Lentil soup",
            "width": 1600,
            "filetype": "jpg",
        },
        {"url": "https://openverse.example/tiny.jpg", "license": "cc0", "width": 100},
    ]
}


async def test_photos_keep_only_free_and_relevant_ones_with_credit() -> None:
    def handle(request: httpx.Request) -> httpx.Response:
        if request.url.host == "commons.wikimedia.org":
            term = request.url.params["gsrsearch"]
            return httpx.Response(200, json=COMMONS if "shakshuka" in term else {})
        return httpx.Response(200, json=OPENVERSE)

    photos = Photos(httpx.AsyncClient(transport=httpx.MockTransport(handle)))
    found = await photos.find(["shakshuka"], "he")
    assert [p["url"] for p in found] == ["https://upload.example/1280.jpg"]
    assert found[0]["credit"] == (
        "צילום: Ruth Cook, CC BY-SA 4.0, דרך Wikimedia Commons: "
        "https://commons.example/File:Shakshuka"
    )

    found = await photos.find(["lentil soup"], "en")
    assert [p["url"] for p in found] == ["https://openverse.example/soup.jpg"]
    assert found[0]["credit"] == "Photo: Sam, CC BY 2.0, via Openverse: https://flickr.example/soup"


async def test_photos_survive_a_search_that_fails() -> None:
    def handle(request: httpx.Request) -> httpx.Response:
        return httpx.Response(503)

    photos = Photos(httpx.AsyncClient(transport=httpx.MockTransport(handle)))
    assert await photos.find(["shakshuka"], "he") == []


def test_no_traffic_on_shabbat() -> None:
    assert is_shabbat(datetime(2026, 12, 18, 15, 30, tzinfo=ISRAEL))
    assert is_shabbat(datetime(2026, 12, 19, 21, 0, tzinfo=ISRAEL))
    assert not is_shabbat(datetime(2026, 12, 18, 14, 0, tzinfo=ISRAEL))
    assert not is_shabbat(datetime(2026, 12, 20, 9, 0, tzinfo=ISRAEL))


def test_main_needs_the_claude_key(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.delenv("ANTHROPIC_API_KEY", raising=False)

    def weekday(now: datetime) -> bool:
        return False

    monkeypatch.setattr(traffic_bot, "is_shabbat", weekday)
    code = traffic_bot.main(["--base-url", "http://x", "--accounts", "a=A_PASSWORD"])
    assert code == 1
