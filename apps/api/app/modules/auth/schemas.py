from datetime import datetime
from typing import Annotated, Literal

from pydantic import BaseModel, ConfigDict, EmailStr, Field, StringConstraints

from app.core.security.passwords import MAX_PASSWORD_LENGTH, MIN_PASSWORD_LENGTH
from app.modules.auth.models import ClientKind
from app.modules.users.schemas import DisplayName, Handle, Locale, Me

Password = Annotated[
    str,
    Field(
        min_length=MIN_PASSWORD_LENGTH,
        max_length=MAX_PASSWORD_LENGTH,
        description=(
            f"At least {MIN_PASSWORD_LENGTH} characters; must not appear in known breaches."
        ),
    ),
]
OpaqueToken = Annotated[str, StringConstraints(min_length=20, max_length=200)]


class _Input(BaseModel):
    model_config = ConfigDict(extra="forbid", frozen=True)


class RegisterRequest(_Input):
    email: EmailStr
    password: Password
    display_name: DisplayName
    handle: Handle | None = Field(default=None, description="Generated from the name if omitted.")
    locale: Locale = "he"
    client: ClientKind = ClientKind.WEB


class LoginRequest(_Input):
    email: EmailStr
    password: Annotated[str, Field(min_length=1, max_length=MAX_PASSWORD_LENGTH)]
    client: ClientKind = ClientKind.WEB


class OAuthLoginRequest(_Input):
    id_token: Annotated[str, StringConstraints(min_length=20, max_length=8192)]
    nonce: Annotated[str, StringConstraints(max_length=256)] | None = None
    display_name: DisplayName | None = Field(
        default=None, description="Apple only sends the name on first sign-in; pass it here."
    )
    locale: Locale = "he"
    client: ClientKind = ClientKind.WEB


class RefreshRequest(_Input):
    refresh_token: OpaqueToken


class LogoutRequest(_Input):
    refresh_token: OpaqueToken


class VerifyEmailRequest(_Input):
    token: OpaqueToken


class ForgotPasswordRequest(_Input):
    email: EmailStr


class ResetPasswordRequest(_Input):
    token: OpaqueToken
    password: Password


class ChangePasswordRequest(_Input):
    current_password: Annotated[str, Field(min_length=1, max_length=MAX_PASSWORD_LENGTH)]
    new_password: Password


class TokenPair(BaseModel):
    model_config = ConfigDict(frozen=True)

    token_type: Literal["bearer"] = "bearer"  # noqa: S105 - OAuth token type, not a secret
    access_token: str
    expires_in: int = Field(description="Access token lifetime in seconds.")
    refresh_token: str = Field(description="Single-use: each refresh returns a new one.")
    refresh_expires_at: datetime


class AuthResult(TokenPair):
    user: Me
    is_new_user: bool = False


class Accepted(BaseModel):
    model_config = ConfigDict(frozen=True)

    status: Literal["accepted"] = "accepted"
