"""Build pool.json for the daily traffic helper, with freely licensed photos and their credits.

The recipes and words come from the old staging content file, which lives only in git history
(`git show 3010789:apps/api/app/seed/staging_content.py`), so no test content is kept in the
repository. Photos are looked up on Wikidata and Wikimedia Commons by each recipe's title:
the dish's own picture first, then more from its Commons category for step photos and
"I cooked this" posts. Only free licenses are kept (CC0, CC BY, CC BY-SA, public domain), each
with a credit line naming the author, the license and the file page.

    python -m app.tools.traffic_pool staging_content.py pool.json

infra/traffic/build-pool.sh runs this on the staging server inside the API image.
"""

from __future__ import annotations

import argparse
import asyncio
import html
import importlib.util
import json
import re
import sys
from pathlib import Path
from types import ModuleType
from typing import Any

import httpx

from app.tools.post_content import PlanError, _out

WIKIDATA = "https://www.wikidata.org/w/api.php"
COMMONS = "https://commons.wikimedia.org/w/api.php"
# Wikimedia asks automated clients to name themselves and give a way to learn more.
USER_AGENT = "CrispiStagingTraffic/1.0 (https://github.com/YeudaBy/crispai)"
FREE_LICENSE = re.compile(r"^(cc0|cc by(-sa)? \d|public domain|pd\b)", re.IGNORECASE)
IMAGE_MIME = {"image/jpeg", "image/png"}
TAG = re.compile(r"<[^>]+>")
EMAIL = re.compile(r"\S+@\S+")
# A Wikidata hit counts only if its English description says it's something to eat or drink,
# so "כנפיים" finds chicken wings and not a bird's wing.
FOOD = re.compile(
    r"\b(dish|dishes|food|cuisine|soup|stew|salad|bread|cake|pastry|dessert|cookie|biscuit|pie|"
    r"sauce|condiment|dip|spread|drink|beverage|snack|meal|pasta|noodle|dumpling|pancake|"
    r"fritter|porridge|sandwich|omelet|omelette|meat|cutlet|kebab|pudding|confection)\b",
    re.IGNORECASE,
)
REPLIES = {
    "he": ["תודה רבה!", "איזה כיף לשמוע 🙂", "שמחה שאהבתם!", "בשמחה, תעדכנו איך יצא"],
    "en": ["Thank you!", "So glad you liked it!", "Happy cooking!"],
}


def load_content(path: Path) -> ModuleType:
    """Import the staging content file from wherever git show put it."""
    spec = importlib.util.spec_from_file_location("staging_content", path)
    if spec is None or spec.loader is None:
        raise PlanError(f"can't read {path}")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def _kind(categories: set[str]) -> str:
    if categories & {"baking", "dessert"}:
        return "baked"
    if categories & {"salad", "sauce", "drink", "breakfast"}:
        return "fresh"
    return "cooked"


def build_entries(content: ModuleType) -> list[dict[str, Any]]:
    """The pool recipes, keyed r00, r01, ... in the content file's order."""
    from app.seed.recipes import RECIPES
    from app.seed.seed import recipe_input

    by_title = {r.title: r for r in RECIPES}
    pairs = [(key, by_title[t]) for t, key in content.EXISTING_AUTHORS.items() if t in by_title]
    pairs += [(key, r) for key, r in content.STAGING_RECIPES if key != content.SPAMMER]
    entries = []
    for number, (author, recipe) in enumerate(pairs):
        body = recipe_input(recipe, {}, {}).model_dump(mode="json", exclude_none=True)
        body.pop("category_ids", None)
        body.pop("cuisine_id", None)
        entry: dict[str, Any] = {
            "key": f"r{number:02d}",
            "author": author,
            "kind": _kind(set(recipe.categories)),
            "categories": list(recipe.categories),
            "recipe": body,
        }
        if recipe.cuisine:
            entry["cuisine"] = recipe.cuisine
        entries.append(entry)
    return entries


def words(content: ModuleType) -> dict[str, Any]:
    return {
        "comments": {
            "he": {k: [list(x) for x in v] for k, v in content.COMMENTS.items()},
            "en": [list(x) for x in content.ENGLISH_COMMENTS],
        },
        "cooked_notes": {
            "he": {k: [n for n in v if n] for k, v in content.COOKED_NOTES.items()},
            "en": [n for n in content.ENGLISH_COOKED_NOTES if n],
        },
        "replies": REPLIES,
    }


def queries(title: str) -> list[str]:
    """The title, then shorter and shorter: "מרק עדשים כתומות" also tries "מרק עדשים"."""
    parts = re.sub(r"[^\w\s'-]", " ", title).split()
    return [" ".join(parts[:n]) for n in range(len(parts), 0, -1)]


def artist_name(raw: str) -> str:
    text = html.unescape(TAG.sub("", raw or ""))
    text = re.sub(r"\([^)]*@[^)]*\)", "", text)
    text = " ".join(EMAIL.sub("", text).split()).strip(" ,;-")
    return text[:80] or "Wikimedia Commons contributor"


def credit(info: dict[str, Any], lang: str) -> str:
    meta = info.get("extmetadata", {})
    artist = artist_name(meta.get("Artist", {}).get("value", ""))
    license_name = html.unescape(TAG.sub("", meta.get("LicenseShortName", {}).get("value", "")))
    page = info["descriptionurl"]
    if lang == "he":
        return f"צילום: {artist}, {license_name}, דרך Wikimedia Commons: {page}"
    return f"Photo: {artist}, {license_name}, via Wikimedia Commons: {page}"


def usable(info: dict[str, Any]) -> bool:
    meta = info.get("extmetadata", {})
    license_name = TAG.sub("", meta.get("LicenseShortName", {}).get("value", ""))
    return (
        info.get("mime") in IMAGE_MIME
        and int(info.get("width") or 0) >= 640
        and bool(FREE_LICENSE.match(license_name.strip()))
        and "NonFree" not in meta.get("Copyrighted", {}).get("value", "")
    )


class Finder:
    """Looks photos up on Wikidata and Commons, politely and one request at a time."""

    def __init__(self, client: httpx.AsyncClient, *, pause: float = 0.5) -> None:
        self.client = client
        self.pause = pause
        self.matched: dict[str, str] = {}  # recipe title -> the Wikidata item its photos show

    async def _get(self, url: str, **params: Any) -> dict[str, Any]:
        params = {"format": "json", "formatversion": "2", **params}
        for _ in range(6):
            response = await self.client.get(url, params=params)
            if response.status_code == 429:
                await asyncio.sleep(min(int(response.headers.get("retry-after", "10")), 60))
                continue
            response.raise_for_status()
            await asyncio.sleep(self.pause)
            data: dict[str, Any] = response.json()
            return data
        raise PlanError(f"{url} kept asking us to slow down")

    async def files_for(self, title: str, lang: str) -> list[str]:
        """File names: the dish's own picture first, then its Commons category."""
        for query in queries(title):
            found = await self._get(
                WIKIDATA,
                action="wbsearchentities",
                search=query,
                language=lang,
                uselang="en",
                type="item",
                limit=7,
            )
            for hit in found.get("search", []):
                if not FOOD.search(hit.get("description") or ""):
                    continue
                entity = await self._get(
                    WIKIDATA, action="wbgetentities", ids=hit["id"], props="claims"
                )
                claims = entity.get("entities", {}).get(hit["id"], {}).get("claims", {})
                files = [
                    f"File:{c['mainsnak']['datavalue']['value']}" for c in _values(claims, "P18")
                ]
                for c in _values(claims, "P373"):
                    members = await self._get(
                        COMMONS,
                        action="query",
                        list="categorymembers",
                        cmtitle=f"Category:{c['mainsnak']['datavalue']['value']}",
                        cmtype="file",
                        cmlimit=40,
                    )
                    files += [
                        m["title"] for m in members.get("query", {}).get("categorymembers", [])
                    ]
                if files:
                    self.matched[title] = hit.get("label") or hit["id"]
                    return list(dict.fromkeys(files))
        return []

    async def photos_for(self, title: str, lang: str, count: int) -> list[dict[str, Any]]:
        files = await self.files_for(title, lang)
        photos: list[dict[str, Any]] = []
        for start in range(0, len(files), 25):
            data = await self._get(
                COMMONS,
                action="query",
                titles="|".join(files[start : start + 25]),
                prop="imageinfo",
                iiprop="url|mime|size|extmetadata",
                iiurlwidth=1280,
                iiextmetadatafilter="Artist|LicenseShortName|Copyrighted",
            )
            pages = {p["title"]: p for p in data.get("query", {}).get("pages", [])}
            for name in files[start : start + 25]:
                info = (pages.get(name, {}).get("imageinfo") or [None])[0]
                if info and usable(info):
                    url = info.get("thumburl") or info["url"]
                    photos.append({"url": url, "alt": title, "credit": credit(info, lang)})
            if len(photos) >= count:
                break
        return photos[:count]


def _values(claims: dict[str, Any], prop: str) -> list[dict[str, Any]]:
    return [
        c for c in claims.get(prop, []) if c.get("mainsnak", {}).get("datavalue", {}).get("value")
    ]


async def build(content: ModuleType, finder: Finder, *, photos: int) -> dict[str, Any]:
    entries = build_entries(content)
    for entry in entries:
        recipe = entry["recipe"]
        try:
            found = await finder.photos_for(recipe["title"], recipe.get("language", "he"), photos)
        except (httpx.HTTPError, PlanError) as exc:
            _out(f"no photos for {recipe['title']}: {exc}", err=True)
            found = []
        if found:
            entry["photos"] = found
    return {"recipes": entries, **words(content), "matched": finder.matched}


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("content", type=Path, help="staging_content.py from git history")
    parser.add_argument("out", type=Path, help="where to write pool.json")
    parser.add_argument("--photos", type=int, default=6, help="photos to find per recipe")
    args = parser.parse_args(argv)
    try:
        content = load_content(args.content)
    except (OSError, PlanError, ImportError, AttributeError) as exc:
        _out(f"error: {exc}", err=True)
        return 1

    async def go() -> dict[str, Any]:
        headers = {"User-Agent": USER_AGENT}
        async with httpx.AsyncClient(headers=headers, timeout=60, follow_redirects=True) as client:
            return await build(content, Finder(client), photos=args.photos)

    pool = asyncio.run(go())
    matched = pool.pop("matched")
    args.out.write_text(json.dumps(pool, ensure_ascii=False, indent=1), encoding="utf-8")
    for entry in pool["recipes"]:
        title = entry["recipe"]["title"]
        found = len(entry.get("photos", []))
        _out(f"  {title}: {found} photos" + (f" of {matched.get(title)}" if found else ""))
    with_photos = [e for e in pool["recipes"] if e.get("photos")]
    total = sum(len(e["photos"]) for e in with_photos)
    _out(f"{len(pool['recipes'])} recipes, {len(with_photos)} with photos ({total} photos)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
