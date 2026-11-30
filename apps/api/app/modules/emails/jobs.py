from typing import Any

from app.modules.emails.templates import render
from app.modules.jobs.outbox import JobContext, job

SEND_EMAIL = "email.send"


@job(SEND_EMAIL)
async def send_email(ctx: JobContext, payload: dict[str, Any]) -> None:
    email = render(
        payload["template"], payload.get("locale", "en"), to=payload["to"], params=payload["params"]
    )
    await ctx.email_sender.send(email)
