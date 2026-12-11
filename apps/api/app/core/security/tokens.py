"""Access tokens (EdDSA-signed JWT) and opaque secrets (refresh / email tokens)."""

import hashlib
import secrets
import uuid
from dataclasses import dataclass
from datetime import datetime, timedelta
from functools import cached_property
from typing import Any

import jwt
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey, Ed25519PublicKey

from app.core.clock import now
from app.core.config import Environment, Settings
from app.core.logging import get_logger

ALGORITHM = "EdDSA"

log = get_logger(__name__)


# ── Opaque secrets ─────────────────────────────────────────────────────────


def new_opaque_token() -> str:
    """256 bits of randomness, URL-safe. Only its hash is ever stored."""
    return secrets.token_urlsafe(32)


def hash_opaque_token(token: str) -> bytes:
    return hashlib.sha256(token.encode()).digest()


# ── JWT ────────────────────────────────────────────────────────────────────


@dataclass(frozen=True, slots=True)
class AccessClaims:
    user_id: uuid.UUID
    role: str
    session_id: uuid.UUID
    amr: tuple[str, ...]
    expires_at: datetime


class InvalidTokenError(Exception):
    pass


def _key_id(public_key: Ed25519PublicKey) -> str:
    raw = public_key.public_bytes(serialization.Encoding.Raw, serialization.PublicFormat.Raw)
    return hashlib.sha256(raw).hexdigest()[:16]


class TokenSigner:
    """Signs with the current private key; verifies with it and any previous public keys."""

    def __init__(self, settings: Settings) -> None:
        self._settings = settings
        self._private_key = self._load_private_key(settings)
        self._verify_keys: dict[str, Ed25519PublicKey] = {}
        current = self._private_key.public_key()
        self._kid = _key_id(current)
        self._verify_keys[self._kid] = current
        for path in settings.jwt_previous_public_key_paths:
            key = serialization.load_pem_public_key(path.read_bytes())
            if not isinstance(key, Ed25519PublicKey):
                raise ValueError(f"{path} is not an Ed25519 public key")
            self._verify_keys[_key_id(key)] = key

    @staticmethod
    def _load_private_key(settings: Settings) -> Ed25519PrivateKey:
        pem: bytes | None = None
        if settings.jwt_private_key is not None:
            pem = settings.jwt_private_key.get_secret_value().encode()
        elif settings.jwt_private_key_path is not None and settings.jwt_private_key_path.exists():
            pem = settings.jwt_private_key_path.read_bytes()
        if pem is None:
            if settings.app_env in (Environment.STAGING, Environment.PRODUCTION):
                raise RuntimeError("JWT signing key is not configured")
            log.warning("jwt_ephemeral_key", detail="no key configured; tokens die on restart")
            return Ed25519PrivateKey.generate()
        key = serialization.load_pem_private_key(pem, password=None)
        if not isinstance(key, Ed25519PrivateKey):
            raise ValueError("JWT private key must be Ed25519")
        return key

    @property
    def signing_key(self) -> Ed25519PrivateKey:
        return self._private_key

    @cached_property
    def kid(self) -> str:
        return self._kid

    def issue_access_token(
        self, *, user_id: uuid.UUID, role: str, session_id: uuid.UUID, amr: tuple[str, ...]
    ) -> tuple[str, datetime]:
        issued = now()
        expires = issued + timedelta(seconds=self._settings.jwt_access_ttl_seconds)
        payload: dict[str, Any] = {
            "iss": self._settings.jwt_issuer,
            "aud": self._settings.jwt_audience,
            "sub": str(user_id),
            "role": role,
            "sid": str(session_id),
            "amr": list(amr),
            "iat": int(issued.timestamp()),
            "exp": int(expires.timestamp()),
        }
        token = jwt.encode(
            payload, self._private_key, algorithm=ALGORITHM, headers={"kid": self._kid}
        )
        return token, expires

    def verify_access_token(self, token: str) -> AccessClaims:
        try:
            header = jwt.get_unverified_header(token)
            key = self._verify_keys.get(str(header.get("kid")))
            if key is None:
                raise InvalidTokenError("unknown key id")
            payload = jwt.decode(
                token,
                key,
                algorithms=[ALGORITHM],
                audience=self._settings.jwt_audience,
                issuer=self._settings.jwt_issuer,
                options={"require": ["exp", "iat", "sub", "sid", "aud", "iss"]},
            )
            return AccessClaims(
                user_id=uuid.UUID(payload["sub"]),
                role=str(payload.get("role", "member")),
                session_id=uuid.UUID(payload["sid"]),
                amr=tuple(payload.get("amr", ())),
                expires_at=datetime.fromtimestamp(payload["exp"], tz=now().tzinfo),
            )
        except (jwt.PyJWTError, ValueError, KeyError) as exc:
            raise InvalidTokenError(str(exc)) from exc
