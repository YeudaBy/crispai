"""Password hashing (Argon2id) and the breached-password check (HIBP k-anonymity)."""

import hashlib

import httpx
from argon2 import PasswordHasher
from argon2.exceptions import InvalidHashError, VerificationError, VerifyMismatchError

from app.core.logging import get_logger

MIN_PASSWORD_LENGTH = 10
MAX_PASSWORD_LENGTH = 128
HIBP_RANGE_URL = "https://api.pwnedpasswords.com/range/"

# m=64 MiB, t=3, p=1 (docs/security.md). Hashes are upgraded on login if params change.
_hasher = PasswordHasher(time_cost=3, memory_cost=64 * 1024, parallelism=1)
# Used to equalise timing when the account does not exist (prevents user enumeration).
_DUMMY_HASH = _hasher.hash("timing-equaliser-not-a-real-password")

log = get_logger(__name__)


def hash_password(password: str) -> str:
    return _hasher.hash(password)


def verify_password(password_hash: str | None, password: str) -> bool:
    """Constant-ish time: always runs one Argon2 verification."""
    try:
        return _hasher.verify(password_hash or _DUMMY_HASH, password) and password_hash is not None
    except (VerifyMismatchError, VerificationError, InvalidHashError):
        return False


def needs_rehash(password_hash: str) -> bool:
    return _hasher.check_needs_rehash(password_hash)


async def is_breached(password: str, *, client: httpx.AsyncClient | None = None) -> bool:
    """True if the password appears in known breaches. Fails open (logs) on network errors."""
    digest = hashlib.sha1(password.encode(), usedforsecurity=False).hexdigest().upper()
    prefix, suffix = digest[:5], digest[5:]
    owns_client = client is None
    http = client or httpx.AsyncClient(timeout=2.0)
    try:
        response = await http.get(HIBP_RANGE_URL + prefix, headers={"Add-Padding": "true"})
        response.raise_for_status()
    except httpx.HTTPError as exc:
        log.warning("breach_check_unavailable", error=type(exc).__name__)
        return False
    finally:
        if owns_client:
            await http.aclose()
    for line in response.text.splitlines():
        candidate, _, count = line.partition(":")
        if candidate.strip() == suffix and count.strip() not in {"", "0"}:
            return True
    return False
