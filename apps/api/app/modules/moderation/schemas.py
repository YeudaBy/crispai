import uuid
from datetime import datetime
from enum import StrEnum
from typing import Annotated

from pydantic import BaseModel, ConfigDict, Field, StringConstraints

from app.modules.recipes.models import ModerationState
from app.modules.social.models import ReportReason, ReportStatus, ReportTarget
from app.modules.users.schemas import UserSummary

Note = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=1000)]


class _In(BaseModel):
    model_config = ConfigDict(extra="forbid")


class _Out(BaseModel):
    model_config = ConfigDict(frozen=True)


class ReportQueue(StrEnum):
    """Which reports to list. `active` is open and in-review reports, urgent ones first, then
    oldest first."""

    ACTIVE = "active"
    OPEN = "open"
    IN_REVIEW = "in_review"
    ACTIONED = "actioned"
    DISMISSED = "dismissed"


class ReportedContent(_Out):
    type: ReportTarget
    id: uuid.UUID
    available: bool = Field(description="False when the content or account was deleted.")
    title: str | None = Field(description="Recipe title, or the reported user's display name.")
    excerpt: str | None = Field(description="Comment text, post note or profile bio, shortened.")
    author: UserSummary | None = Field(description="Who wrote it (the user, for user reports).")
    recipe_id: uuid.UUID | None = Field(description="The recipe it belongs to, for links.")
    recipe_slug: str | None
    moderation_state: ModerationState | None = Field(
        description="Null for users, which are suspended rather than hidden."
    )


class AdminReport(_Out):
    id: uuid.UUID
    target: ReportedContent
    reason: ReportReason
    details: str | None
    urgent: bool = Field(description="The reporter marked it urgent. Listed first.")
    status: ReportStatus
    reporter: UserSummary | None
    assignee: UserSummary | None
    resolution_note: str | None
    resolved_at: datetime | None
    created_at: datetime
    open_reports_on_target: int = Field(
        description="Open or in-review reports on the same content, this one included."
    )


class AdminReportPage(_Out):
    items: list[AdminReport]
    total: int
    page: int
    page_size: int


class ResolveAction(StrEnum):
    HIDE = "hide"
    NONE = "none"


class ResolveReportIn(_In):
    action: ResolveAction = Field(
        description="`hide` hides the content from everyone but its author and staff. "
        "Users cannot be hidden."
    )
    note: Note = Field(description="Why. Kept with the report and in the audit log.")


class DismissReportIn(_In):
    note: Note | None = None


class RestoreIn(_In):
    target_type: ReportTarget
    target_id: uuid.UUID
    reason: Note
