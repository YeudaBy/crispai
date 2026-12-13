"""Email delivery behind a small interface (SMTP in all environments; Mailpit locally)."""

import asyncio
import smtplib
from dataclasses import dataclass, field
from email.message import EmailMessage
from email.utils import formatdate, make_msgid, parseaddr
from typing import Protocol

from app.core.config import Settings


@dataclass(frozen=True, slots=True)
class OutgoingEmail:
    to: str
    subject: str
    text: str
    html: str
    # Extra headers, e.g. List-Unsubscribe on notification emails.
    headers: dict[str, str] = field(default_factory=dict)


class EmailSender(Protocol):
    async def send(self, email: OutgoingEmail) -> None: ...


class SmtpEmailSender:
    def __init__(self, settings: Settings) -> None:
        self._settings = settings

    def _send_sync(self, email: OutgoingEmail) -> None:
        message = EmailMessage()
        message["From"] = self._settings.email_from
        message["To"] = email.to
        message["Subject"] = email.subject
        # Spam filters score mail without these; most SMTP relays don't add them for us.
        message["Date"] = formatdate(localtime=False, usegmt=True)
        domain = parseaddr(self._settings.email_from)[1].rpartition("@")[2] or None
        message["Message-ID"] = make_msgid(domain=domain)
        for name, value in email.headers.items():
            message[name] = value
        message.set_content(email.text)
        message.add_alternative(email.html, subtype="html")
        with smtplib.SMTP(self._settings.smtp_host, self._settings.smtp_port, timeout=10) as smtp:
            if self._settings.smtp_starttls:
                smtp.starttls()
            if self._settings.smtp_username and self._settings.smtp_password:
                smtp.login(
                    self._settings.smtp_username, self._settings.smtp_password.get_secret_value()
                )
            smtp.send_message(message)

    async def send(self, email: OutgoingEmail) -> None:
        await asyncio.to_thread(self._send_sync, email)


@dataclass
class MemoryEmailSender:
    """Collects emails in memory (tests)."""

    outbox: list[OutgoingEmail] = field(default_factory=list)

    async def send(self, email: OutgoingEmail) -> None:
        self.outbox.append(email)
