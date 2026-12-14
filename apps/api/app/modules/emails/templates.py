"""Transactional email templates (he + en). Kept in code: few, short, and reviewed.

Each email has a plain-text part and an HTML part. The HTML is table-based with inline
styles because mail clients (Gmail, Outlook) strip <style> blocks and most modern CSS.
Colors follow the web app's light theme (apps/web/src/app/globals.css).
"""

from dataclasses import dataclass
from html import escape

from app.modules.emails.sender import OutgoingEmail


@dataclass(frozen=True, slots=True)
class _Copy:
    subject: str
    heading: str
    intro: str  # may use {name}
    button: str
    fallback: str
    outro: str
    footer: str


_TEMPLATES: dict[str, dict[str, _Copy]] = {
    "verify_email": {
        "he": _Copy(
            subject="אימות כתובת המייל בקריספי",
            heading="אימות כתובת המייל",
            intro="היי {name}, לחצו על הכפתור כדי לאשר שזו הכתובת שלכם. "
            "אחרי זה תוכלו לפרסם מתכונים ולהגיב.",
            button="אישור הכתובת",
            fallback="הכפתור לא עובד? אפשר להעתיק את הקישור הזה לדפדפן:",
            outro="הקישור תקף ל-24 שעות. אם לא נרשמתם לקריספי, אפשר להתעלם מהמייל הזה.",
            footer="המייל נשלח אוטומטית מקריספי, ואין צורך להשיב עליו.",
        ),
        "en": _Copy(
            subject="Confirm your email for Crispi",
            heading="Confirm your email",
            intro="Hi {name}, tap the button to confirm this is your address. "
            "Then you can publish recipes and comment.",
            button="Confirm my email",
            fallback="Button not working? Copy this link into your browser:",
            outro="The link works for 24 hours. If you didn't sign up for Crispi, "
            "you can ignore this email.",
            footer="Sent automatically by Crispi. No need to reply.",
        ),
    },
    "reset_password": {
        "he": _Copy(
            subject="איפוס הסיסמה בקריספי",
            heading="בחירת סיסמה חדשה",
            intro="היי {name}, קיבלנו בקשה לאפס את הסיסמה של החשבון שלכם. "
            "לחצו על הכפתור כדי לבחור סיסמה חדשה.",
            button="בחירת סיסמה חדשה",
            fallback="הכפתור לא עובד? אפשר להעתיק את הקישור הזה לדפדפן:",
            outro="הקישור תקף לשעה. אם לא ביקשתם איפוס, אפשר להתעלם מהמייל, "
            "והסיסמה תישאר כמו שהיא.",
            footer="המייל נשלח אוטומטית מקריספי, ואין צורך להשיב עליו.",
        ),
        "en": _Copy(
            subject="Reset your Crispi password",
            heading="Choose a new password",
            intro="Hi {name}, we got a request to reset the password on your account. "
            "Tap the button to choose a new one.",
            button="Choose a new password",
            fallback="Button not working? Copy this link into your browser:",
            outro="The link works for 1 hour. If you didn't ask for this, ignore this email "
            "and your password stays the same.",
            footer="Sent automatically by Crispi. No need to reply.",
        ),
    },
    "test": {
        "he": _Copy(
            subject="מייל בדיקה מקריספי",
            heading="המייל עובד",
            intro="היי {name}, זה מייל בדיקה. אם הוא הגיע לתיבה הראשית, "
            "גם מיילי האימות והאיפוס יגיעו לשם.",
            button="מעבר לקריספי",
            fallback="הקישור לאתר:",
            outro="אין צורך לעשות דבר עם המייל הזה.",
            footer="המייל נשלח אוטומטית מקריספי, ואין צורך להשיב עליו.",
        ),
        "en": _Copy(
            subject="Crispi test email",
            heading="Email works",
            intro="Hi {name}, this is a test. If it reached your inbox, "
            "verification and reset emails will land there too.",
            button="Open Crispi",
            fallback="The site:",
            outro="There's nothing to do with this email.",
            footer="Sent automatically by Crispi. No need to reply.",
        ),
    },
    "urgent_report": {
        "he": _Copy(
            subject="דיווח דחוף בקריספי",
            heading="דיווח דחוף מחכה לבדיקה",
            intro="היי {name}, משתמש סימן דיווח כדחוף. הסיבה שבחר: {reason}. "
            "כדאי לבדוק אותו עכשיו בתור הדיווחים.",
            button="פתיחת תור הדיווחים",
            fallback="הכפתור לא עובד? אפשר להעתיק את הקישור הזה לדפדפן:",
            outro="נשלח מייל אחד לכל תוכן, גם אם עוד משתמשים יסמנו אותו כדחוף.",
            footer="המייל נשלח אוטומטית לצוות קריספי, ואין צורך להשיב עליו.",
        ),
        "en": _Copy(
            subject="Urgent report on Crispi",
            heading="An urgent report is waiting",
            intro="Hi {name}, someone marked a report as urgent. Their reason: {reason}. "
            "Please look at it in the report queue now.",
            button="Open the report queue",
            fallback="Button not working? Copy this link into your browser:",
            outro="You get one email per piece of content, even if more people mark it urgent.",
            footer="Sent automatically to the Crispi team. No need to reply.",
        ),
    },
}

TEMPLATE_NAMES = frozenset(_TEMPLATES)

# Report reasons as people read them, for the urgent report email.
_REASONS: dict[str, dict[str, str]] = {
    "he": {
        "spam": "ספאם",
        "abuse": "פגיעה או הטרדה",
        "copyright": "הפרת זכויות יוצרים",
        "dangerous": "תוכן מסוכן",
        "nsfw": "תוכן לא הולם",
        "other": "סיבה אחרת",
    },
    "en": {
        "spam": "spam",
        "abuse": "abuse or harassment",
        "copyright": "copyright",
        "dangerous": "dangerous content",
        "nsfw": "inappropriate content",
        "other": "something else",
    },
}

# Light theme of the web app.
_BG = "#f6f1e7"
_SURFACE = "#fffdf8"
_INK = "#1f1b16"
_INK_SOFT = "#4a4238"
_INK_MUTED = "#6a6157"
_LINE = "#e2d8c6"
_ACCENT = "#b5381f"
_FONT = "Heebo, 'Segoe UI', Arial, Helvetica, sans-serif"


def _text(copy: _Copy, intro: str, link: str, unsubscribe: tuple[str, str] | None = None) -> str:
    outro = f"{copy.outro}\n\n" if copy.outro else ""
    footer = copy.footer
    if unsubscribe is not None:
        footer = f"{footer}\n{unsubscribe[0]}: {unsubscribe[1]}"
    return f"{intro}\n\n{link}\n\n{outro}-- \n{footer}\n"


def _html(
    copy: _Copy,
    intro_text: str,
    link: str,
    *,
    lang: str,
    direction: str,
    unsubscribe: tuple[str, str] | None = None,
) -> str:
    align = "right" if direction == "rtl" else "left"
    intro = escape(intro_text).replace("\n", "<br>")
    unsubscribe_html = ""
    if unsubscribe is not None:
        unsubscribe_html = (
            f'<br><a href="{escape(unsubscribe[1], quote=True)}" '
            f'style="color:{_INK_MUTED};">{escape(unsubscribe[0])}</a>'
        )
    outro_html = (
        f'<p style="margin:0;font-size:14px;line-height:1.6;color:{_INK_SOFT};">'
        f"{escape(copy.outro)}</p>"
        if copy.outro
        else ""
    )
    href = escape(link, quote=True)
    shown_link = escape(link)
    return f"""<!DOCTYPE html>
<html lang="{lang}" dir="{direction}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="color-scheme" content="light">
<title>{escape(copy.subject)}</title>
</head>
<body style="margin:0;padding:0;background:{_BG};">
<div style="display:none;max-height:0;overflow:hidden;opacity:0;">{intro}</div>
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" \
style="background:{_BG};">
<tr><td align="center" style="padding:32px 16px;">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" \
dir="{direction}" style="max-width:520px;background:{_SURFACE};border:1px solid {_LINE};\
border-radius:16px;">
<tr><td dir="{direction}" style="padding:32px 28px;text-align:{align};font-family:{_FONT};\
color:{_INK};">
<p style="margin:0 0 24px;font-size:18px;font-weight:700;color:{_ACCENT};" dir="ltr">Crispi</p>
<h1 style="margin:0 0 12px;font-size:22px;line-height:1.3;font-weight:700;color:{_INK};">\
{escape(copy.heading)}</h1>
<p style="margin:0 0 24px;font-size:16px;line-height:1.6;color:{_INK_SOFT};">{intro}</p>
<table role="presentation" cellpadding="0" cellspacing="0" border="0"><tr>
<td style="border-radius:999px;background:{_ACCENT};">
<a href="{href}" style="display:inline-block;padding:12px 28px;font-family:{_FONT};\
font-size:16px;font-weight:700;color:#ffffff;text-decoration:none;border-radius:999px;">\
{escape(copy.button)}</a>
</td></tr></table>
<p style="margin:28px 0 6px;font-size:13px;line-height:1.5;color:{_INK_MUTED};">\
{escape(copy.fallback)}</p>
<p style="margin:0 0 24px;font-size:13px;line-height:1.5;word-break:break-all;" dir="ltr">\
<a href="{href}" style="color:{_ACCENT};">{shown_link}</a></p>
{outro_html}
</td></tr>
</table>
<p dir="{direction}" style="margin:16px 0 0;max-width:520px;font-family:{_FONT};font-size:12px;\
line-height:1.5;color:{_INK_MUTED};text-align:center;">{escape(copy.footer)}{unsubscribe_html}</p>
</td></tr>
</table>
</body>
</html>
"""


def render(template: str, locale: str, *, to: str, params: dict[str, str]) -> OutgoingEmail:
    variants = _TEMPLATES[template]
    lang = locale if locale in variants else "he"  # the UI is Hebrew-only
    copy = variants[lang]
    name, link = params["name"], params["link"]
    direction = "rtl" if lang == "he" else "ltr"
    reason = params.get("reason", "")
    intro = copy.intro.format(name=name, reason=_REASONS[lang].get(reason, reason))
    return OutgoingEmail(
        to=to,
        subject=copy.subject,
        text=_text(copy, intro, link),
        html=_html(copy, intro, link, lang=lang, direction=direction),
    )


def render_notice(
    *,
    to: str,
    subject: str,
    heading: str,
    body: str,
    button: str,
    link: str,
    footer: str,
    unsubscribe_label: str,
    unsubscribe_link: str,
    one_click_unsubscribe_url: str,
) -> OutgoingEmail:
    """A notification or announcement email (Hebrew, RTL) with a one-click unsubscribe."""
    copy = _Copy(
        subject=subject,
        heading=heading,
        intro=body,
        button=button,
        fallback="הכפתור לא עובד? אפשר להעתיק את הקישור הזה לדפדפן:",
        outro="",
        footer=footer,
    )
    unsubscribe = (unsubscribe_label, unsubscribe_link)
    return OutgoingEmail(
        to=to,
        subject=subject,
        text=_text(copy, body, link, unsubscribe),
        html=_html(copy, body, link, lang="he", direction="rtl", unsubscribe=unsubscribe),
        headers={
            # RFC 8058: mail apps show an unsubscribe button that POSTs here.
            "List-Unsubscribe": f"<{one_click_unsubscribe_url}>",
            "List-Unsubscribe-Post": "List-Unsubscribe=One-Click",
        },
    )
