import pytest
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.modules.auth.review_account import ensure_review_account
from app.modules.users.models import Role
from tests.helpers import DEFAULT_PASSWORD, bearer, register

EMAIL = "review@example.com"


async def login(client: AsyncClient, password: str) -> dict[str, str]:
    response = await client.post("/v1/auth/login", json={"email": EMAIL, "password": password})
    assert response.status_code == 200, response.text
    body: dict[str, str] = response.json()
    return body


async def test_creates_a_verified_member_that_can_sign_in(
    client: AsyncClient, test_sessionmaker: async_sessionmaker[AsyncSession]
) -> None:
    result = await ensure_review_account(test_sessionmaker, email=EMAIL)
    assert result.created
    assert result.password is not None
    assert len(result.password) >= 20

    session = await login(client, result.password)
    me = (await client.get("/v1/me", headers=bearer(session["access_token"]))).json()
    assert me["email_verified"] is True
    assert me["handle"] == "store_reviewer"
    assert me["role"] == Role.MEMBER


async def test_rerun_keeps_the_password(
    client: AsyncClient, test_sessionmaker: async_sessionmaker[AsyncSession]
) -> None:
    first = await ensure_review_account(test_sessionmaker, email=EMAIL)
    again = await ensure_review_account(test_sessionmaker, email=EMAIL.upper())
    assert not again.created
    assert again.password is None
    assert first.password is not None
    await login(client, first.password)


async def test_reset_password_signs_out_old_sessions(
    client: AsyncClient, test_sessionmaker: async_sessionmaker[AsyncSession]
) -> None:
    first = await ensure_review_account(test_sessionmaker, email=EMAIL)
    assert first.password is not None
    old = await login(client, first.password)

    reset = await ensure_review_account(test_sessionmaker, email=EMAIL, reset_password=True)
    assert reset.password is not None
    assert reset.password != first.password

    refresh = await client.post("/v1/auth/refresh", json={"refresh_token": old["refresh_token"]})
    assert refresh.status_code == 401
    bad = await client.post("/v1/auth/login", json={"email": EMAIL, "password": first.password})
    assert bad.status_code == 401
    await login(client, reset.password)


async def test_refuses_to_take_over_a_real_account(
    client: AsyncClient, test_sessionmaker: async_sessionmaker[AsyncSession]
) -> None:
    await register(client, handle="dana_levi")
    with pytest.raises(ValueError, match="separate address"):
        await ensure_review_account(
            test_sessionmaker, email="dana@example.com", reset_password=True
        )
    with pytest.raises(ValueError, match="already used"):
        await ensure_review_account(test_sessionmaker, email=EMAIL, handle="dana_levi")
    still_works = await client.post(
        "/v1/auth/login",
        json={"email": "dana@example.com", "password": DEFAULT_PASSWORD},
    )
    assert still_works.status_code == 200


@pytest.mark.parametrize(
    ("email", "handle", "message"),
    [("not-an-email", "store_reviewer", "valid email"), (EMAIL, "Bad Handle", "handle must")],
)
async def test_rejects_bad_input(
    test_sessionmaker: async_sessionmaker[AsyncSession], email: str, handle: str, message: str
) -> None:
    with pytest.raises(ValueError, match=message):
        await ensure_review_account(test_sessionmaker, email=email, handle=handle)
