"""Application settings, loaded from environment variables (12-factor).

Every setting must also be listed in the repository's `.env.example`.
"""

from enum import StrEnum
from functools import lru_cache
from pathlib import Path
from typing import Annotated

from pydantic import Field, PostgresDsn, RedisDsn, SecretStr, field_validator
from pydantic_settings import BaseSettings, NoDecode, SettingsConfigDict


class Environment(StrEnum):
    LOCAL = "local"
    TEST = "test"
    STAGING = "staging"
    PRODUCTION = "production"


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=(".env", "../../.env"),
        env_file_encoding="utf-8",
        extra="ignore",
        frozen=True,
    )

    app_env: Environment = Environment.LOCAL
    log_level: str = "INFO"
    api_base_url: str = "http://localhost:8000"

    database_url: PostgresDsn = PostgresDsn(
        "postgresql+asyncpg://crispai:crispai@localhost:5432/crispai"
    )
    database_pool_size: int = Field(default=10, ge=1, le=100)
    database_echo: bool = False

    redis_url: RedisDsn = RedisDsn("redis://localhost:6379/0")
    # Anonymous recipe pages and public lists are kept in Valkey for this many seconds, so
    # repeat visits skip the database. 0 turns the cache off.
    response_cache_seconds: int = Field(default=60, ge=0, le=3600)

    web_base_url: str = "http://localhost:3000"

    # ── Media storage ──
    storage_backend: str = Field(default="local", pattern="^(local|s3)$")
    storage_local_path: Path = Path(".data/media")
    # Secret for signing local upload URLs (local backend only).
    storage_local_signing_key: SecretStr = SecretStr("local-dev-only-signing-key")
    s3_bucket: str | None = None
    s3_region: str | None = None
    s3_endpoint_url: str | None = None  # e.g. Cloudflare R2
    # Optional explicit keys. Left unset, boto3 falls back to its usual chain (AWS_* env vars,
    # instance role). Keep real values in .env.prod on the server only.
    s3_access_key_id: SecretStr | None = None
    s3_secret_access_key: SecretStr | None = None
    media_public_base_url: str = "http://localhost:8000/media"
    media_max_upload_bytes: int = Field(default=15 * 1024 * 1024, ge=1024)
    media_max_video_bytes: int = Field(default=100 * 1024 * 1024, ge=1024)
    media_upload_url_ttl_seconds: int = Field(default=900, ge=60, le=3600)
    cors_origins: Annotated[list[str], NoDecode] = Field(
        default_factory=lambda: ["http://localhost:3000", "http://localhost:3001"]
    )
    max_request_body_bytes: int = Field(default=1_048_576, ge=1024)

    # ── Auth ──
    jwt_private_key: SecretStr | None = None  # PEM (Ed25519); takes precedence over the path
    jwt_private_key_path: Path | None = None
    # Extra PEM public keys still accepted during key rotation (comma-free list of paths).
    jwt_previous_public_key_paths: Annotated[list[Path], NoDecode] = Field(default_factory=list)
    jwt_issuer: str = "crispai"
    jwt_audience: str = "crispai-api"
    jwt_access_ttl_seconds: int = Field(default=900, ge=60, le=3600)
    refresh_ttl_days: int = Field(default=30, ge=1, le=365)
    admin_refresh_ttl_hours: int = Field(default=12, ge=1, le=72)
    email_verify_ttl_hours: int = Field(default=24, ge=1)
    password_reset_ttl_minutes: int = Field(default=60, ge=5)
    password_breach_check: bool = True
    staff_require_mfa: bool = True
    # What an account needs before it can ask for a verified badge.
    verification_min_recipes: int = Field(default=5, ge=0)
    verification_min_account_days: int = Field(default=30, ge=0)
    # Two-step sign-in is staff-only for now (auth/mfa.py), so this stays off until members can
    # turn it on; switching it on makes it one of the checks for a badge.
    verification_require_mfa: bool = False
    # AES-256 key (32 bytes, base64) for authenticator secrets at rest. Required in production;
    # elsewhere it falls back to a key derived from the JWT signing key.
    mfa_encryption_key: SecretStr | None = None
    mfa_issuer: str = "Crispi"
    # Temporary switch while no email provider is configured (PLAN D8). Keep True wherever
    # verification emails can be delivered.
    publish_requires_verified_email: bool = True
    google_oauth_client_ids: Annotated[list[str], NoDecode] = Field(default_factory=list)
    apple_oauth_client_ids: Annotated[list[str], NoDecode] = Field(default_factory=list)
    rate_limit_enabled: bool = True

    # ── Email ──
    smtp_host: str = "localhost"
    smtp_port: int = 1025
    smtp_username: str | None = None
    smtp_password: SecretStr | None = None
    smtp_starttls: bool = False
    email_from: str = "Crispi <no-reply@crispai.local>"

    # ── Push notifications ──
    # Both are optional: with a value missing, that kind of push stays off and the apps hide it.
    # Web push: the VAPID private key as base64url (32 raw bytes, the format `web-push
    # generate-vapid-keys` prints). Make one with `uv run python -m app.cli generate-vapid-key`.
    web_push_vapid_private_key: SecretStr | None = None
    # Android push: the Firebase service account key file's contents (JSON), from Firebase
    # console > Project settings > Service accounts > Generate new private key.
    fcm_service_account_json: SecretStr | None = None
    # Or the path to that key file. Used when FCM_SERVICE_ACCOUNT_JSON is empty; a missing or
    # empty file leaves Android push off.
    fcm_service_account_file: Path | None = None
    # Contact address sent to push services with each web push (RFC 8292). Defaults to the
    # address in EMAIL_FROM.
    push_contact_email: str | None = None

    @field_validator(
        "cors_origins",
        "google_oauth_client_ids",
        "apple_oauth_client_ids",
        "jwt_previous_public_key_paths",
        mode="before",
    )
    @classmethod
    def _split_csv(cls, value: object) -> object:
        if isinstance(value, str):
            return [origin.strip() for origin in value.split(",") if origin.strip()]
        return value

    @field_validator(
        "web_push_vapid_private_key",
        "fcm_service_account_json",
        "fcm_service_account_file",
        "push_contact_email",
        mode="before",
    )
    @classmethod
    def _blank_is_unset(cls, value: object) -> object:
        # Compose passes unset optional keys as empty strings.
        if isinstance(value, str) and not value.strip():
            return None
        return value

    @property
    def is_production(self) -> bool:
        return self.app_env is Environment.PRODUCTION

    @property
    def docs_enabled(self) -> bool:
        return not self.is_production


@lru_cache
def get_settings() -> Settings:
    return Settings()
