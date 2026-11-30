import re
from typing import Any

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.emails.sender import MemoryEmailSender

DEFAULT_PASSWORD = "correct horse battery staple"


async def register(
    client: AsyncClient,
    *,
    email: str = "dana@example.com",
    password: str = DEFAULT_PASSWORD,
    display_name: str = "Dana Levi",
    **extra: Any,
) -> dict[str, Any]:
    response = await client.post(
        "/v1/auth/register",
        json={"email": email, "password": password, "display_name": display_name, **extra},
    )
    assert response.status_code == 201, response.text
    body: dict[str, Any] = response.json()
    return body


def bearer(token: str) -> dict[str, str]:
    return {"Authorization": f"Bearer {token}"}


def token_from_last_email(sender: MemoryEmailSender) -> str:
    assert sender.outbox, "no email was sent"
    match = re.search(r"token=([\w-]+)", sender.outbox[-1].text)
    assert match, sender.outbox[-1].text
    return match.group(1)


async def verified_session(client: AsyncClient, db: AsyncSession, **kwargs: Any) -> dict[str, Any]:
    """Register and mark the email verified (as if the link was clicked)."""
    from sqlalchemy import update

    from app.core.clock import now
    from app.modules.users.models import User

    session = await register(client, **kwargs)
    await db.execute(
        update(User).where(User.id == session["user"]["id"]).values(email_verified_at=now())
    )
    await db.flush()
    return session
