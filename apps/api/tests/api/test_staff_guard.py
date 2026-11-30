import pytest
from fastapi import Depends, FastAPI
from httpx import AsyncClient
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.auth_deps import CurrentUser, require_staff, verified_user
from app.core.security.tokens import TokenSigner
from app.modules.users.models import Role, User
from tests.helpers import bearer, register


@pytest.fixture
def app(app: FastAPI) -> FastAPI:
    @app.get("/_test/moderation")
    async def moderation(
        user: CurrentUser = Depends(require_staff(Role.MODERATOR)),
    ) -> dict[str, str]:
        return {"role": user.role}

    @app.get("/_test/admin")
    async def admin(user: CurrentUser = Depends(require_staff(Role.ADMIN))) -> dict[str, str]:
        return {"role": user.role}

    @app.get("/_test/verified")
    async def verified(user: CurrentUser = Depends(verified_user)) -> dict[str, bool]:
        return {"ok": True}

    return app


async def _set_role(db: AsyncSession, role: Role) -> None:
    user = await db.scalar(select(User).where(User.email == "dana@example.com"))
    assert user is not None
    user.role = role
    await db.flush()


def _mfa_token(app: FastAPI, session: dict[str, object]) -> str:
    signer: TokenSigner = app.state.token_signer
    user = session["user"]
    assert isinstance(user, dict)
    token, _ = signer.issue_access_token(
        user_id=user["id"], role="any", session_id=user["id"], amr=("pwd", "mfa")
    )
    return token


async def test_members_are_forbidden(client: AsyncClient) -> None:
    session = await register(client)
    response = await client.get("/_test/moderation", headers=bearer(session["access_token"]))
    assert response.status_code == 403
    assert response.json()["code"] == "forbidden"


async def test_staff_need_mfa(app: FastAPI, client: AsyncClient, db: AsyncSession) -> None:
    session = await register(client)
    await _set_role(db, Role.MODERATOR)
    no_mfa = await client.get("/_test/moderation", headers=bearer(session["access_token"]))
    assert no_mfa.status_code == 403
    assert no_mfa.json()["code"] == "mfa_required"

    with_mfa = await client.get("/_test/moderation", headers=bearer(_mfa_token(app, session)))
    assert with_mfa.status_code == 200
    assert with_mfa.json() == {"role": "moderator"}


async def test_role_hierarchy_and_role_comes_from_database(
    app: FastAPI, client: AsyncClient, db: AsyncSession
) -> None:
    session = await register(client)
    await _set_role(db, Role.MODERATOR)
    token = _mfa_token(app, session)  # the token claims role "any": ignored
    assert (await client.get("/_test/admin", headers=bearer(token))).status_code == 403
    await _set_role(db, Role.SUPER_ADMIN)
    assert (await client.get("/_test/admin", headers=bearer(token))).status_code == 200


async def test_verified_user_guard(client: AsyncClient, db: AsyncSession) -> None:
    session = await register(client)
    response = await client.get("/_test/verified", headers=bearer(session["access_token"]))
    assert response.status_code == 403
    assert response.json()["code"] == "email_not_verified"
