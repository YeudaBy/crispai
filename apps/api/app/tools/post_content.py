"""Post test content to a Crispai server through its public API, as real accounts would.

Nothing here touches the database: every change is an ordinary API call made by an
account that already exists (sign-up needs email verification, so create and verify
the accounts first). What to post comes from a JSON plan given at run time; no content
is kept in the repository. See apps/api/README.md for the plan format.

    uv run python -m app.tools.post_content plan.json --base-url https://staging.example
"""

from __future__ import annotations

import argparse
import asyncio
import copy
import getpass
import json
import mimetypes
import os
import sys
import uuid
from collections.abc import Awaitable, Callable
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any

import httpx

USER_AGENT = "crispai-post-content/1.1 (https://github.com/YeudaBy/crispai)"
IMAGE_TYPES = {"image/jpeg", "image/png", "image/webp"}
ACTIONS = {"recipe", "fork", "follow", "like", "save", "rate", "comment", "cooked", "report"}
REPORT_TARGETS = {"recipe", "comment", "user", "cooked_post"}


class PlanError(Exception):
    """The plan is malformed, or a step could not be carried out."""


@dataclass
class Account:
    name: str
    login: str
    password: str
    token: str = ""
    user_id: str = ""
    handle: str = ""


@dataclass
class Result:
    done: list[str] = field(default_factory=list)
    refs: dict[str, str] = field(default_factory=dict)


Wait = Callable[[], Awaitable[None]]


async def _sleep() -> None:
    await asyncio.sleep(2)


def _password(name: str, spec: dict[str, Any]) -> str:
    if "password" in spec:
        raise PlanError(
            f"account {name!r}: don't put passwords in the plan; use password_env "
            "or leave it out to be asked."
        )
    env = spec.get("password_env")
    if env:
        value = os.environ.get(env)
        if not value:
            raise PlanError(f"account {name!r}: environment variable {env} is not set.")
        return value
    if not sys.stdin.isatty():
        raise PlanError(f"account {name!r}: set password_env, or run in a terminal to be asked.")
    return getpass.getpass(f"password for {spec['login']}: ")


def load_plan(path: Path) -> dict[str, Any]:
    try:
        plan: dict[str, Any] = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError) as exc:
        raise PlanError(f"can't read the plan: {exc}") from exc
    validate_plan(plan)
    return plan


def validate_plan(plan: dict[str, Any]) -> None:
    accounts = plan.get("accounts")
    steps = plan.get("steps")
    if not isinstance(accounts, dict) or not accounts:
        raise PlanError("the plan needs an 'accounts' object.")
    if not isinstance(steps, list):
        raise PlanError("the plan needs a 'steps' list.")
    for name, spec in accounts.items():
        if not isinstance(spec, dict) or not spec.get("login"):
            raise PlanError(f"account {name!r} needs a 'login' (email or handle).")
    refs: set[str] = set()
    for number, step in enumerate(steps, 1):
        where = f"step {number}"
        if not isinstance(step, dict):
            raise PlanError(f"{where} is not an object.")
        action = step.get("do")
        if action not in ACTIONS:
            raise PlanError(f"{where}: 'do' must be one of {', '.join(sorted(ACTIONS))}.")
        if step.get("as") not in accounts:
            raise PlanError(f"{where}: 'as' must name one of the accounts.")
        if action == "recipe" and not isinstance(step.get("recipe"), dict):
            raise PlanError(f"{where}: a recipe step needs a 'recipe' object (the API body).")
        if action in {"fork", "like", "save", "rate", "comment", "cooked"}:
            _check_ref(step.get("recipe"), refs, f"{where}: 'recipe'")
        if action == "follow" and not step.get("user"):
            raise PlanError(f"{where}: a follow step needs 'user' (a handle).")
        if action == "rate" and step.get("stars") not in {1, 2, 3, 4, 5}:
            raise PlanError(f"{where}: 'stars' must be 1 to 5.")
        if action == "comment":
            if not step.get("body"):
                raise PlanError(f"{where}: a comment needs a 'body'.")
            if step.get("reply_to") is not None:
                _check_ref(step["reply_to"], refs, f"{where}: 'reply_to'")
        if action == "report":
            if step.get("target") not in REPORT_TARGETS:
                raise PlanError(f"{where}: 'target' must be one of {', '.join(REPORT_TARGETS)}.")
            if not step.get("reason"):
                raise PlanError(f"{where}: a report needs a 'reason'.")
            if step["target"] == "user":
                if not step.get("user"):
                    raise PlanError(f"{where}: reporting a user needs 'user' (a handle).")
            else:
                _check_ref(step.get("id"), refs, f"{where}: 'id'")
        ref = step.get("ref")
        if ref is not None:
            if not isinstance(ref, str) or not ref or ref in refs:
                raise PlanError(f"{where}: 'ref' must be a new, non-empty name.")
            refs.add(ref)


def _check_ref(value: object, refs: set[str], what: str) -> None:
    if not isinstance(value, str) or not value:
        raise PlanError(f"{what} is missing.")
    if value in refs or _is_uuid(value):
        return
    raise PlanError(f"{what} {value!r} is neither an earlier ref nor an id.")


def _is_uuid(value: str) -> bool:
    try:
        uuid.UUID(value)
    except ValueError:
        return False
    return True


class Poster:
    def __init__(
        self,
        client: httpx.AsyncClient,
        plan: dict[str, Any],
        *,
        base_dir: Path,
        wait: Wait = _sleep,
        media_attempts: int = 60,
    ) -> None:
        self.client = client
        self.plan = plan
        self.base_dir = base_dir
        self.wait = wait
        self.media_attempts = media_attempts
        self.result = Result()
        self.accounts: dict[str, Account] = {}
        self.user_ids: dict[str, str] = {}

    async def run(self) -> Result:
        await self.sign_in_all()
        await self.run_steps(self.plan["steps"])
        return self.result

    async def sign_in_all(self) -> None:
        for name, spec in self.plan["accounts"].items():
            self.accounts[name] = Account(name, spec["login"], _password(name, spec))
        for account in self.accounts.values():
            await self.sign_in(account)

    async def run_steps(self, steps: list[dict[str, Any]]) -> None:
        for number, step in enumerate(steps, 1):
            try:
                note = await self.step(step)
            except PlanError as exc:
                raise PlanError(f"step {number} ({step['do']}): {exc}") from exc
            self.result.done.append(f"{number}. {step['as']} {step['do']}: {note}")

    # ── HTTP ────────────────────────────────────────────────────────────────

    async def call(
        self, method: str, path: str, account: Account | None = None, **kwargs: Any
    ) -> httpx.Response:
        headers = {"User-Agent": USER_AGENT, **kwargs.pop("headers", {})}
        if account is not None:
            headers["Authorization"] = f"Bearer {account.token}"
        for _ in range(5):
            response = await self.client.request(method, path, headers=headers, **kwargs)
            if response.status_code != 429:
                break
            await asyncio.sleep(min(int(response.headers.get("retry-after", "5")), 65))
        if response.is_error:
            problem = _problem(response)
            raise PlanError(f"{method} {path} failed ({response.status_code}): {problem}")
        return response

    async def sign_in(self, account: Account) -> None:
        body = {"login": account.login, "password": account.password, "client": "web"}
        data = (await self.call("POST", "/v1/auth/login", json=body)).json()
        if "access_token" not in data:
            raise PlanError(f"{account.login} uses two-step sign-in (MFA); use another account.")
        account.token = data["access_token"]
        account.user_id = data["user"]["id"]
        account.handle = data["user"]["handle"]
        self.user_ids[account.handle] = account.user_id

    # ── Steps ───────────────────────────────────────────────────────────────

    async def step(self, step: dict[str, Any]) -> str:
        account = self.accounts[step["as"]]
        action = step["do"]
        if action == "recipe":
            return await self._recipe(account, step)
        if action == "fork":
            return await self._fork(account, step)
        if action == "follow":
            user_id = await self._user_id(step["user"])
            await self.call("POST", f"/v1/users/{user_id}/follow", account)
            return f"follows @{step['user'].lstrip('@')}"
        if action == "report":
            return await self._report(account, step)
        recipe_id = self._id(step["recipe"])
        if action in {"like", "save"}:
            await self.call("POST", f"/v1/recipes/{recipe_id}/{action}", account)
            return recipe_id
        if action == "rate":
            body = {"stars": step["stars"]}
            await self.call("PUT", f"/v1/recipes/{recipe_id}/rating", account, json=body)
            return f"{step['stars']} stars on {recipe_id}"
        if action == "comment":
            payload: dict[str, Any] = {"body": step["body"]}
            if step.get("reply_to"):
                payload["parent_id"] = self._id(step["reply_to"])
            response = await self.call(
                "POST", f"/v1/recipes/{recipe_id}/comments", account, json=payload
            )
            return self._remember(step, response.json()["id"])
        if action == "cooked":
            cooked: dict[str, Any] = {"note": step.get("note")}
            if step.get("photo"):
                cooked["media_id"] = await self.upload(account, step["photo"], step.get("alt"))
            response = await self.call(
                "POST", f"/v1/recipes/{recipe_id}/cooked", account, json=cooked
            )
            return self._remember(step, response.json()["id"])
        raise PlanError(f"unknown action {action!r}")

    async def _recipe(self, account: Account, step: dict[str, Any]) -> str:
        body = {"visibility": "public", **copy.deepcopy(step["recipe"])}
        if step.get("cover"):
            body["cover_media_id"] = await self.upload(
                account, step["cover"], step.get("alt") or body.get("title")
            )
        await self.add_step_photos(account, body, step.get("step_photos", []))
        created = (await self.call("POST", "/v1/recipes", account, json=body)).json()
        if step.get("publish", True):
            await self._publish(account, created["id"], created["version"])
        return self._remember(step, created["id"])

    async def add_step_photos(
        self, account: Account, body: dict[str, Any], photos: list[dict[str, Any]]
    ) -> None:
        """Upload each {"section", "step", "url", "alt"} and put it on that step of the body."""
        for photo in photos:
            try:
                target = body["step_sections"][photo["section"]]["steps"][photo["step"]]
            except (KeyError, IndexError, TypeError) as exc:
                raise PlanError(f"no step {photo.get('section')}.{photo.get('step')}") from exc
            target["media_id"] = await self.upload(account, photo["url"], photo.get("alt"))

    async def _fork(self, account: Account, step: dict[str, Any]) -> str:
        source = self._id(step["recipe"])
        forked = (await self.call("POST", f"/v1/recipes/{source}/fork", account)).json()
        version = forked["version"]
        if step.get("publish", True):
            visibility = step.get("visibility", "public")
            changed = await self.call(
                "PUT",
                f"/v1/recipes/{forked['id']}/visibility",
                account,
                json={"visibility": visibility},
                headers={"If-Match": f'"{version}"'},
            )
            version = changed.json().get("version", version)
            await self._publish(account, forked["id"], version)
        return self._remember(step, forked["id"])

    async def _publish(self, account: Account, recipe_id: str, version: int) -> None:
        await self.call(
            "POST",
            f"/v1/recipes/{recipe_id}/publish",
            account,
            headers={"If-Match": f'"{version}"'},
        )

    async def _report(self, account: Account, step: dict[str, Any]) -> str:
        target = step["target"]
        target_id = await self._user_id(step["user"]) if target == "user" else self._id(step["id"])
        body = {
            "target_type": target,
            "target_id": target_id,
            "reason": step["reason"],
            "details": step.get("details"),
        }
        await self.call("POST", "/v1/reports", account, json=body)
        return f"{target} {target_id} as {step['reason']}"

    # ── Helpers ─────────────────────────────────────────────────────────────

    def _remember(self, step: dict[str, Any], created_id: str) -> str:
        if step.get("ref"):
            self.result.refs[step["ref"]] = created_id
        return created_id

    def _id(self, value: str) -> str:
        if value in self.result.refs:
            return self.result.refs[value]
        if _is_uuid(value):
            return value
        raise PlanError(f"unknown ref {value!r}")

    async def _user_id(self, handle: str) -> str:
        handle = handle.lstrip("@")
        if handle not in self.user_ids:
            profile = (await self.call("GET", f"/v1/users/{handle}")).json()
            self.user_ids[handle] = profile["id"]
        return self.user_ids[handle]

    async def _read_photo(self, source: str) -> tuple[bytes, str]:
        if source.startswith(("http://", "https://")):
            async with httpx.AsyncClient(
                headers={"User-Agent": USER_AGENT}, follow_redirects=True, timeout=60
            ) as outside:
                response = await outside.get(source)
            if response.is_error:
                raise PlanError(f"can't download {source} ({response.status_code})")
            kind = response.headers.get("content-type", "").split(";")[0].strip()
            return response.content, kind
        path = (self.base_dir / source).resolve()
        try:
            data = await asyncio.to_thread(path.read_bytes)
        except OSError as exc:
            raise PlanError(f"can't read photo {source}: {exc}") from exc
        return data, mimetypes.guess_type(path.name)[0] or ""

    async def upload(self, account: Account, source: str, alt: str | None) -> str:
        data, kind = await self._read_photo(source)
        if kind not in IMAGE_TYPES:
            raise PlanError(f"{source} is not a JPEG, PNG or WebP image ({kind or 'unknown'})")
        ticket = (
            await self.call(
                "POST",
                "/v1/media/uploads",
                account,
                json={"content_type": kind, "size": len(data), "alt_text": alt},
            )
        ).json()
        upload = ticket["upload"]
        put = await self.client.put(upload["url"], content=data, headers=upload["headers"])
        if put.is_error:
            raise PlanError(f"uploading {source} failed ({put.status_code})")
        media_id: str = ticket["media_id"]
        await self.call("POST", f"/v1/media/{media_id}/complete", account)
        for _ in range(self.media_attempts):
            status = (await self.call("GET", f"/v1/media/{media_id}", account)).json()["status"]
            if status == "ready":
                return media_id
            if status in {"failed", "rejected"}:
                raise PlanError(f"the server rejected {source} ({status})")
            await self.wait()
        raise PlanError(f"{source} was still processing; is the API worker running?")


def _problem(response: httpx.Response) -> str:
    try:
        body = response.json()
    except ValueError:
        return response.text[:200]
    if isinstance(body, dict):
        detail = body.get("detail") or body.get("title") or body
        errors = body.get("errors")
        return f"{detail} {errors}" if errors else str(detail)
    return str(body)[:200]


def _out(text: str, *, err: bool = False) -> None:
    (sys.stderr if err else sys.stdout).write(text + "\n")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("plan", type=Path, help="JSON plan: accounts and steps")
    parser.add_argument("--base-url", required=True, help="API root, e.g. https://host")
    parser.add_argument("--check", action="store_true", help="only validate the plan")
    parser.add_argument("--yes", action="store_true", help="don't ask before posting")
    args = parser.parse_args(argv)
    try:
        plan = load_plan(args.plan)
    except PlanError as exc:
        _out(f"error: {exc}", err=True)
        return 1
    _out(f"{len(plan['accounts'])} accounts, {len(plan['steps'])} steps for {args.base_url}")
    if args.check:
        return 0
    if not args.yes and input("Post this content? [y/N] ").strip().lower() != "y":
        _out("nothing posted")
        return 1

    result = Result()

    async def go() -> None:
        async with httpx.AsyncClient(base_url=args.base_url.rstrip("/"), timeout=60) as client:
            poster = Poster(client, plan, base_dir=args.plan.parent)
            poster.result = result
            await poster.run()

    failure: PlanError | None = None
    try:
        asyncio.run(go())
    except PlanError as exc:
        failure = exc
    _out("\n".join(result.done) or "nothing posted")
    if result.refs:
        _out(json.dumps(result.refs, indent=2))
    if failure is not None:
        _out(f"error: {failure}", err=True)
        _out("The steps listed above were posted; take them out before running again.")
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
