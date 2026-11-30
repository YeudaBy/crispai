"""Transactional email templates (en + he). Kept in code: few, short, and reviewed."""

from html import escape

from app.modules.emails.sender import OutgoingEmail

_TEMPLATES: dict[str, dict[str, tuple[str, str]]] = {
    "verify_email": {
        "en": (
            "Confirm your email for CrispAI",
            "Hi {name},\n\nConfirm your email address to start publishing recipes:\n{link}\n\n"
            "This link expires in 24 hours. If you didn't sign up, ignore this email.",
        ),
        "he": (
            "אימות כתובת האימייל שלך ב-CrispAI",
            "היי {name},\n\nכדי להתחיל לפרסם מתכונים, אשרו את כתובת האימייל:\n{link}\n\n"
            "הקישור בתוקף ל-24 שעות. אם לא נרשמתם, אפשר להתעלם מהודעה זו.",
        ),
    },
    "reset_password": {
        "en": (
            "Reset your CrispAI password",
            "Hi {name},\n\nUse this link to choose a new password:\n{link}\n\n"
            "This link expires in 1 hour. If you didn't ask for this, ignore this email; "
            "your password won't change.",
        ),
        "he": (
            "איפוס הסיסמה שלך ב-CrispAI",
            "היי {name},\n\nלבחירת סיסמה חדשה:\n{link}\n\n"
            "הקישור בתוקף לשעה. אם לא ביקשתם איפוס, אפשר להתעלם מהודעה זו.",
        ),
    },
}


def render(template: str, locale: str, *, to: str, params: dict[str, str]) -> OutgoingEmail:
    variants = _TEMPLATES[template]
    subject, body = variants.get(locale) or variants["en"]
    text = body.format(**params)
    direction = "rtl" if locale == "he" else "ltr"
    html_params = {k: escape(v) for k, v in params.items()}
    html_body = escape(body).replace("{link}", '<a href="{link}">{link}</a>')
    html = (
        f'<div dir="{direction}" style="font-family:sans-serif;line-height:1.5">'
        + html_body.format(**html_params).replace("\n", "<br>")
        + "</div>"
    )
    return OutgoingEmail(to=to, subject=subject, text=text, html=html)
