import re

import pytest
from typer.testing import CliRunner

from app.cli import cli
from app.modules.emails.sender import OutgoingEmail, SmtpEmailSender
from app.modules.emails.templates import TEMPLATE_NAMES, render

LINK = "https://crispai.example/verify-email?token=abc-123"


@pytest.mark.parametrize("template", sorted(TEMPLATE_NAMES))
def test_hebrew_email_is_rtl_with_the_link_in_both_parts(template: str) -> None:
    email = render(template, "he", to="a@example.com", params={"name": "דנה", "link": LINK})
    assert 'dir="rtl"' in email.html
    assert 'lang="he"' in email.html
    assert "דנה" in email.text
    assert "דנה" in email.html
    assert LINK in email.text
    assert f'href="{LINK}"' in email.html
    # The raw link is shown left-to-right so it doesn't scramble inside Hebrew text.
    assert re.search(r'dir="ltr"><a href="' + re.escape(LINK), email.html)


def test_english_email_is_ltr() -> None:
    email = render(
        "reset_password", "en", to="a@example.com", params={"name": "Dana", "link": LINK}
    )
    assert 'dir="ltr"' in email.html
    assert 'dir="rtl"' not in email.html
    assert email.subject == "Reset your CrispAI password"


def test_unknown_locale_falls_back_to_hebrew() -> None:
    email = render("verify_email", "fr", to="a@example.com", params={"name": "x", "link": LINK})
    assert 'dir="rtl"' in email.html


def test_params_are_escaped_in_html() -> None:
    email = render(
        "verify_email",
        "he",
        to="a@example.com",
        params={"name": "<script>x</script>", "link": LINK + '&a="b"'},
    )
    assert "<script>" not in email.html
    assert "&lt;script&gt;" in email.html
    assert 'href="' + LINK + '&amp;a=&quot;b&quot;"' in email.html


def test_send_test_email_sends_one_hebrew_test(monkeypatch: pytest.MonkeyPatch) -> None:
    sent: list[OutgoingEmail] = []

    async def fake_send(self: SmtpEmailSender, email: OutgoingEmail) -> None:
        sent.append(email)

    monkeypatch.setattr(SmtpEmailSender, "send", fake_send)
    result = CliRunner().invoke(cli, ["send-test-email", "--to", "dana@example.com"])
    assert result.exit_code == 0, result.output
    assert [e.to for e in sent] == ["dana@example.com"]
    assert 'dir="rtl"' in sent[0].html
    assert "dana" in sent[0].text


def test_send_test_email_reports_smtp_errors(monkeypatch: pytest.MonkeyPatch) -> None:
    async def failing_send(self: SmtpEmailSender, email: OutgoingEmail) -> None:
        raise ConnectionRefusedError("no route")

    monkeypatch.setattr(SmtpEmailSender, "send", failing_send)
    result = CliRunner().invoke(cli, ["send-test-email", "--to", "dana@example.com"])
    assert result.exit_code == 1
    assert "ConnectionRefusedError" in result.output
