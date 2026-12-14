"""Remove the recipe content that test accounts posted on a Crispi server, through its public API.

Each account in the accounts file signs in and deletes, as itself:

- every recipe it owns (drafts, forks and archived ones too), which takes the comments,
  "I cooked this" posts, likes and ratings on those recipes out of view with it;
- its own collections, apart from the automatic "Saved" one;
- on recipes that other people own and that stay up: its comments and cooked posts, and
  its like, save and rating.

Accounts are kept, and so are follows. Nothing touches the database directly.

    uv run python -m app.tools.clear_recipes accounts.json --base-url https://staging.example

The accounts file is the "accounts" object of a post_content plan, for example
{"dana": {"login": "dana_quick", "password_env": "DANA_PASSWORD"}}.
"""

from __future__ import annotations

import argparse
import asyncio
import json
from collections import Counter
from pathlib import Path
from typing import Any

import httpx

from app.tools.post_content import Account, PlanError, Poster, _out

PAGE = 50


def load_accounts(path: Path) -> dict[str, Any]:
    try:
        accounts = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError) as exc:
        raise PlanError(f"can't read the accounts file: {exc}") from exc
    if isinstance(accounts, dict) and isinstance(accounts.get("accounts"), dict):
        accounts = accounts["accounts"]
    if not isinstance(accounts, dict) or not accounts:
        raise PlanError("the accounts file needs an object of accounts.")
    for name, spec in accounts.items():
        if not isinstance(spec, dict) or not spec.get("login"):
            raise PlanError(f"account {name!r} needs a 'login' (email or handle).")
    return accounts


async def pages(
    poster: Poster, path: str, account: Account | None = None, **params: Any
) -> list[dict[str, Any]]:
    """Every item of a cursor-paginated list."""
    items: list[dict[str, Any]] = []
    cursor: str | None = None
    while True:
        query = {"limit": PAGE, **params, **({"cursor": cursor} if cursor else {})}
        body = (await poster.call("GET", path, account, params=query)).json()
        items += body["items"]
        cursor = body.get("next_cursor")
        if not cursor:
            return items


async def _gone(poster: Poster, path: str, account: Account) -> bool:
    """DELETE that counts as done when the thing is already gone."""
    try:
        await poster.call("DELETE", path, account)
    except PlanError as exc:
        if "(404)" in str(exc) or "(409)" in str(exc):
            return False
        raise
    return True


async def clear(poster: Poster, counts: Counter[str]) -> None:
    accounts = list(poster.accounts.values())
    mine = {a.user_id for a in accounts}

    for account in accounts:
        for recipe in await pages(poster, "/v1/me/recipes", account):
            if await _gone(poster, f"/v1/recipes/{recipe['id']}", account):
                counts["recipes"] += 1
        collections = (await poster.call("GET", "/v1/collections", account)).json()
        for collection in collections:
            if collection.get("is_default"):
                continue
            if await _gone(poster, f"/v1/collections/{collection['id']}", account):
                counts["collections"] += 1

    # What's left up belongs to other people. Take the test accounts' traces off it.
    for recipe in await pages(poster, "/v1/recipes", None, sort="new"):
        rid = recipe["id"]
        for comment in await pages(poster, f"/v1/recipes/{rid}/comments", accounts[0]):
            for item in [comment, *comment.get("replies", [])]:
                author = item["author"]["id"]
                if author not in mine:
                    continue
                owner = next(a for a in accounts if a.user_id == author)
                if await _gone(poster, f"/v1/comments/{item['id']}", owner):
                    counts["comments"] += 1
        for post in await pages(poster, f"/v1/recipes/{rid}/cooked", accounts[0]):
            if post["user"]["id"] in mine:
                owner = next(a for a in accounts if a.user_id == post["user"]["id"])
                if await _gone(poster, f"/v1/cooked/{post['id']}", owner):
                    counts["cooked posts"] += 1
        for account in accounts:  # these DELETEs succeed whether or not there was one
            for kind in ("like", "save", "rating"):
                await _gone(poster, f"/v1/recipes/{rid}/{kind}", account)
        counts["other people's recipes checked"] += 1


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("accounts", type=Path, help="JSON file with the test accounts")
    parser.add_argument("--base-url", required=True, help="API root, e.g. https://host")
    parser.add_argument("--yes", action="store_true", help="don't ask before deleting")
    args = parser.parse_args(argv)
    try:
        accounts = load_accounts(args.accounts)
    except PlanError as exc:
        _out(f"error: {exc}", err=True)
        return 1
    names = ", ".join(spec["login"] for spec in accounts.values())
    _out(f"Delete the recipe content of {names} on {args.base_url}")
    if not args.yes and input("Go ahead? [y/N] ").strip().lower() != "y":
        _out("nothing deleted")
        return 1

    counts: Counter[str] = Counter()

    async def go() -> None:
        async with httpx.AsyncClient(base_url=args.base_url.rstrip("/"), timeout=60) as client:
            poster = Poster(client, {"accounts": accounts, "steps": []}, base_dir=Path("."))
            await poster.sign_in_all()
            await clear(poster, counts)

    try:
        asyncio.run(go())
    except PlanError as exc:
        _out(f"error: {exc}", err=True)
        _out(f"deleted before the error: {dict(counts) or 'nothing'}")
        return 1
    _out("deleted: " + (", ".join(f"{n} {k}" for k, n in counts.items()) or "nothing"))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
