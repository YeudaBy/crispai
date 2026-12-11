"""Encrypts small secrets at rest (staff authenticator secrets) with AES-256-GCM.

The key comes from MFA_ENCRYPTION_KEY (32 bytes, base64). Outside production, when it is not
set, a key is derived from the JWT signing key with HKDF, so local and staging setups work
without another secret. Set MFA_ENCRYPTION_KEY before rotating the JWT key, or staff have to
enroll their authenticator again.
"""

import base64
import os

from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
from cryptography.hazmat.primitives.kdf.hkdf import HKDF

from app.core.config import Settings

_VERSION = b"\x01"
_NONCE = 12


class SecretBox:
    def __init__(self, key: bytes) -> None:
        if len(key) != 32:
            raise ValueError("MFA_ENCRYPTION_KEY must be 32 bytes (base64-encoded)")
        self._aead = AESGCM(key)

    @classmethod
    def from_settings(cls, settings: Settings, signing_key: Ed25519PrivateKey) -> "SecretBox":
        if settings.mfa_encryption_key is not None:
            return cls(base64.b64decode(settings.mfa_encryption_key.get_secret_value()))
        if settings.is_production:
            raise RuntimeError("MFA_ENCRYPTION_KEY is not configured")
        raw = signing_key.private_bytes(
            serialization.Encoding.Raw,
            serialization.PrivateFormat.Raw,
            serialization.NoEncryption(),
        )
        derived = HKDF(
            algorithm=hashes.SHA256(), length=32, salt=None, info=b"crispai-mfa-secretbox-v1"
        ).derive(raw)
        return cls(derived)

    def seal(self, plaintext: bytes, *, context: bytes) -> bytes:
        nonce = os.urandom(_NONCE)
        return _VERSION + nonce + self._aead.encrypt(nonce, plaintext, context)

    def open(self, sealed: bytes, *, context: bytes) -> bytes:
        if not sealed.startswith(_VERSION):
            raise ValueError("unknown secret format")
        nonce = sealed[1 : 1 + _NONCE]
        return self._aead.decrypt(nonce, sealed[1 + _NONCE :], context)
