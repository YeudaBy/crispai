import re
from typing import Any

from httpx import AsyncClient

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
