"""Act as the members of a Crispi test server, through the public API only, with no data of its own.

A black box: it signs in as the test accounts and does what members do. They read feeds,
search and open recipes, post new recipes of their own, like, save, rate, comment, answer
comments on their recipes, post "I cooked this", follow each other, and go back to add
photos to recipes they posted without any. Nothing is prepared in advance and nothing is
kept between runs:

- Each recipe is written fresh by Claude (a small, cheap model) in the member's voice, from
  a random category, cuisine and occasion, avoiding titles already on the server.
- Photos are found at run time on Wikimedia Commons (Openverse when Commons has nothing),
  free licences only, and the credit goes in the recipe's description.
- Comments, replies and cooked notes are written by Claude for the recipe at hand.
- Everything it needs to know (who posted what, what's liked, which recipes lack photos)
  it reads back from the API, as a member would see it.

It never touches the database, and does nothing on Shabbat (Friday 15:00 to the end of
Saturday, Israel time). The oldest recipes of the test accounts are deleted once they have
more than --keep, so the server doesn't grow without end.

    ANTHROPIC_API_KEY=... MICHAL_PASSWORD=... uv run python -m app.tools.traffic_bot \\
        --base-url https://staging.example --accounts michal_bakes=MICHAL_PASSWORD,...

Meant to run on a schedule (.github/workflows/staging-traffic.yml).
"""

from __future__ import annotations

import argparse
import asyncio
import html
import json
import os
import random
import re
from dataclasses import dataclass, field
from datetime import datetime
from pathlib import Path
from typing import Any
from zoneinfo import ZoneInfo

import httpx

from app.tools.clear_recipes import pages
from app.tools.post_content import Account, PlanError, Poster, _out

ISRAEL = ZoneInfo("Asia/Jerusalem")
CLAUDE_URL = "https://api.anthropic.com/v1/messages"
CLAUDE_VERSION = "2026-10-21"
MODEL = "claude-haiku-5-5"
# Claude Haiku 5.5, USD per million tokens (prompts under 100K tokens).
PRICE_IN, PRICE_OUT = 0.10, 0.50
COMMONS_API = "https://commons.wikimedia.org/w/api.php"
OPENVERSE_API = "https://api.openverse.org/v1/images/"
USER_AGENT = "CrispiStagingTraffic/2.0 (https://github.com/YeudaBy/crispai)"

# How often each kind of action comes up, relative to the others.
WEIGHTS = {"like": 30, "rate": 18, "comment": 18, "reply": 12, "save": 10, "cooked": 8, "follow": 4}
SEARCH_WORDS = ("עוגה", "עוף", "סלט", "מרק", "פסטה", "שוקולד", "לחם", "חריף", "soup", "bread")
OCCASIONS = (
    "a quick weeknight dinner",
    "Friday night dinner with family",
    "a lazy weekend breakfast",
    "something to bake with the kids",
    "a light summer meal",
    "comfort food for a cold evening",
    "a dish for guests",
    "a holiday classic",
    "lunch to take to work",
    "a budget meal from what's in the fridge",
    "a healthy everyday dish",
    "a party snack",
    "a dessert to impress",
    "a recipe from my grandmother",
    "street food made at home",
)
ENGLISH_SHARE = 0.15  # most members write in Hebrew; some post in English
FORK_SHARE = 0.1  # a post is sometimes a fork of another member's recipe
COVER_CHANCE = 0.85
STEP_PHOTO_CHANCE = 0.6
COOKED_PHOTO_CHANCE = 0.7
FREE_LICENSE = re.compile(r"^(cc0|cc[ -]by([ -]sa)?([ -][\d.]+)?|public domain|pd.*|pdm)$", re.I)
TAGS = re.compile(r"<[^>]+>")


class WriterError(Exception):
    """Claude couldn't write what was asked; that item is skipped."""


@dataclass
class Report:
    browsed: int = 0
    done: list[str] = field(default_factory=list)
    failed: list[str] = field(default_factory=list)
    tokens_in: int = 0
    tokens_out: int = 0

    @property
    def cost(self) -> float:
        return (self.tokens_in * PRICE_IN + self.tokens_out * PRICE_OUT) / 1_000_000

    def summary(self) -> str:
        lines = [
            f"browsed {self.browsed} pages; {len(self.done)} actions; "
            f"Claude {self.tokens_in} in / {self.tokens_out} out tokens (${self.cost:.4f})"
        ]
        lines += [f"  {line}" for line in self.done]
        lines += [f"  failed: {line}" for line in self.failed]
        return "\n".join(lines)


def is_shabbat(now: datetime) -> bool:
    """Friday from 15:00 to the end of Saturday, Israel time: no traffic, so no emails."""
    local = now.astimezone(ISRAEL)
    return local.weekday() == 5 or (local.weekday() == 4 and local.hour >= 15)


def parse_range(text: str) -> tuple[int, int]:
    """ "6-7" -> (6, 7); "5" -> (5, 5)."""
    low, _, high = text.partition("-")
    try:
        first, last = int(low), int(high or low)
    except ValueError:
        raise argparse.ArgumentTypeError(
            f"expected a number or a range like 6-7, got {text!r}"
        ) from None
    if first < 0 or last < first:
        raise argparse.ArgumentTypeError(f"bad range {text!r}")
    return first, last


def parse_accounts(text: str) -> dict[str, Any]:
    """ "michal_bakes=MICHAL_PASSWORD,avi=AVI_PASSWORD" -> post_content accounts."""
    accounts: dict[str, Any] = {}
    for item in filter(None, (part.strip() for part in text.split(","))):
        login, _, env = item.partition("=")
        if not login or not env:
            raise argparse.ArgumentTypeError(f"expected login=PASSWORD_ENV, got {item!r}")
        accounts[login] = {"login": login, "password_env": env}
    if not accounts:
        raise argparse.ArgumentTypeError("no accounts given")
    return accounts


# ── Claude ──────────────────────────────────────────────────────────────────


def _text(schema_type: str = "string") -> dict[str, Any]:
    return {"type": schema_type}


def _object(**properties: dict[str, Any]) -> dict[str, Any]:
    return {
        "type": "object",
        "additionalProperties": False,
        "required": list(properties),
        "properties": properties,
    }


def _list(items: dict[str, Any]) -> dict[str, Any]:
    return {"type": "array", "items": items}


def recipe_schema(catalog: Catalog) -> dict[str, Any]:
    """What Claude fills in for a recipe. Empty strings and zeros stand for "none"."""
    return _object(
        title=_text(),
        description=_text(),
        photo_search=_list(_text()),
        difficulty={"type": "string", "enum": ["easy", "medium", "hard"]},
        servings=_text("integer"),
        servings_unit=_text(),
        prep_minutes=_text("integer"),
        cook_minutes=_text("integer"),
        rest_minutes=_text("integer"),
        category={"type": "string", "enum": sorted(catalog.categories)},
        cuisine={"type": "string", "enum": ["", *sorted(catalog.cuisines)]},
        dietary_flags=_list({"type": "string", "enum": sorted(catalog.flags)}),
        tags=_list(_text()),
        ingredient_sections=_list(
            _object(
                title=_text(),
                items=_list(
                    _object(
                        amount=_text("number"),
                        amount_max=_text("number"),
                        unit=_text(),
                        name=_text(),
                        note=_text(),
                    )
                ),
            )
        ),
        step_sections=_list(
            _object(
                title=_text(),
                steps=_list(
                    _object(
                        text=_text(),
                        minutes=_text("integer"),
                        time_kind={"type": "string", "enum": ["", "prep", "cook", "rest"]},
                        temperature_c=_text("integer"),
                        timer_minutes=_text("integer"),
                    )
                ),
            )
        ),
        tips=_text(),
    )


TEXTS_SCHEMA = _object(texts=_list(_text()))

RECIPE_SYSTEM = """\
You are {name} (@{handle}), a home cook who shares recipes on Crispi, a recipe site.
About you: {bio}

Write one recipe of your own, the way you actually make it, in your own words. Don't copy a
recipe from a book, site or chef. Write it all in {language}, the natural way a home cook
there writes: short, warm, practical. Hebrew in Hebrew letters, without English words.

- title: the dish's usual name, at most 60 characters, no emojis.
- description: one to three sentences on why you love it or when you make it.
- photo_search: one to three short English phrases a photo archive would file the finished
  dish under, most specific first (e.g. "shakshuka", "eggs in tomato sauce").
- 4 to 14 ingredients, real amounts. unit: one of these codes when it fits, else a short
  word, else "": {units}. amount 0 means "to taste" or none; amount_max 0 unless a range.
  note: e.g. "finely chopped", or "".
- 3 to 9 steps. minutes is the time a step takes (0 if trivial) and time_kind says if it's
  hands-on (prep), on the heat or in the oven (cook) or waiting (rest), "" with 0 minutes.
  temperature_c only for an oven or a thermometer, else 0. timer_minutes when the cook
  should set a timer for this step, else 0.
- Use one section of each unless the dish really has parts (a dough and a filling); a
  section's title is "" when there's only one.
- tags: up to 4 short words people would search for. tips: one helpful tip, or "".
"""

RECIPE_PROMPT = """\
Today you're sharing: {occasion}. Category: {category}.{cuisine}
Pick a dish that fits and that you'd really make. It must not be any of these, which are
already on the site: {avoid}
"""

TEXTS_SYSTEM = """\
You write the short texts members of Crispi, a recipe site, leave for each other. Each job
says who writes and on what. Write each in the language the job names, like a real person
typing on a phone: casual, specific to the dish, one or two sentences, varied from one to the
next, at most one emoji and often none. No hashtags, no links, nothing rude. Return exactly
one text per job, in the same order.
"""


class Writer:
    """Ask Claude for recipes and short texts, over plain HTTP (no SDK dependency)."""

    def __init__(
        self,
        client: httpx.AsyncClient,
        key: str,
        report: Report,
        *,
        model: str = MODEL,
        url: str = CLAUDE_URL,
    ) -> None:
        self.client = client
        self.key = key
        self.report = report
        self.model = model
        self.url = url

    async def ask(
        self, system: str, prompt: str, schema: dict[str, Any], max_tokens: int
    ) -> dict[str, Any]:
        body = {
            "model": self.model,
            "max_tokens": max_tokens,
            "system": system,
            "messages": [{"role": "user", "content": prompt}],
            "output_config": {"effort": "low", "format": {"type": "json_schema", "schema": schema}},
        }
        headers = {
            "x-api-key": self.key,
            "anthropic-version": CLAUDE_VERSION,
            "content-type": "application/json",
        }
        response: httpx.Response | None = None
        for attempt in range(4):
            response = await self.client.post(self.url, json=body, headers=headers, timeout=120)
            if response.status_code not in {429, 500, 502, 503, 529}:
                break
            wait = int(response.headers.get("retry-after", "0") or 0)
            await asyncio.sleep(min(wait, 60) or 5 * (attempt + 1))
        if response is None or response.is_error:
            status = response.status_code if response is not None else "nothing"
            raise WriterError(f"Claude answered {status}")
        data = response.json()
        usage = data.get("usage") or {}
        self.report.tokens_in += int(usage.get("input_tokens") or 0)
        self.report.tokens_out += int(usage.get("output_tokens") or 0)
        if data.get("stop_reason") != "end_turn":
            raise WriterError(f"Claude stopped early ({data.get('stop_reason')})")
        text = "".join(
            b.get("text", "") for b in data.get("content", []) if b.get("type") == "text"
        )
        try:
            out: dict[str, Any] = json.loads(text)
        except ValueError as exc:
            raise WriterError(f"Claude's answer wasn't JSON: {exc}") from exc
        return out

    async def recipe(
        self,
        person: dict[str, str],
        language: str,
        occasion: str,
        category: str,
        cuisine: str | None,
        avoid: list[str],
        catalog: Catalog,
    ) -> dict[str, Any]:
        system = RECIPE_SYSTEM.format(
            name=person["name"],
            handle=person["handle"],
            bio=person["bio"] or "you love cooking for family and friends.",
            language="Hebrew" if language == "he" else "English",
            units=", ".join(sorted(catalog.units)),
        )
        prompt = RECIPE_PROMPT.format(
            occasion=occasion,
            category=category,
            cuisine=f" Cuisine: {cuisine}." if cuisine else "",
            avoid="; ".join(avoid[:120]) or "(nothing yet)",
        )
        return await self.ask(system, prompt, recipe_schema(catalog), 6000)

    async def texts(self, jobs: list[str]) -> list[str]:
        if not jobs:
            return []
        prompt = "\n".join(f"{n}. {job}" for n, job in enumerate(jobs, 1))
        out = await self.ask(TEXTS_SYSTEM, prompt, TEXTS_SCHEMA, 200 + 120 * len(jobs))
        texts = [str(t).strip()[:1000] for t in out.get("texts", [])]
        if len(texts) != len(jobs):
            raise WriterError(f"asked for {len(jobs)} texts, got {len(texts)}")
        return texts


# ── Photos ──────────────────────────────────────────────────────────────────


def _clean(value: object) -> str:
    text = html.unescape(TAGS.sub("", str(value or "")))
    text = re.sub(r"\S+@\S+", "", text)
    return " ".join(text.split())[:120]


def _credit(language: str, artist: str, license_name: str, page: str, where: str) -> str:
    artist = artist or ("לא ידוע" if language == "he" else "unknown")
    if language == "he":
        return f"צילום: {artist}, {license_name}, דרך {where}: {page}"
    return f"Photo: {artist}, {license_name}, via {where}: {page}"


def _relevant(title: str, term: str) -> bool:
    words = [w for w in re.findall(r"[a-z]+", term.lower()) if len(w) >= 4]
    name = title.lower().replace("_", " ")
    return not words or any(w in name for w in words)


class Photos:
    """Find freely licensed photos of a dish, with a credit line for each."""

    def __init__(self, client: httpx.AsyncClient) -> None:
        self.client = client

    async def find(self, terms: list[str], language: str, limit: int = 4) -> list[dict[str, str]]:
        found: list[dict[str, str]] = []
        for term in [t for t in terms if t.strip()][:3]:
            for photo in await self._commons(term, language) or await self._openverse(
                term, language
            ):
                if photo["url"] not in {p["url"] for p in found}:
                    found.append(photo)
            if len(found) >= limit:
                break
        return found[:limit]

    async def _get(self, url: str, params: dict[str, Any]) -> Any:
        try:
            response = await self.client.get(
                url, params=params, headers={"User-Agent": USER_AGENT}, timeout=30
            )
        except httpx.HTTPError:
            return None
        if response.is_error:
            return None
        try:
            return response.json()
        except ValueError:
            return None

    async def _commons(self, term: str, language: str) -> list[dict[str, str]]:
        data = await self._get(
            COMMONS_API,
            {
                "action": "query",
                "format": "json",
                "generator": "search",
                "gsrnamespace": 6,
                "gsrsearch": f"{term} filetype:bitmap",
                "gsrlimit": 15,
                "prop": "imageinfo",
                "iiprop": "url|size|mime|extmetadata",
                "iiurlwidth": 1280,
                "iiextmetadatafilter": "LicenseShortName|Artist",
            },
        )
        found: list[tuple[int, dict[str, str]]] = []
        for page in ((data or {}).get("query") or {}).get("pages", {}).values():
            info = (page.get("imageinfo") or [{}])[0]
            meta = info.get("extmetadata") or {}
            license_name = _clean((meta.get("LicenseShortName") or {}).get("value"))
            title = str(page.get("title", ""))
            if (
                info.get("mime") not in {"image/jpeg", "image/png"}
                or int(info.get("width") or 0) < 640
                or not FREE_LICENSE.match(license_name)
                or not _relevant(title, term)
            ):
                continue
            artist = _clean((meta.get("Artist") or {}).get("value"))
            page_url = str(info.get("descriptionurl") or "")
            photo = {
                "url": str(info.get("thumburl") or info.get("url")),
                "alt": title.removeprefix("File:").rsplit(".", 1)[0],
                "credit": _credit(language, artist, license_name, page_url, "Wikimedia Commons"),
            }
            found.append((int(page.get("index") or 0), photo))
        return [photo for _, photo in sorted(found, key=lambda pair: pair[0])]

    async def _openverse(self, term: str, language: str) -> list[dict[str, str]]:
        data = await self._get(
            OPENVERSE_API,
            {"q": term, "license": "cc0,pdm,by,by-sa", "page_size": 10, "mature": "false"},
        )
        found: list[dict[str, str]] = []
        for item in (data or {}).get("results", []):
            if str(item.get("filetype") or "jpg").lower() not in {"jpg", "jpeg", "png"}:
                continue
            if int(item.get("width") or 0) < 640 or not item.get("url"):
                continue
            license_name = f"{item.get('license', '')} {item.get('license_version') or ''}"
            license_name = license_name.strip().upper()
            if not license_name.startswith(("CC0", "PDM", "BY")):
                continue
            if license_name.startswith("BY"):
                license_name = f"CC {license_name}"
            found.append(
                {
                    "url": str(item["url"]),
                    "alt": _clean(item.get("title")) or term,
                    "credit": _credit(
                        language,
                        _clean(item.get("creator")),
                        license_name,
                        str(item.get("foreign_landing_url") or item["url"]),
                        "Openverse",
                    ),
                }
            )
        return found


# ── What the server offers ──────────────────────────────────────────────────


@dataclass
class Catalog:
    categories: dict[str, str] = field(default_factory=dict)  # slug -> id
    category_names: dict[str, str] = field(default_factory=dict)  # slug -> name
    cuisines: dict[str, str] = field(default_factory=dict)
    cuisine_names: dict[str, str] = field(default_factory=dict)
    flags: set[str] = field(default_factory=set)
    units: set[str] = field(default_factory=set)
    unit_words: dict[str, str] = field(default_factory=dict)  # name or alias -> code


def build_body(data: dict[str, Any], language: str, catalog: Catalog) -> dict[str, Any]:
    """Turn Claude's recipe into the API's RecipeIn, dropping anything out of range."""

    def number(value: object, low: float, high: float) -> float:
        try:
            result = float(value)  # type: ignore[arg-type]  # Claude's JSON number
        except (TypeError, ValueError):
            return 0
        return result if low <= result <= high else 0

    def minutes(value: object, high: int = 10_080) -> int | None:
        result = int(number(value, 1, high))
        return result or None

    sections = []
    for section in data.get("ingredient_sections") or []:
        items = []
        for item in (section.get("items") or [])[:40]:
            name = str(item.get("name") or "").strip()[:120]
            if not name:
                continue
            line: dict[str, Any] = {"name": name}
            amount = round(number(item.get("amount"), 0.001, 100_000), 3)
            if amount:
                line["quantity"] = {"min": amount}
                top = round(number(item.get("amount_max"), 0.001, 100_000), 3)
                if top > amount:
                    line["quantity"]["max"] = top
            unit = str(item.get("unit") or "").strip()
            code = unit if unit in catalog.units else catalog.unit_words.get(unit.lower())
            if code:
                line["unit_code"] = code
            elif unit:
                line["unit_text"] = unit[:40]
            note = str(item.get("note") or "").strip()
            if note:
                line["note"] = note[:200]
            items.append(line)
        if items:
            title = str(section.get("title") or "").strip()[:80] or None
            sections.append({"title": title, "items": items})
    steps_sections = []
    for section in data.get("step_sections") or []:
        steps = []
        for step in (section.get("steps") or [])[:30]:
            text = str(step.get("text") or "").strip()[:2000]
            if not text:
                continue
            out: dict[str, Any] = {"text": text}
            took = minutes(step.get("minutes"), 2880)
            if took and step.get("time_kind") in {"prep", "cook", "rest"}:
                out["minutes"], out["time_kind"] = took, step["time_kind"]
            heat = int(number(step.get("temperature_c"), 30, 300))
            if heat:
                out["temperature_c"] = heat
            timer = minutes(step.get("timer_minutes"), 2880)
            if timer:
                out["timers"] = [{"duration_seconds": timer * 60}]
            steps.append(out)
        if steps:
            title = str(section.get("title") or "").strip()[:80] or None
            steps_sections.append({"title": title, "steps": steps})
    if not sections or not steps_sections:
        raise WriterError("the recipe came back without ingredients or steps")

    title = str(data.get("title") or "").strip()[:120]
    if not title:
        raise WriterError("the recipe came back without a title")
    body: dict[str, Any] = {
        "title": title,
        "description": str(data.get("description") or "").strip()[:1200] or None,
        "language": language,
        "servings": {
            "amount": int(number(data.get("servings"), 1, 100)) or 4,
            "unit": str(data.get("servings_unit") or "").strip()[:40]
            or ("מנות" if language == "he" else "servings"),
        },
        "times": {
            "prep_minutes": minutes(data.get("prep_minutes")),
            "cook_minutes": minutes(data.get("cook_minutes")),
            "rest_minutes": minutes(data.get("rest_minutes")),
        },
        "ingredient_sections": sections,
        "step_sections": steps_sections,
        "tags": list(
            dict.fromkeys(
                t
                for t in (str(t).strip()[:30] for t in data.get("tags") or [])
                if t and "#" not in t
            )
        )[:4],
        "dietary_flags": list(
            dict.fromkeys(f for f in data.get("dietary_flags") or [] if f in catalog.flags)
        )[:6],
        "tips": str(data.get("tips") or "").strip()[:2000] or None,
        "visibility": "public",
    }
    if data.get("difficulty") in {"easy", "medium", "hard"}:
        body["difficulty"] = data["difficulty"]
    if data.get("category") in catalog.categories:
        body["category_ids"] = [catalog.categories[data["category"]]]
    if data.get("cuisine") in catalog.cuisines:
        body["cuisine_id"] = catalog.cuisines[data["cuisine"]]
    return body


def doc_to_body(doc: dict[str, Any]) -> dict[str, Any]:
    """A recipe as the API returns it, back into the RecipeIn its author would save."""
    return {
        "title": doc["title"],
        "description": doc.get("description"),
        "language": doc.get("language") if doc.get("language") in {"en", "he"} else "he",
        "cover_media_id": (doc.get("cover") or {}).get("media_id"),
        "gallery_media_ids": [m["media_id"] for m in doc.get("gallery") or []],
        "servings": {"amount": doc["servings"]["amount"], "unit": doc["servings"]["unit"]},
        "times": {k: doc["times"].get(k) for k in ("prep_minutes", "cook_minutes", "rest_minutes")},
        "difficulty": doc.get("difficulty"),
        "cuisine_id": (doc.get("cuisine") or {}).get("id"),
        "category_ids": [c["id"] for c in doc.get("categories") or []],
        "tags": doc.get("tags") or [],
        "dietary_flags": doc.get("dietary_flags") or [],
        "ingredient_sections": [
            {
                "id": sec["id"],
                "title": sec.get("title"),
                "items": [
                    {
                        "id": i["id"],
                        "quantity": i.get("quantity"),
                        "unit_code": (i.get("unit") or {}).get("code"),
                        "unit_text": i.get("unit_text"),
                        "name": i["name"],
                        "note": i.get("note"),
                        "optional": i.get("optional", False),
                        "raw_text": i.get("raw_text"),
                        "ingredient_id": i.get("ingredient_id"),
                    }
                    for i in sec.get("items") or []
                ],
            }
            for sec in doc.get("ingredient_sections") or []
        ],
        "step_sections": [
            {
                "id": sec["id"],
                "title": sec.get("title"),
                "steps": [
                    {
                        "id": st["id"],
                        "text": st["text"],
                        "media_id": (st.get("media") or {}).get("media_id"),
                        "temperature_c": st.get("temperature_c"),
                        "minutes": st.get("minutes"),
                        "time_kind": st.get("time_kind"),
                        "timers": [
                            {
                                "id": t["id"],
                                "label": t.get("label"),
                                "duration_seconds": t["duration_seconds"],
                            }
                            for t in st.get("timers") or []
                        ],
                        "ingredient_ids": st.get("ingredient_ids") or [],
                    }
                    for st in sec.get("steps") or []
                ],
            }
            for sec in doc.get("step_sections") or []
        ],
        "equipment": [
            {"name": e["name"], "equipment_id": e.get("equipment_id")}
            for e in doc.get("equipment") or []
        ],
        "tips": doc.get("tips"),
        "links": [link["url"] for link in doc.get("links") or []],
        "source": {
            "type": doc["source"]["type"],
            "url": doc["source"].get("url"),
            "name": doc["source"].get("name"),
        },
        "visibility": doc.get("visibility") or "public",
    }


def _describe(description: str | None, credit_lines: list[str]) -> str | None:
    text = (description or "").strip()
    fresh = [line for line in credit_lines if line not in text]
    if fresh:
        credit = "\n".join(fresh)
        text = f"{text}\n\n{credit}".strip()
    return text[:2000] or None


# ── The members ─────────────────────────────────────────────────────────────


@dataclass
class Plan:
    kind: str
    actor: Account
    recipe: dict[str, Any] | None = None
    target: Account | None = None
    comment: dict[str, Any] | None = None
    text_job: int | None = None
    name_job: int | None = None


class Members:
    def __init__(
        self,
        poster: Poster,
        writer: Writer,
        photos: Photos,
        rng: random.Random,
        *,
        recipes: tuple[int, int] = (6, 7),
        actions: tuple[int, int] = (25, 40),
        keep: int = 600,
        backfill: int = 10,
    ) -> None:
        self.poster = poster
        self.writer = writer
        self.photos = photos
        self.rng = rng
        self.recipes = recipes
        self.actions = actions
        self.keep = keep
        self.backfill = backfill
        self.report = writer.report
        self.catalog = Catalog()
        self.people: dict[str, dict[str, str]] = {}
        self.mine: dict[str, list[dict[str, Any]]] = {}  # account name -> its recipes

    @property
    def accounts(self) -> list[Account]:
        return list(self.poster.accounts.values())

    async def run(self) -> Report:
        await self.load()
        feed = await self.browse()
        await self.prune()
        plans = await self.plan(feed)
        lacking = self.lacking_photos()
        jobs, names = self.jobs(plans, lacking)
        try:
            texts = await self.writer.texts(jobs)
        except WriterError as exc:
            self.report.failed.append(f"writing comments: {exc}")
            texts = []
        for recipe in lacking:
            await self.add_photos(recipe, texts[names[recipe["id"]]] if texts else "")
        avoid = [r["title"] for r in feed] + [r["title"] for rs in self.mine.values() for r in rs]
        for _ in range(self.rng.randint(*self.recipes)):
            await self.post(feed, avoid)
        for item in plans:
            await self.act(item, texts)
        return self.report

    # ── Reading ─────────────────────────────────────────────────────────────

    async def _get(self, path: str, account: Account | None, **params: Any) -> Any:
        self.report.browsed += 1
        return (await self.poster.call("GET", path, account, params=params or None)).json()

    async def load(self) -> None:
        for kind in ("categories", "cuisines"):
            for item in await self._get(f"/v1/{kind}", None):
                getattr(self.catalog, kind)[item["slug"]] = item["id"]
                names = "category_names" if kind == "categories" else "cuisine_names"
                getattr(self.catalog, names)[item["slug"]] = item["name"]
        self.catalog.flags = {f["code"] for f in await self._get("/v1/dietary-flags", None)}
        for unit in await self._get("/v1/units", None):
            self.catalog.units.add(unit["code"])
            for word in [unit["name"], unit["name_plural"], *unit.get("aliases", [])]:
                self.catalog.unit_words.setdefault(str(word).lower(), unit["code"])
        for account in self.accounts:
            profile = await self._get(f"/v1/users/{account.handle}", account)
            self.people[account.name] = {
                "name": profile.get("display_name") or account.handle,
                "handle": account.handle,
                "bio": (profile.get("bio") or "").strip(),
            }
            self.mine[account.name] = await pages(self.poster, "/v1/me/recipes", account)
            self.report.browsed += 1

    async def browse(self) -> list[dict[str, Any]]:
        """Read around as a few members would; return the recipes they came across."""
        seen: dict[str, dict[str, Any]] = {}
        for account in self.rng.sample(self.accounts, k=min(4, len(self.accounts))):
            choices: list[tuple[str, dict[str, Any]]] = [
                ("/v1/feed/discover", {}),
                ("/v1/feed/following", {}),
                ("/v1/recipes", {"q": self.rng.choice(SEARCH_WORDS)}),
                ("/v1/recipes", {"sort": self.rng.choice(["new", "popular"])}),
            ]
            for path, params in self.rng.sample(choices, k=2):
                for item in (await self._get(path, account, limit=20, **params))["items"]:
                    seen[item["id"]] = item
            for item in self.rng.sample(list(seen.values()), k=min(2, len(seen))):
                await self._get(f"/v1/recipes/{item['id']}", account)
                await self._get(f"/v1/recipes/{item['id']}/comments", account)
            await self._get("/v1/notifications/unread-count", account)
        for item in (await self._get("/v1/feed/discover", None, limit=20))["items"]:
            seen[item["id"]] = item
        for item in (await self._get("/v1/recipes", None, sort="new", limit=50))["items"]:
            seen[item["id"]] = item
        return list(seen.values())

    def _author(self, recipe: dict[str, Any]) -> Account | None:
        author = (recipe.get("author") or {}).get("id")
        return next((a for a in self.accounts if a.user_id == author), None)

    @staticmethod
    def _language(recipe: dict[str, Any]) -> str:
        return "he" if re.search(r"[֐-׿]", recipe.get("title", "")) else "en"

    # ── Planning, so all the texts come from one request ────────────────────

    async def plan(self, feed: list[dict[str, Any]]) -> list[Plan]:
        plans: list[Plan] = []
        for _ in range(self.rng.randint(*self.actions)):
            kind = self.rng.choices(list(WEIGHTS), weights=list(WEIGHTS.values()))[0]
            actor = self.rng.choice(self.accounts)
            if kind == "follow":
                others = [a for a in self.accounts if a is not actor]
                if others:
                    plans.append(Plan(kind, actor, target=self.rng.choice(others)))
                continue
            if kind == "reply":
                found = await self._unanswered(actor)
                if found:
                    plans.append(Plan(kind, actor, recipe=found[0], comment=found[1]))
                continue
            choices = [r for r in feed if self._author(r) is not actor]
            if choices:
                plans.append(Plan(kind, actor, recipe=self.rng.choice(choices)))
        return plans

    async def _unanswered(self, author: Account) -> tuple[dict[str, Any], dict[str, Any]] | None:
        """A comment someone left on one of the author's recipes that they haven't answered."""
        own = [r for r in self.mine.get(author.name, []) if r.get("status") == "published"]
        for recipe in self.rng.sample(own, k=min(3, len(own))):
            comments = await self._get(f"/v1/recipes/{recipe['id']}/comments", author, limit=50)
            for comment in comments["items"]:
                answered = any(r["author"]["id"] == author.user_id for r in comment["replies"])
                if not answered and comment["author"]["id"] != author.user_id:
                    return recipe, comment
        return None

    def lacking_photos(self) -> list[dict[str, Any]]:
        """The members' published recipes with no photo yet, newest first."""
        bare = [
            r
            for rs in self.mine.values()
            for r in rs
            if r.get("status") == "published" and not r.get("cover")
        ]
        bare.sort(key=lambda r: r.get("published_at") or "", reverse=True)
        return bare[: self.backfill]

    def jobs(
        self, plans: list[Plan], lacking: list[dict[str, Any]]
    ) -> tuple[list[str], dict[str, int]]:
        jobs: list[str] = []
        names: dict[str, int] = {}

        def name_of(recipe: dict[str, Any]) -> int:
            if recipe["id"] not in names:
                names[recipe["id"]] = len(jobs)
                jobs.append(
                    f'English only: the dish "{recipe["title"]}" as 1 to 4 English words a photo '
                    'archive would use for it (e.g. "shakshuka" or "chocolate cake").'
                )
            return names[recipe["id"]]

        for recipe in lacking:
            name_of(recipe)
        for item in plans:
            if item.recipe is None:
                continue
            who = self.people[item.actor.name]
            lang = "Hebrew" if self._language(item.recipe) == "he" else "English"
            title = item.recipe["title"]
            if item.kind == "comment":
                item.text_job = len(jobs)
                jobs.append(
                    f'{lang}: {who["name"]} comments on the recipe "{title}" — a compliment, '
                    "a question about a step or an ingredient, or how they'd change it."
                )
            elif item.kind == "reply" and item.comment is not None:
                item.text_job = len(jobs)
                jobs.append(
                    f'{lang}: {who["name"]}, who posted "{title}", answers this comment on it: '
                    f'"{item.comment["body"][:300]}"'
                )
            elif item.kind == "cooked":
                item.text_job = len(jobs)
                jobs.append(
                    f'{lang}: {who["name"]} made "{title}" and posts a short note on how it '
                    "turned out."
                )
                if self.rng.random() < COOKED_PHOTO_CHANCE:
                    item.name_job = name_of(item.recipe)
        return jobs, names

    # ── Posting ─────────────────────────────────────────────────────────────

    async def post(self, feed: list[dict[str, Any]], avoid: list[str]) -> None:
        account = self.rng.choice(self.accounts)
        if self.rng.random() < FORK_SHARE:
            others = [r for r in feed if self._author(r) is not account]
            if others:
                await self.fork(account, self.rng.choice(others))
                return
        person = self.people[account.name]
        writes_english = not re.search(r"[֐-׿]", person["name"] + person["bio"])
        english = 0.8 if writes_english else ENGLISH_SHARE
        language = "en" if self.rng.random() < english else "he"
        category = self.rng.choice(sorted(self.catalog.categories))
        cuisine = (
            self.rng.choice(sorted(self.catalog.cuisines))
            if self.catalog.cuisines and self.rng.random() < 0.6
            else None
        )
        names = self.catalog.category_names
        try:
            data = await self.writer.recipe(
                self.people[account.name],
                language,
                self.rng.choice(OCCASIONS),
                f"{names.get(category, category)} ({category})",
                f"{self.catalog.cuisine_names.get(cuisine, cuisine)} ({cuisine})"
                if cuisine
                else None,
                self.rng.sample(avoid, k=min(len(avoid), 120)),
                self.catalog,
            )
            body = build_body(data, language, self.catalog)
        except WriterError as exc:
            self.report.failed.append(f"{account.handle} writing a recipe: {exc}")
            return
        photos = await self.photos.find(list(data.get("photo_search") or []), language)
        cover, step_photos, credit_lines = self._dress(photos, body)
        label = f"{account.handle} posted {body['title']}"
        step: dict[str, Any] = {"as": account.name, "do": "recipe", "recipe": dict(body)}
        step["recipe"]["description"] = _describe(body.get("description"), credit_lines)
        if cover:
            step["cover"], step["alt"] = cover["url"], body["title"]
        if step_photos:
            step["step_photos"] = step_photos
        posted = await self._run(step, label, quiet=bool(cover or step_photos))
        if posted is None and (cover or step_photos):
            # A photo that won't download shouldn't stop the post: post it without photos.
            plain = {"as": account.name, "do": "recipe", "recipe": body}
            posted = await self._run(plain, f"{label} (without photos)")
        if posted is not None:
            avoid.append(body["title"])

    def _dress(
        self, photos: list[dict[str, str]], body: dict[str, Any]
    ) -> tuple[dict[str, str] | None, list[dict[str, Any]], list[str]]:
        """Pick photos the way members add them: most get a cover, many a few step photos."""
        if not photos:
            return None, [], []
        used: list[dict[str, str]] = []
        cover = None
        if self.rng.random() < COVER_CHANCE:
            cover = photos[0]
            used.append(cover)
        rest = [p for p in photos if p is not cover]
        slots = [
            (i, j)
            for i, section in enumerate(body.get("step_sections") or [])
            for j, _ in enumerate(section.get("steps") or [])
        ]
        step_photos: list[dict[str, Any]] = []
        if rest and slots and self.rng.random() < STEP_PHOTO_CHANCE:
            count = self.rng.randint(1, min(3, len(rest), len(slots)))
            for (i, j), photo in zip(
                sorted(self.rng.sample(slots, count)), rest[:count], strict=True
            ):
                step_photos.append(
                    {"section": i, "step": j, "url": photo["url"], "alt": body["title"]}
                )
                used.append(photo)
        return cover, step_photos, list(dict.fromkeys(p["credit"] for p in used))

    async def fork(self, account: Account, recipe: dict[str, Any]) -> None:
        step = {"as": account.name, "do": "fork", "recipe": recipe["id"]}
        await self._run(step, f"{account.handle} forked {recipe['title']}")

    async def add_photos(self, summary: dict[str, Any], english: str) -> None:
        """The author goes back to a recipe posted without photos and adds some."""
        account = self._author(summary)
        if account is None or not english:
            return
        try:
            doc = (await self.poster.call("GET", f"/v1/recipes/{summary['id']}", account)).json()
            if doc.get("cover") or doc.get("status") != "published":
                return
            body = doc_to_body(doc)
            photos = await self.photos.find([english], body["language"])
            cover, step_photos, credit_lines = self._dress(photos, body)
            if cover is None and photos:
                cover = photos[0]
                credit_lines = list(dict.fromkeys([cover["credit"], *credit_lines]))
            if cover is None:
                return
            body["description"] = _describe(body.get("description"), credit_lines)
            body["cover_media_id"] = await self.poster.upload(account, cover["url"], doc["title"])
            await self.poster.add_step_photos(account, body, step_photos)
            saved = await self.poster.call(
                "PUT",
                f"/v1/recipes/{doc['id']}",
                account,
                json=body,
                headers={"If-Match": f'"{doc["version"]}"'},
            )
            await self.poster.call(
                "POST",
                f"/v1/recipes/{doc['id']}/publish",
                account,
                headers={"If-Match": f'"{saved.json()["version"]}"'},
            )
        except PlanError as exc:
            if "(404)" not in str(exc):
                self.report.failed.append(f"adding photos to {summary['title']}: {exc}")
            return
        self.report.done.append(f"{account.handle} added photos to {summary['title']}")

    async def prune(self) -> None:
        """Delete the members' oldest recipes once they have more than `keep` between them."""
        everything = [(r, name) for name, rs in self.mine.items() for r in rs]
        extra = len(everything) - self.keep
        if extra <= 0:
            return
        everything.sort(
            key=lambda pair: pair[0].get("published_at") or pair[0].get("updated_at") or ""
        )
        for recipe, name in everything[:extra]:
            account = self.poster.accounts[name]
            try:
                await self.poster.call("DELETE", f"/v1/recipes/{recipe['id']}", account)
            except PlanError as exc:
                if "(404)" not in str(exc):
                    self.report.failed.append(f"deleting an old recipe: {exc}")
                    continue
            self.mine[name].remove(recipe)
            self.report.done.append(f"{account.handle} deleted an old recipe")

    # ── Acting ──────────────────────────────────────────────────────────────

    async def act(self, item: Plan, texts: list[str]) -> None:
        actor = item.actor
        if item.kind == "follow" and item.target is not None:
            path = f"/v1/users/{item.target.user_id}"
            if not (await self._get(f"{path}/relationship", actor))["following"]:
                step = {"as": actor.name, "do": "follow", "user": item.target.handle}
                await self._run(step, f"{actor.handle} followed {item.target.handle}")
            return
        recipe = item.recipe
        if recipe is None:
            return
        rid, title = recipe["id"], recipe["title"]
        text = texts[item.text_job] if item.text_job is not None and texts else ""
        if item.kind in {"comment", "reply"}:
            if not text:
                return
            step = {"as": actor.name, "do": "comment", "recipe": rid, "body": text}
            if item.kind == "reply" and item.comment is not None:
                step["reply_to"] = item.comment["id"]
                await self._run(step, f"{actor.handle} answered a comment on {title}")
            else:
                await self._run(step, f"{actor.handle} commented on {title}")
            return
        try:
            doc = await self._get(f"/v1/recipes/{rid}", actor)
        except PlanError:
            return
        viewer = doc.get("viewer") or {}
        if item.kind in {"like", "save"} and not viewer.get(
            "liked" if item.kind == "like" else "saved"
        ):
            step = {"as": actor.name, "do": item.kind, "recipe": rid}
            await self._run(step, f"{actor.handle} {item.kind}d {title}")
        elif item.kind == "rate" and not viewer.get("rating"):
            stars = self.rng.choices([5, 4, 3], weights=[6, 3, 1])[0]
            rating: dict[str, Any] = {"as": actor.name, "do": "rate", "recipe": rid, "stars": stars}
            await self._run(rating, f"{actor.handle} gave {title} {stars} stars")
        elif item.kind == "cooked":
            posts = await self._get(f"/v1/recipes/{rid}/cooked", actor, limit=50)
            if any(p["user"]["id"] == actor.user_id for p in posts["items"]):
                return
            cooked: dict[str, Any] = {
                "as": actor.name,
                "do": "cooked",
                "recipe": rid,
                "note": text or None,
            }
            if item.name_job is not None and texts:
                found = await self.photos.find(
                    [texts[item.name_job]], self._language(recipe), limit=3
                )
                if found:
                    photo = self.rng.choice(found)
                    cooked["photo"], cooked["alt"] = photo["url"], title
            label = f"{actor.handle} cooked {title}"
            if (
                await self._run(cooked, label, quiet="photo" in cooked) is None
                and "photo" in cooked
            ):
                cooked.pop("photo")
                await self._run(cooked, f"{label} (without a photo)")

    async def _run(self, step: dict[str, Any], label: str, *, quiet: bool = False) -> str | None:
        try:
            await self.poster.run_steps([step])
        except PlanError as exc:
            if not quiet:
                self.report.failed.append(f"{label}: {exc}")
            return None
        self.report.done.append(label)
        return label


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--base-url", required=True, help="API root, e.g. https://host")
    parser.add_argument(
        "--accounts",
        type=parse_accounts,
        default=os.environ.get("TRAFFIC_ACCOUNTS"),
        help="login=PASSWORD_ENV pairs, comma-separated (or TRAFFIC_ACCOUNTS)",
    )
    parser.add_argument("--recipes", type=parse_range, default=(6, 7), help="recipes per run")
    parser.add_argument("--actions", type=parse_range, default=(25, 40), help="actions per run")
    parser.add_argument("--keep", type=int, default=600, help="most recipes the members keep up")
    parser.add_argument(
        "--backfill", type=int, default=10, help="photo-less recipes to fix per run"
    )
    parser.add_argument("--model", default=os.environ.get("TRAFFIC_MODEL", MODEL))
    args = parser.parse_args(argv)
    if is_shabbat(datetime.now(ISRAEL)):
        _out("Shabbat: no traffic today")
        return 0
    if not args.accounts:
        _out("error: give --accounts or set TRAFFIC_ACCOUNTS", err=True)
        return 1
    key = os.environ.get("ANTHROPIC_API_KEY", "")
    if not key:
        _out("error: set ANTHROPIC_API_KEY", err=True)
        return 1
    report = Report()

    async def go() -> None:
        async with (
            httpx.AsyncClient(base_url=args.base_url.rstrip("/"), timeout=60) as client,
            httpx.AsyncClient(timeout=60, follow_redirects=True) as outside,
        ):
            plan = {"accounts": args.accounts, "steps": []}
            poster = Poster(client, plan, base_dir=Path.cwd())
            await poster.sign_in_all()
            members = Members(
                poster,
                Writer(outside, key, report, model=args.model),
                Photos(outside),
                random.Random(),  # noqa: S311 - chooses test traffic, not secrets
                recipes=args.recipes,
                actions=args.actions,
                keep=args.keep,
                backfill=args.backfill,
            )
            await members.run()

    try:
        asyncio.run(go())
    except PlanError as exc:
        _out(report.summary())
        _out(f"error: {exc}", err=True)
        return 1
    _out(report.summary())
    return 1 if report.failed and not report.done else 0


if __name__ == "__main__":
    raise SystemExit(main())
