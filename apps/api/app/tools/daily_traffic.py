"""Use a Crispi server the way its members would, so a test server has steady, real traffic.

Each run signs in as the test accounts, browses (feeds, search, recipe pages, comments,
notifications), posts several recipes and leaves a few dozen likes, saves, ratings, comments,
replies, "I cooked this" posts and follows. Recipes come from the pool first; once every pool
recipe is up, members post their own versions of them (a new title and a note) or fork them.
To keep the server from growing without end, the oldest of those copies are deleted once the
helper has more than --keep recipes up. Everything goes through
the public API as those accounts; nothing touches the database. Meant to run a few times a
day from a timer (see infra/traffic). It does nothing on Shabbat.

    uv run python -m app.tools.daily_traffic DATA_DIR --base-url https://staging.example

DATA_DIR holds three files, kept on the server and never in the repository:

- accounts.json: the "accounts" object of a post_content plan. Passwords come from the
  environment variables it names.
- pool.json: what the accounts post and say (format in apps/api/README.md).
- state.json: what earlier runs did, so recipes aren't posted twice. Written by the tool.
"""

from __future__ import annotations

import argparse
import asyncio
import copy
import json
import random
import re
from dataclasses import dataclass, field
from datetime import datetime
from pathlib import Path
from typing import Any
from zoneinfo import ZoneInfo

import httpx

from app.tools.clear_recipes import load_accounts
from app.tools.post_content import Account, PlanError, Poster, _out

ISRAEL = ZoneInfo("Asia/Jerusalem")
HEBREW = re.compile(r"[֐-׿]")
# How often each kind of action comes up, relative to the others.
WEIGHTS = {"like": 30, "rate": 18, "comment": 18, "reply": 12, "save": 10, "cooked": 8, "follow": 4}
KINDS = ("baked", "cooked", "fresh")
SEARCH_WORDS = ("עוגה", "עוף", "סלט", "מרק", "פסטה", "שוקולד", "לחם", "חריף", "soup", "bread")
# A member's own version of a pool recipe gets one of these titles and opens with one note.
VARIANTS = {
    "he": [
        "{t} בגרסה שלי",
        "{t} בגרסה מהירה",
        "{t} כמו של סבתא",
        "{t} לשישי בערב",
        "{t} בגרסה קלה",
    ],
    "en": ["My {t}", "Quick {t}", "{t}, my way", "Weeknight {t}", "Easy {t}"],
}
TWEAKS = {
    "he": [
        "הכנתי לפי מתכון שאהבתי ושיניתי קצת לטעמי.",
        "בגרסה הזו יש קצת יותר תבלינים.",
        "קיצרתי כמה שלבים כדי שיהיה מהיר יותר.",
        "ככה מכינים את זה אצלנו בבית.",
        "פחות סוכר ופחות שמן, ועדיין טעים.",
    ],
    "en": [
        "Based on a recipe I love, changed a little to my taste.",
        "This one has a bit more spice.",
        "I cut a few steps so it's quicker.",
        "This is how we make it at home.",
        "Less sugar and oil, still tasty.",
    ],
}


# How often a member adds a photo: a cover, a few step photos, a photo on "I cooked this".
COVER_CHANCE = 0.85
STEP_PHOTO_CHANCE = 0.6
COOKED_PHOTO_CHANCE = 0.7
BACKFILL_PER_RUN = 10


def entry_photos(entry: dict[str, Any]) -> list[dict[str, Any]]:
    """A pool recipe's photos, best (the cover) first: its "photos", or an older "cover"."""
    photos = [p for p in entry.get("photos") or [] if isinstance(p, dict) and p.get("url")]
    if not photos and entry.get("cover"):
        photos = [{"url": entry["cover"], "alt": entry.get("alt"), "credit": entry.get("credit")}]
    return photos


def _describe(body: dict[str, Any], description: str, credit_lines: list[str]) -> None:
    text = (
        "\n\n".join([description, *credit_lines]).strip() if credit_lines else description.strip()
    )
    if text:
        body["description"] = text[:2000]
    else:
        body.pop("description", None)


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


def is_shabbat(now: datetime) -> bool:
    """Friday from 15:00 to the end of Saturday, Israel time: no traffic, so no emails."""
    local = now.astimezone(ISRAEL)
    return local.weekday() == 5 or (local.weekday() == 4 and local.hour >= 15)


def validate_pool(pool: dict[str, Any]) -> None:
    recipes = pool.get("recipes")
    if not isinstance(recipes, list):
        raise PlanError("the pool needs a 'recipes' list.")
    keys: set[str] = set()
    for number, entry in enumerate(recipes, 1):
        where = f"pool recipe {number}"
        if not isinstance(entry, dict) or not isinstance(entry.get("recipe"), dict):
            raise PlanError(f"{where} needs a 'recipe' object (the API body).")
        key = entry.get("key")
        if not isinstance(key, str) or not key or key in keys:
            raise PlanError(f"{where} needs a unique 'key'.")
        keys.add(key)
        if entry.get("kind", "cooked") not in KINDS:
            raise PlanError(f"{where}: 'kind' must be one of {', '.join(KINDS)}.")
        if entry.get("cover") and not entry.get("credit"):
            raise PlanError(f"{where}: a cover photo needs a 'credit' line.")
        for photo in entry.get("photos") or []:
            if not isinstance(photo, dict) or not photo.get("url") or not photo.get("credit"):
                raise PlanError(f"{where}: each photo needs a 'url' and a 'credit' line.")
    comments = pool.get("comments", {})
    if not isinstance(comments, dict):
        raise PlanError("'comments' must be an object of languages.")


def _load(path: Path, default: dict[str, Any]) -> dict[str, Any]:
    if not path.exists():
        return default
    try:
        data: dict[str, Any] = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError) as exc:
        raise PlanError(f"can't read {path.name}: {exc}") from exc
    return data


def _save(path: Path, data: dict[str, Any]) -> None:
    tmp = path.with_suffix(".tmp")
    tmp.write_text(json.dumps(data, ensure_ascii=False, indent=1), encoding="utf-8")
    tmp.replace(path)


@dataclass
class Report:
    browsed: int = 0
    done: list[str] = field(default_factory=list)
    failed: list[str] = field(default_factory=list)

    def summary(self) -> str:
        lines = [f"browsed {self.browsed} pages; {len(self.done)} actions"]
        lines += [f"  {line}" for line in self.done]
        lines += [f"  failed: {line}" for line in self.failed]
        return "\n".join(lines)


class Traffic:
    def __init__(
        self,
        poster: Poster,
        pool: dict[str, Any],
        state: dict[str, Any],
        rng: random.Random,
        *,
        recipes: tuple[int, int] = (6, 7),
        actions: tuple[int, int] = (25, 40),
        keep: int = 300,
    ) -> None:
        self.poster = poster
        self.pool = pool
        self.state = state
        self.rng = rng
        self.recipes = recipes
        self.actions = actions
        self.keep = keep
        self.report = Report()
        state.setdefault(
            "posted", {}
        )  # pool key (or "key~n" for a copy) -> recipe id, oldest first
        state.setdefault("recipes", {})  # recipe id -> {"kind", "lang", "author", "key", "copy"?}
        state.setdefault("done", [])  # "action:account:recipe[:text]" already done

    @property
    def accounts(self) -> list[Account]:
        return list(self.poster.accounts.values())

    async def run(self) -> Report:
        feed = await self.browse()
        await self.prune()
        await self.dress_old()
        for _ in range(self.rng.randint(*self.recipes)):
            posted = await self.post_recipe()
            if posted:
                feed.append(posted)
        for _ in range(self.rng.randint(*self.actions)):
            await self.act(feed)
        return self.report

    # ── Browsing ────────────────────────────────────────────────────────────

    async def _get(self, path: str, account: Account | None, **params: Any) -> Any:
        self.report.browsed += 1
        return (await self.poster.call("GET", path, account, params=params or None)).json()

    async def browse(self) -> list[dict[str, Any]]:
        """Read around as a few members would; return the recipes they came across."""
        seen: dict[str, dict[str, Any]] = {}
        for account in self.rng.sample(self.accounts, k=min(4, len(self.accounts))):
            pages: list[tuple[str, dict[str, Any]]] = [
                ("/v1/feed/discover", {}),
                ("/v1/feed/following", {}),
            ]
            pages.append(("/v1/recipes", {"q": self.rng.choice(SEARCH_WORDS)}))
            pages.append(("/v1/recipes", {"sort": self.rng.choice(["new", "popular"])}))
            for path, params in self.rng.sample(pages, k=2):
                for item in (await self._get(path, account, limit=20, **params))["items"]:
                    seen[item["id"]] = item
            for item in self.rng.sample(list(seen.values()), k=min(2, len(seen))):
                await self._get(f"/v1/recipes/{item['id']}", account)
                await self._get(f"/v1/recipes/{item['id']}/comments", account)
            await self._get("/v1/notifications/unread-count", account)
        anonymous = await self._get("/v1/feed/discover", None, limit=20)
        for item in anonymous["items"]:
            seen[item["id"]] = item
        return list(seen.values())

    # ── Posting ─────────────────────────────────────────────────────────────

    async def post_recipe(self) -> dict[str, Any] | None:
        """Post the next pool recipe, or a member's copy once the pool is all up."""
        waiting = [e for e in self.pool["recipes"] if e["key"] not in self.state["posted"]]
        if not waiting:
            return await self.post_copy()
        entry = self.rng.choice(waiting)
        account = self.poster.accounts.get(entry.get("author", "")) or self.rng.choice(
            self.accounts
        )
        return await self._post(entry, account, entry["key"])

    async def post_copy(self) -> dict[str, Any] | None:
        """A member posts their own version of a pool recipe, or forks it."""
        by_key = {e["key"]: e for e in self.pool["recipes"]}
        originals = [
            (key, rid)
            for key, rid in self.state["posted"].items()
            if "~" not in key and key in by_key and rid in self.state["recipes"]
        ]
        for _ in range(30):
            if not originals:
                return None
            key, source = self.rng.choice(originals)
            entry = by_key[key]
            author = self.state["recipes"][source]["author"]
            others = [a for a in self.accounts if a.name != author]
            if not others:
                return None
            account = self.rng.choice(others)
            lang = entry["recipe"].get("language", "he")
            how = self.rng.choice(["fork", *range(len(VARIANTS.get(lang, VARIANTS["en"])))])
            mark = f"copy:{key}:{account.name}:{how}"
            if mark in self.state["done"]:
                continue
            self.state["copies"] = self.state.get("copies", 0) + 1
            ref = f"{key}~{self.state['copies']}"
            title = entry["recipe"].get("title", "")
            if how == "fork":
                step = {"as": account.name, "do": "fork", "recipe": source, "ref": ref}
                rid = await self._run(step, f"{account.handle} forked {title}")
                if not rid:
                    return None
                self._remember(rid, ref, entry, account, lang, mark)
                return {"id": rid, "title": title, "author": {"id": account.user_id}}
            names = VARIANTS.get(lang, VARIANTS["en"])
            new_title = names[int(how)].format(t=title)[:200]
            note = self.rng.choice(TWEAKS.get(lang, TWEAKS["en"]))
            return await self._post(entry, account, ref, title=new_title, note=note, mark=mark)
        return None

    async def _post(
        self,
        entry: dict[str, Any],
        account: Account,
        ref: str,
        *,
        title: str | None = None,
        note: str | None = None,
        mark: str | None = None,
    ) -> dict[str, Any] | None:
        body = copy.deepcopy(entry["recipe"])
        body.update(await self._taxonomy(entry))
        if title:
            body["title"] = title
        description = body.get("description") or ""
        if note:
            description = f"{note}\n\n{description}".strip()
        cover, step_photos, credit_lines = self._dress(entry, body, first=title is None)
        label = f"{account.handle} posted {body.get('title')}"
        step: dict[str, Any] = {"as": account.name, "do": "recipe", "ref": ref}
        dressed = copy.deepcopy(body)
        _describe(dressed, description, credit_lines)
        step["recipe"] = dressed
        if cover:
            step["cover"], step["alt"] = cover["url"], cover.get("alt") or body.get("title")
        if step_photos:
            step["step_photos"] = step_photos
        rid = await self._run(step, label, record=not (cover or step_photos))
        if not rid and (cover or step_photos):
            # A photo that won't download shouldn't stop the post: post it without photos.
            _describe(body, description, [])
            plain = {"as": account.name, "do": "recipe", "ref": ref, "recipe": body}
            rid = await self._run(plain, f"{label} (without photos)")
        if not rid:
            return None
        lang = body.get("language", "he")
        self._remember(rid, ref, entry, account, lang, mark)
        return {"id": rid, "title": body.get("title", ""), "author": {"id": account.user_id}}

    def _dress(
        self, entry: dict[str, Any], body: dict[str, Any], *, first: bool
    ) -> tuple[dict[str, Any] | None, list[dict[str, Any]], list[str]]:
        """Pick photos the way members add them: most get a cover, many a few step photos."""
        photos = entry_photos(entry)
        if not photos:
            return None, [], []
        used: list[dict[str, Any]] = []
        cover = None
        if self.rng.random() < COVER_CHANCE:
            cover = photos[0] if first else self.rng.choice(photos)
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
                sorted(self.rng.sample(slots, count)), self.rng.sample(rest, count), strict=True
            ):
                alt = photo.get("alt") or body.get("title")
                step_photos.append({"section": i, "step": j, "url": photo["url"], "alt": alt})
                used.append(photo)
        credit_lines = list(dict.fromkeys(p["credit"] for p in used if p.get("credit")))
        return cover, step_photos, credit_lines

    async def dress_old(self) -> None:
        """Add photos to recipes the helper posted before it had any, as their authors would."""
        by_key = {e["key"]: e for e in self.pool["recipes"]}
        todo = [(rid, k) for rid, k in self.state["recipes"].items() if not k.get("dressed")]
        for rid, known in todo[:BACKFILL_PER_RUN]:
            entry = by_key.get(known.get("key", ""))
            account = self.poster.accounts.get(known.get("author", ""))
            known["dressed"] = True
            if entry is None or account is None:
                continue
            try:
                doc = (await self.poster.call("GET", f"/v1/recipes/{rid}", account)).json()
                if doc.get("cover") or doc.get("status") != "published":
                    continue
                body = copy.deepcopy(entry["recipe"])
                body.update(await self._taxonomy(entry))
                body["title"] = doc["title"]
                body["visibility"] = doc.get("visibility") or "public"
                cover, step_photos, credit_lines = self._dress(
                    entry, body, first=not known.get("copy")
                )
                if not (cover or step_photos):
                    continue
                old = doc.get("description") or ""
                _describe(body, old, [c for c in credit_lines if c not in old])
                if cover:
                    alt = cover.get("alt") or doc["title"]
                    body["cover_media_id"] = await self.poster.upload(account, cover["url"], alt)
                await self.poster.add_step_photos(account, body, step_photos)
                saved = await self.poster.call(
                    "PUT",
                    f"/v1/recipes/{rid}",
                    account,
                    json=body,
                    headers={"If-Match": f'"{doc["version"]}"'},
                )
                await self.poster.call(
                    "POST",
                    f"/v1/recipes/{rid}/publish",
                    account,
                    headers={"If-Match": f'"{saved.json()["version"]}"'},
                )
            except PlanError as exc:
                if "(404)" not in str(exc):
                    self.report.failed.append(f"adding photos to {rid}: {exc}")
                continue
            self.report.done.append(f"{account.handle} added photos to {doc['title']}")

    def _remember(
        self,
        rid: str,
        ref: str,
        entry: dict[str, Any],
        account: Account,
        lang: str,
        mark: str | None,
    ) -> None:
        self.state["posted"][ref] = rid
        known: dict[str, Any] = {
            "kind": entry.get("kind", "cooked"),
            "lang": lang,
            "author": account.name,
            "key": entry["key"],
            # A fork starts without photos; the next run adds them like any other edit.
            "dressed": not (mark or "").endswith(":fork"),
        }
        if mark:
            known["copy"] = mark
            self.state["done"].append(mark)
        self.state["recipes"][rid] = known

    async def prune(self) -> None:
        """Delete the oldest copies once more than `keep` of the helper's recipes are up."""
        extra = len(self.state["posted"]) - self.keep
        copies = [(ref, rid) for ref, rid in self.state["posted"].items() if "~" in ref]
        for ref, rid in copies[: max(extra, 0)]:
            known = self.state["recipes"].get(rid, {})
            account = self.poster.accounts.get(known.get("author", ""))
            if account is None:
                continue
            try:
                await self.poster.call("DELETE", f"/v1/recipes/{rid}", account)
            except PlanError as exc:
                if "(404)" not in str(exc):
                    self.report.failed.append(f"deleting an old copy: {exc}")
                    continue
            del self.state["posted"][ref]
            self.state["recipes"].pop(rid, None)
            self.state["done"] = [
                d for d in self.state["done"] if rid not in d and d != known.get("copy")
            ]
            self.report.done.append(f"{account.handle} deleted an old copy")

    async def _taxonomy(self, entry: dict[str, Any]) -> dict[str, Any]:
        if "taxonomy" not in self.state:
            categories = await self._get("/v1/categories", None)
            cuisines = await self._get("/v1/cuisines", None)
            self.state["taxonomy"] = {
                "categories": {c["slug"]: c["id"] for c in categories},
                "cuisines": {c["slug"]: c["id"] for c in cuisines},
            }
        known = self.state["taxonomy"]
        out: dict[str, Any] = {
            "category_ids": [
                known["categories"][c]
                for c in entry.get("categories", [])
                if c in known["categories"]
            ]
        }
        if entry.get("cuisine") in known["cuisines"]:
            out["cuisine_id"] = known["cuisines"][entry["cuisine"]]
        return out

    # ── Actions ─────────────────────────────────────────────────────────────

    async def act(self, feed: list[dict[str, Any]]) -> None:
        action = self.rng.choices(list(WEIGHTS), weights=list(WEIGHTS.values()))[0]
        actor = self.rng.choice(self.accounts)
        if action == "follow":
            await self._follow(actor)
            return
        if action == "reply":
            await self._reply(actor)
            return
        others = [r for r in feed if r.get("author", {}).get("id") != actor.user_id]
        if not others:
            return
        recipe = self.rng.choice(others)
        rid = recipe["id"]
        if action in {"like", "save"}:
            if self._first(f"{action}:{actor.name}:{rid}"):
                await self._run(
                    {"as": actor.name, "do": action, "recipe": rid},
                    f"{actor.handle} {action}d {recipe['title']}",
                )
        elif action == "rate":
            if self._first(f"rate:{actor.name}:{rid}"):
                stars = self.rng.choices([5, 4, 3], weights=[6, 3, 1])[0]
                await self._run(
                    {"as": actor.name, "do": "rate", "recipe": rid, "stars": stars},
                    f"{actor.handle} gave {recipe['title']} {stars} stars",
                )
        elif action == "comment":
            body = self._pick_line("comments", recipe, actor, rid)
            if body:
                await self._run(
                    {"as": actor.name, "do": "comment", "recipe": rid, "body": body},
                    f"{actor.handle} commented on {recipe['title']}",
                )
        elif action == "cooked" and self._first(f"cooked:{actor.name}:{rid}"):
            note = self._pick_line("cooked_notes", recipe, actor, rid)
            step: dict[str, Any] = {"as": actor.name, "do": "cooked", "recipe": rid, "note": note}
            photo = self._cooked_photo(rid)
            if photo:
                step["photo"], step["alt"] = photo.get("url"), photo.get("alt")
            await self._run(step, f"{actor.handle} cooked {recipe['title']}")

    async def _follow(self, actor: Account) -> None:
        others = [a for a in self.accounts if a.user_id != actor.user_id]
        if not others:
            return
        other = self.rng.choice(others)
        if self._first(f"follow:{actor.name}:{other.name}"):
            await self._run(
                {"as": actor.name, "do": "follow", "user": other.handle},
                f"{actor.handle} followed {other.handle}",
            )

    async def _reply(self, author: Account) -> None:
        """The author of a recipe answers a comment someone left on it."""
        own = [rid for rid, r in self.state["recipes"].items() if r["author"] == author.name]
        self.rng.shuffle(own)
        for rid in own[:3]:
            comments = await self._get(f"/v1/recipes/{rid}/comments", author, limit=50)
            for comment in comments["items"]:
                answered = any(r["author"]["id"] == author.user_id for r in comment["replies"])
                if answered or comment["author"]["id"] == author.user_id:
                    continue
                lang = self.state["recipes"][rid]["lang"]
                reply = self._reply_text(comment["body"], lang)
                step = {
                    "as": author.name,
                    "do": "comment",
                    "recipe": rid,
                    "reply_to": comment["id"],
                    "body": reply,
                }
                await self._run(step, f"{author.handle} answered a comment")
                return

    # ── Helpers ─────────────────────────────────────────────────────────────

    async def _run(self, step: dict[str, Any], label: str, *, record: bool = True) -> str | None:
        try:
            await self.poster.run_steps([step])
        except PlanError as exc:
            if record:
                self.report.failed.append(f"{label}: {exc}")
            return None
        self.report.done.append(label)
        if step.get("ref"):
            return self.poster.result.refs.get(step["ref"])
        return label

    def _first(self, key: str) -> bool:
        if key in self.state["done"]:
            return False
        self.state["done"].append(key)
        return True

    def _lang_kind(self, recipe: dict[str, Any]) -> tuple[str, str]:
        known = self.state["recipes"].get(recipe["id"])
        if known:
            return known["lang"], known["kind"]
        return ("he" if HEBREW.search(recipe.get("title", "")) else "en"), "cooked"

    def _lines(self, section: str, lang: str, kind: str) -> list[Any]:
        by_lang = self.pool.get(section, {}).get(lang, {})
        if isinstance(by_lang, list):
            return by_lang
        lines: list[Any] = by_lang.get(kind) or by_lang.get("cooked") or []
        return lines

    def _pick_line(
        self, section: str, recipe: dict[str, Any], actor: Account, rid: str
    ) -> str | None:
        lang, kind = self._lang_kind(recipe)
        fresh = []
        for line in self._lines(section, lang, kind):
            text = line[0] if isinstance(line, list) else line
            if text and f"{section}:{rid}:{text}" not in self.state["done"]:
                fresh.append(text)
        if not fresh:
            return None
        text = self.rng.choice(fresh)
        self.state["done"].append(f"{section}:{rid}:{text}")
        return str(text)

    def _reply_text(self, comment: str, lang: str) -> str:
        for kind in KINDS:
            for line in self._lines("comments", lang, kind):
                if isinstance(line, list) and line[0] == comment and len(line) > 1 and line[1]:
                    return str(line[1])
        generic = self.pool.get("replies", {}).get(lang) or ["תודה!"]
        return str(self.rng.choice(generic))

    def _cooked_photo(self, rid: str) -> dict[str, Any] | None:
        key = self.state["recipes"].get(rid, {}).get("key") or ""
        photos = list(self.pool.get("cooked_photos", {}).get(key, []))
        entry = next((e for e in self.pool["recipes"] if e["key"] == key), None)
        if entry:
            photos += [{"url": p["url"], "alt": p.get("alt")} for p in entry_photos(entry)[1:]]
        if not photos or self.rng.random() >= COOKED_PHOTO_CHANCE:
            return None
        photo: dict[str, Any] = self.rng.choice(photos)
        return photo


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("data", type=Path, help="folder with accounts.json, pool.json, state.json")
    parser.add_argument("--base-url", required=True, help="API root, e.g. https://host")
    parser.add_argument(
        "--recipes", type=parse_range, default=(6, 7), help="recipes per run, e.g. 6-7"
    )
    parser.add_argument("--actions", type=parse_range, default=(25, 40), help="actions per run")
    parser.add_argument(
        "--keep", type=int, default=300, help="delete the oldest copies past this many recipes"
    )
    args = parser.parse_args(argv)
    if is_shabbat(datetime.now(ISRAEL)):
        _out("Shabbat: no traffic today")
        return 0
    try:
        accounts = load_accounts(args.data / "accounts.json")
        pool = _load(args.data / "pool.json", {"recipes": []})
        validate_pool(pool)
    except PlanError as exc:
        _out(f"error: {exc}", err=True)
        return 1
    state_path = args.data / "state.json"
    state = _load(state_path, {})

    async def go() -> Report:
        async with httpx.AsyncClient(base_url=args.base_url.rstrip("/"), timeout=60) as client:
            poster = Poster(client, {"accounts": accounts, "steps": []}, base_dir=args.data)
            await poster.sign_in_all()
            traffic = Traffic(
                poster,
                pool,
                state,
                random.Random(),  # noqa: S311 - chooses test traffic, not secrets
                recipes=args.recipes,
                actions=args.actions,
                keep=args.keep,
            )
            try:
                return await traffic.run()
            finally:
                _save(state_path, state)

    try:
        report = asyncio.run(go())
    except PlanError as exc:
        _out(f"error: {exc}", err=True)
        return 1
    _out(report.summary())
    return 1 if report.failed and not report.done else 0


if __name__ == "__main__":
    raise SystemExit(main())
