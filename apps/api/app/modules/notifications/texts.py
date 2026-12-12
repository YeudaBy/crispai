"""What a notification says outside the app (push and email). Hebrew only, like the UI; the
wording matches the web app's notification list (apps/web/messages/he.json)."""

from dataclasses import dataclass
from typing import Any

from app.modules.social.models import NotificationType


@dataclass(frozen=True, slots=True)
class Message:
    title: str
    body: str
    path: str  # path on the web app, e.g. /r/<id>
    tag: str  # pushes with the same tag replace each other

    def as_payload(self) -> dict[str, str]:
        return {"title": self.title, "body": self.body, "path": self.path, "tag": self.tag}

    @classmethod
    def from_payload(cls, data: dict[str, Any]) -> "Message":
        return cls(
            title=str(data["title"]),
            body=str(data["body"]),
            path=str(data["path"]),
            tag=str(data["tag"]),
        )


_LINES: dict[NotificationType, str] = {
    NotificationType.FOLLOW: "{name} התחיל/ה לעקוב אחריך",
    NotificationType.LIKE: '{name} אהב/ה את "{title}"',
    NotificationType.COMMENT: '{name} הגיב/ה על "{title}"',
    NotificationType.REPLY: '{name} ענה/תה לתגובה שלך ב"{title}"',
    NotificationType.FORK: '{name} יצר/ה גרסה של "{title}"',
    NotificationType.COOKED: '{name} בישל/ה את "{title}"',
    NotificationType.MENTION: "{name} הזכיר/ה אותך",
}

_TITLES: dict[NotificationType, str] = {
    NotificationType.FOLLOW: "עוקב חדש",
    NotificationType.LIKE: "לייק חדש",
    NotificationType.COMMENT: "תגובה חדשה",
    NotificationType.REPLY: "תשובה לתגובה שלך",
    NotificationType.FORK: "גרסה חדשה למתכון שלך",
    NotificationType.COOKED: "בישלו את המתכון שלך",
    NotificationType.MENTION: "אזכור",
}


def _clip(value: str, limit: int) -> str:
    value = " ".join(value.split())
    return value if len(value) <= limit else value[: limit - 1].rstrip() + "…"


def for_notification(
    type_: NotificationType,
    *,
    actor_name: str | None,
    actor_handle: str | None,
    entity_type: str | None,
    entity_id: str | None,
    data: dict[str, Any],
) -> Message:
    name = actor_name or "מישהו"
    title = str(data.get("recipe_title") or "")
    body = _LINES.get(type_, "הודעה חדשה ב-CrispAI").format(name=name, title=_clip(title, 60))
    excerpt = data.get("comment_excerpt")
    if (
        isinstance(excerpt, str)
        and excerpt
        and type_
        in (
            NotificationType.COMMENT,
            NotificationType.REPLY,
        )
    ):
        body = f"{body}: “{_clip(excerpt, 100)}”"
    recipe_id = data.get("recipe_id")
    if type_ is NotificationType.FORK and entity_id:
        path = f"/r/{entity_id}"
    elif isinstance(recipe_id, str) and recipe_id:
        path = f"/r/{recipe_id}"
    elif actor_handle:
        path = f"/@{actor_handle}"
    else:
        path = "/notifications"
    tag = f"{type_.value}:{recipe_id or entity_id or actor_handle or ''}"
    return Message(title=_TITLES.get(type_, "CrispAI"), body=body, path=path, tag=tag[:64])


def for_announcement(*, title: str, body: str, url: str | None, announcement_id: str) -> Message:
    return Message(
        title=_clip(title, 80),
        body=_clip(body, 240),
        path=url or "/notifications",
        tag=f"announcement:{announcement_id}"[:64],
    )


EMAIL_FOOTER = "קיבלת את המייל כי ביקשת התראות במייל מ-CrispAI. אפשר לשנות את זה בהגדרות."
EMAIL_UNSUBSCRIBE = "הפסקת המיילים האלה"
EMAIL_BUTTON = "פתיחה ב-CrispAI"
