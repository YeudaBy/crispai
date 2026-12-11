"""Time-based one-time passwords (RFC 6238, SHA-1, 6 digits, 30 s), as authenticator apps use.

Standard library only. Secrets are 160 random bits, shown to the user in base32.
"""

import base64
import hashlib
import hmac
import secrets
import struct
import time
from urllib.parse import quote, urlencode

DIGITS = 6
PERIOD = 30
# Accept the previous and next step too, for phone clocks that drift a little.
DRIFT_STEPS = 1


def new_secret() -> bytes:
    return secrets.token_bytes(20)


def to_base32(secret: bytes) -> str:
    return base64.b32encode(secret).decode().rstrip("=")


def current_step(at: float | None = None) -> int:
    return int((time.time() if at is None else at) // PERIOD)


def code_at(secret: bytes, step: int) -> str:
    digest = hmac.new(secret, struct.pack(">Q", step), hashlib.sha1).digest()
    offset = digest[-1] & 0x0F
    value = struct.unpack(">I", digest[offset : offset + 4])[0] & 0x7FFFFFFF
    return str(value % 10**DIGITS).zfill(DIGITS)


def matching_step(secret: bytes, code: str, *, at: float | None = None) -> int | None:
    """The time step whose code equals `code`, within the allowed drift, or None."""
    code = "".join(code.split())
    if len(code) != DIGITS or not code.isdigit():
        return None
    now_step = current_step(at)
    found: int | None = None
    for step in range(now_step - DRIFT_STEPS, now_step + DRIFT_STEPS + 1):
        # Compare every candidate so timing does not reveal which one matched.
        if hmac.compare_digest(code_at(secret, step), code):
            found = step
    return found


def provisioning_uri(secret: bytes, *, account: str, issuer: str) -> str:
    """The otpauth:// link that authenticator apps read from a QR code or a tap."""
    label = quote(f"{issuer}:{account}", safe="@:")
    query = urlencode(
        {"secret": to_base32(secret), "issuer": issuer, "digits": DIGITS, "period": PERIOD}
    )
    return f"otpauth://totp/{label}?{query}"
