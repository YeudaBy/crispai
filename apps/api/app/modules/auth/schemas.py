from datetime import datetime
from typing import Annotated, Literal

from pydantic import BaseModel, ConfigDict, EmailStr, Field, StringConstraints, model_validator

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
    login: (
        Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=320)]
        | None
    ) = Field(
        default=None,
        description="Email address or username (the handle, with or without a leading @).",
        examples=["yeuda_cooks"],
    )
    email: EmailStr | None = Field(
        default=None, description="Deprecated: send `login` instead. Kept for older apps."
    )
    password: Annotated[str, Field(min_length=1, max_length=MAX_PASSWORD_LENGTH)]
    client: ClientKind = ClientKind.WEB

    @model_validator(mode="after")
    def _one_identifier(self) -> "LoginRequest":
        if self.login is None and self.email is None:
            raise ValueError("Send `login` (email or username).")
        return self

    @property
    def identifier(self) -> str:
        """What the person typed to sign in: `login`, or the older `email` field."""
        return self.login if self.login is not None else str(self.email)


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


# ── Two-step sign-in ───────────────────────────────────────────────────────


class MfaCode(_Input):
    code: Annotated[str, StringConstraints(strip_whitespace=True, min_length=6, max_length=12)] = (
        Field(description="The 6-digit code from the authenticator app.", examples=["492039"])
    )


class MfaStatus(BaseModel):
    model_config = ConfigDict(frozen=True)

    enrolled: bool = Field(description="An authenticator app is set up for this account.")
    required: bool = Field(description="This account must use two-step sign-in for staff tools.")
    verified: bool = Field(description="This session passed the second step.")


class TotpSetup(BaseModel):
    model_config = ConfigDict(frozen=True)

    secret: str = Field(description="Base32 key to type into the app. Shown only now.")
    otpauth_uri: str = Field(description="otpauth:// link for a QR code or a tap on the phone.")
