import base64

import pytest
from cryptography.exceptions import InvalidTag
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
from pydantic import SecretStr

from app.core.config import Environment
from app.core.security import totp
from app.core.security.secretbox import SecretBox
from tests.conftest import make_settings

# RFC 6238 appendix B, SHA-1 secret "12345678901234567890", truncated to 6 digits.
RFC_SECRET = b"12345678901234567890"


@pytest.mark.parametrize(
    ("unix_time", "code"),
    [(59, "287082"), (1111111109, "081804"), (1234567890, "005924"), (2000000000, "279037")],
)
def test_rfc_6238_vectors(unix_time: int, code: str) -> None:
    assert totp.code_at(RFC_SECRET, totp.current_step(unix_time)) == code


def test_matching_step_accepts_one_step_of_drift_and_spaces() -> None:
    at = 1_700_000_000.0
    step = totp.current_step(at)
    previous = totp.code_at(RFC_SECRET, step - 1)
    assert totp.matching_step(RFC_SECRET, previous, at=at) == step - 1
    spaced = totp.code_at(RFC_SECRET, step)
    assert totp.matching_step(RFC_SECRET, f"{spaced[:3]} {spaced[3:]}", at=at) == step
    assert totp.matching_step(RFC_SECRET, totp.code_at(RFC_SECRET, step - 2), at=at) is None
    assert totp.matching_step(RFC_SECRET, "12345", at=at) is None
    assert totp.matching_step(RFC_SECRET, "abcdef", at=at) is None


def test_provisioning_uri() -> None:
    uri = totp.provisioning_uri(RFC_SECRET, account="dana@example.com", issuer="CrispAI")
    assert uri.startswith("otpauth://totp/CrispAI:dana@example.com?")
    assert "secret=GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ" in uri
    assert "issuer=CrispAI" in uri


def test_secretbox_round_trip_and_context_binding() -> None:
    box = SecretBox(bytes(32))
    sealed = box.seal(b"secret", context=b"a")
    assert sealed != box.seal(b"secret", context=b"a")  # fresh nonce every time
    assert box.open(sealed, context=b"a") == b"secret"
    with pytest.raises(InvalidTag):
        box.open(sealed, context=b"b")


def test_secretbox_key_from_settings() -> None:
    signing = Ed25519PrivateKey.generate()
    derived = SecretBox.from_settings(make_settings(), signing)
    again = SecretBox.from_settings(make_settings(), signing)
    assert again.open(derived.seal(b"x", context=b"c"), context=b"c") == b"x"

    key = base64.b64encode(bytes(range(32))).decode()
    explicit = SecretBox.from_settings(make_settings(mfa_encryption_key=SecretStr(key)), signing)
    assert SecretBox(bytes(range(32))).open(explicit.seal(b"x", context=b""), context=b"") == b"x"

    with pytest.raises(RuntimeError):
        SecretBox.from_settings(make_settings(app_env=Environment.PRODUCTION), signing)
