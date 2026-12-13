"""Web push (RFC 8030) with message encryption (RFC 8291, aes128gcm) and VAPID (RFC 8292).

Written against `cryptography` and `pyjwt`, which the API already uses, instead of adding a
web push library.
"""

import base64
import os
import struct
import time
from dataclasses import dataclass
from urllib.parse import urlsplit

import httpx
import jwt
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import ec
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
from cryptography.hazmat.primitives.kdf.hkdf import HKDF

# Push services of the browsers we support. The endpoint comes from the browser, so the server
# only ever posts to these hosts (no requests to arbitrary URLs).
ALLOWED_PUSH_HOSTS = (
    "fcm.googleapis.com",
    "updates.push.services.mozilla.com",
    "web.push.apple.com",
    ".push.apple.com",
    ".notify.windows.com",
)

_RECORD_SIZE = 4096


class WebPushGoneError(Exception):
    """The subscription no longer exists (404/410): forget it."""


def b64url_decode(value: str) -> bytes:
    return base64.urlsafe_b64decode(value + "=" * (-len(value) % 4))


def b64url_encode(value: bytes) -> str:
    return base64.urlsafe_b64encode(value).rstrip(b"=").decode()


def is_allowed_endpoint(endpoint: str) -> bool:
    parts = urlsplit(endpoint)
    if parts.scheme != "https" or not parts.hostname or parts.port not in (None, 443):
        return False
    host = parts.hostname.lower()
    return any(
        host.endswith(allowed) if allowed.startswith(".") else host == allowed
        for allowed in ALLOWED_PUSH_HOSTS
    )


def valid_client_keys(p256dh: str, auth: str) -> bool:
    try:
        public = b64url_decode(p256dh)
        secret = b64url_decode(auth)
        ec.EllipticCurvePublicKey.from_encoded_point(ec.SECP256R1(), public)
    except (ValueError, TypeError):
        return False
    return len(public) == 65 and len(secret) == 16


def _hkdf(salt: bytes, ikm: bytes, info: bytes, length: int) -> bytes:
    return HKDF(algorithm=hashes.SHA256(), length=length, salt=salt, info=info).derive(ikm)


def encrypt(payload: bytes, *, p256dh: str, auth: str) -> bytes:
    """Encrypt one push message for a browser subscription (RFC 8291 §3, single record)."""
    ua_public = b64url_decode(p256dh)
    auth_secret = b64url_decode(auth)
    ua_key = ec.EllipticCurvePublicKey.from_encoded_point(ec.SECP256R1(), ua_public)
    as_private = ec.generate_private_key(ec.SECP256R1())
    as_public = as_private.public_key().public_bytes(
        serialization.Encoding.X962, serialization.PublicFormat.UncompressedPoint
    )
    shared = as_private.exchange(ec.ECDH(), ua_key)
    ikm = _hkdf(auth_secret, shared, b"WebPush: info\x00" + ua_public + as_public, 32)
    salt = os.urandom(16)
    cek = _hkdf(salt, ikm, b"Content-Encoding: aes128gcm\x00", 16)
    nonce = _hkdf(salt, ikm, b"Content-Encoding: nonce\x00", 12)
    if len(payload) + 1 + 16 > _RECORD_SIZE:
        raise ValueError("push payload too large")
    ciphertext = AESGCM(cek).encrypt(nonce, payload + b"\x02", None)
    header = salt + struct.pack("!IB", _RECORD_SIZE, len(as_public)) + as_public
    return header + ciphertext


@dataclass(frozen=True, slots=True)
class VapidKey:
    private_key: ec.EllipticCurvePrivateKey
    public_key_b64: str  # what browsers pass as applicationServerKey

    @classmethod
    def from_private_b64(cls, value: str) -> "VapidKey":
        raw = b64url_decode(value.strip())
        if len(raw) != 32:
            raise ValueError("VAPID private key must be 32 bytes (base64url)")
        private = ec.derive_private_key(int.from_bytes(raw, "big"), ec.SECP256R1())
        public = private.public_key().public_bytes(
            serialization.Encoding.X962, serialization.PublicFormat.UncompressedPoint
        )
        return cls(private_key=private, public_key_b64=b64url_encode(public))

    @staticmethod
    def generate_private_b64() -> str:
        private = ec.generate_private_key(ec.SECP256R1())
        return b64url_encode(private.private_numbers().private_value.to_bytes(32, "big"))

    def authorization(self, endpoint: str, contact: str) -> str:
        parts = urlsplit(endpoint)
        claims = {
            "aud": f"{parts.scheme}://{parts.netloc}",
            "exp": int(time.time()) + 12 * 3600,
            "sub": f"mailto:{contact}",
        }
        token = jwt.encode(claims, self.private_key, algorithm="ES256")
        return f"vapid t={token}, k={self.public_key_b64}"


async def send(
    client: httpx.AsyncClient,
    *,
    vapid: VapidKey,
    contact: str,
    endpoint: str,
    p256dh: str,
    auth: str,
    payload: bytes,
    ttl_seconds: int = 24 * 3600,
    topic: str | None = None,
) -> None:
    if not is_allowed_endpoint(endpoint):
        raise WebPushGoneError("endpoint host is not an allowed push service")
    headers = {
        "Authorization": vapid.authorization(endpoint, contact),
        "Content-Encoding": "aes128gcm",
        "Content-Type": "application/octet-stream",
        "TTL": str(ttl_seconds),
        "Urgency": "normal",
    }
    if topic:
        headers["Topic"] = topic[:32]
    response = await client.post(
        endpoint, content=encrypt(payload, p256dh=p256dh, auth=auth), headers=headers
    )
    if response.status_code in (404, 410):
        raise WebPushGoneError(f"push service answered {response.status_code}")
    response.raise_for_status()
