import json
from pathlib import Path
from typing import Any

import pytest
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.tools.post_content import PlanError, Poster, main, validate_plan
from tests.conftest import RunJobs
from tests.helpers import DEFAULT_PASSWORD, bearer, verified_session
from tests.images import jpeg_bytes

RECIPE = {
    "title": "שקשוקה",
    "language": "he",
    "ingredient_sections": [{"items": [{"raw_text": "6 ביצים", "name": "ביצים"}]}],
    "step_sections": [{"steps": [{"text": "מטגנים בצל ומוסיפים עגבניות."}]}],
}


def _plan(photo: str) -> dict[str, Any]:
    return {
        "accounts": {
            "dana": {"login": "dana@example.com", "password_env": "DANA_PASSWORD"},
            "avi": {"login": "avi_cohen", "password_env": "AVI_PASSWORD"},
        },
        "steps": [
            {"as": "dana", "do": "recipe", "ref": "shak", "recipe": RECIPE, "cover": photo},
            {"as": "avi", "do": "follow", "user": "@dana_levi"},
            {"as": "avi", "do": "like", "recipe": "shak"},
            {"as": "avi", "do": "save", "recipe": "shak"},
            {"as": "avi", "do": "rate", "recipe": "shak", "stars": 5},
            {"as": "avi", "do": "comment", "recipe": "shak", "ref": "q", "body": "כמה חריף?"},
            {"as": "dana", "do": "comment", "recipe": "shak", "reply_to": "q", "body": "קצת"},
            {"as": "avi", "do": "cooked", "recipe": "shak", "ref": "c", "photo": photo},
            {"as": "avi", "do": "fork", "recipe": "shak", "ref": "f"},
            {"as": "dana", "do": "report", "target": "cooked_post", "id": "c", "reason": "spam"},
            {
                "as": "dana",
                "do": "report",
                "target": "user",
                "user": "avi_cohen",
                "reason": "other",
            },
        ],
    }


async def test_posts_every_kind_of_content_through_the_api(
    client: AsyncClient,
    db: AsyncSession,
    run_jobs: RunJobs,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    await verified_session(client, db)
    await verified_session(client, db, email="avi@example.com", display_name="Avi Cohen")
    monkeypatch.setenv("DANA_PASSWORD", DEFAULT_PASSWORD)
    monkeypatch.setenv("AVI_PASSWORD", DEFAULT_PASSWORD)
    (tmp_path / "shakshuka.jpg").write_bytes(jpeg_bytes())
    plan = _plan("shakshuka.jpg")
    validate_plan(plan)

    async def process() -> None:
        await run_jobs()

    result = await Poster(client, plan, base_dir=tmp_path, wait=process).run()

    assert len(result.done) == len(plan["steps"])
    assert set(result.refs) == {"shak", "q", "c", "f"}
    recipe = (await client.get(f"/v1/recipes/{result.refs['shak']}")).json()
    assert recipe["status"] == "published"
    assert recipe["visibility"] == "public"
    assert set(recipe["cover"]["urls"]) == {"thumb", "md", "lg"}
    fork = (await client.get(f"/v1/recipes/{result.refs['f']}")).json()
    assert fork["status"] == "published"

    comments = (await client.get(f"/v1/recipes/{result.refs['shak']}/comments")).json()
    question = next(c for c in comments["items"] if c["id"] == result.refs["q"])
    assert question["body"] == "כמה חריף?"
    assert len(question["replies"]) == 1
    cooked = (await client.get(f"/v1/recipes/{result.refs['shak']}/cooked")).json()
    assert [p["id"] for p in cooked["items"]] == [result.refs["c"]]
    assert cooked["items"][0]["photo"] is not None

    avi = await client.post(
        "/v1/auth/login", json={"login": "avi_cohen", "password": DEFAULT_PASSWORD}
    )
    token = avi.json()["access_token"]
    state = (await client.get(f"/v1/recipes/{result.refs['shak']}", headers=bearer(token))).json()
    assert state["viewer"]["liked"] is True
    assert state["viewer"]["saved"] is True


def test_refuses_passwords_and_unknown_refs() -> None:
    plan = _plan("x.jpg")
    plan["accounts"]["dana"]["password"] = "hunter2"
    validate_plan(plan)  # the shape is fine; the password is refused when the run starts
    plan = _plan("x.jpg")
    plan["steps"][2]["recipe"] = "nope"
    with pytest.raises(PlanError, match="neither an earlier ref"):
        validate_plan(plan)
    plan = _plan("x.jpg")
    plan["steps"][0]["do"] = "delete"
    with pytest.raises(PlanError, match="'do' must be one of"):
        validate_plan(plan)


async def test_password_in_plan_is_refused(client: AsyncClient, tmp_path: Path) -> None:
    plan = _plan("x.jpg")
    plan["accounts"]["dana"]["password"] = "hunter2"
    with pytest.raises(PlanError, match="don't put passwords in the plan"):
        await Poster(client, plan, base_dir=tmp_path).run()


def test_check_only_validates(tmp_path: Path, capsys: pytest.CaptureFixture[str]) -> None:
    path = tmp_path / "plan.json"
    path.write_text(json.dumps(_plan("x.jpg")), encoding="utf-8")
    assert main([str(path), "--base-url", "http://localhost:8000", "--check"]) == 0
    assert "2 accounts, 11 steps" in capsys.readouterr().out
    path.write_text("{}", encoding="utf-8")
    assert main([str(path), "--base-url", "http://localhost:8000", "--check"]) == 1
