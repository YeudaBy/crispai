import uuid
from datetime import datetime
from enum import StrEnum
from typing import Annotated

from pydantic import AnyHttpUrl, BaseModel, ConfigDict, Field, StringConstraints, field_validator

from app.modules.creators.models import VerificationStatus
from app.modules.users.models import VerificationKind
from app.modules.users.schemas import UserSummary

Note = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=1000)]


class _In(BaseModel):
    model_config = ConfigDict(extra="forbid")


class _Out(BaseModel):
    model_config = ConfigDict(frozen=True)


class EligibilityCheck(StrEnum):
    EMAIL_VERIFIED = "email_verified"
    MFA_ENABLED = "mfa_enabled"
    PROFILE_COMPLETE = "profile_complete"  # a photo and a bio
    MIN_RECIPES = "min_recipes"
    ACCOUNT_AGE = "account_age"


class EligibilityItem(_Out):
    check: EligibilityCheck
    met: bool
    required: int | None = Field(
        default=None, description="For counts: the number needed (recipes, days)."
    )
    current: int | None = Field(default=None, description="For counts: where the account is now.")


class VerificationRequestIn(_In):
    kind: VerificationKind = Field(
        description="`chef` for professional work (restaurant, cooking school, a published book "
        "or press); `creator` for a cook with an audience on another network."
    )
    links: Annotated[list[AnyHttpUrl], Field(min_length=1, max_length=5)] = Field(
        description="Public pages that show who you are. For `creator`, include the social "
        "profile whose bio will carry `proof_code`."
    )
    statement: Annotated[str, StringConstraints(strip_whitespace=True, max_length=1000)] | None = (
        Field(default=None, description="Anything staff should know.")
    )

    @field_validator("links")
    @classmethod
    def _unique(cls, value: list[AnyHttpUrl]) -> list[AnyHttpUrl]:
        if len({str(v) for v in value}) != len(value):
            raise ValueError("links must be unique")
        return value


class VerificationRequest(_Out):
    id: uuid.UUID
    kind: VerificationKind
    status: VerificationStatus
    links: list[str]
    statement: str | None
    proof_code: str = Field(
        description="Put this in the bio of one of the linked social accounts until staff decide. "
        "It proves the account is yours."
    )
    review_note: str | None = Field(description="Staff's reason, after a decision.")
    decided_at: datetime | None
    created_at: datetime


class MyVerification(_Out):
    kind: VerificationKind | None = Field(description="The badge you carry now, if any.")
    eligible: bool = Field(description="True when every check is met, so you can ask.")
    checks: list[EligibilityItem]
    request: VerificationRequest | None = Field(
        description="Your latest request, whatever its status."
    )


class AdminVerificationQueue(StrEnum):
    PENDING = "pending"
    APPROVED = "approved"
    REJECTED = "rejected"
    WITHDRAWN = "withdrawn"
    REVOKED = "revoked"


class AdminVerification(VerificationRequest):
    user: UserSummary
    reviewer: UserSummary | None
    account_created_at: datetime
    recipe_count: int
    follower_count: int
    mfa_enabled: bool


class AdminVerificationPage(_Out):
    items: list[AdminVerification]
    total: int
    page: int
    page_size: int


class ApproveVerificationIn(_In):
    kind: VerificationKind | None = Field(
        default=None, description="The badge to give; defaults to the kind asked for."
    )
    note: Note | None = None


class RejectVerificationIn(_In):
    note: Note = Field(description="Why. The user sees it.")


class RevokeVerificationIn(_In):
    note: Note = Field(description="Why. The user sees it.")
