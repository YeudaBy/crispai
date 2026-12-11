import time
from types import SimpleNamespace
from typing import Any

import jwt
import pytest
from cryptography.hazmat.primitives.asymmetric.rsa import RSAPrivateKey, generate_private_key

from app.modules.auth.models import AuthProvider
from app.modules.auth.oauth import JwksVerifier, OAuthVerificationError

ISSUER = "https://accounts.google.com"
AUDIENCE = "web-client-id"


@pytest.fixture(scope="module")
def key() -> RSAPrivateKey:
    return generate_private_key(public_exponent=65537, key_size=2048)


@pytest.fixture
def verifier(key: RSAPrivateKey, monkeypatch: pytest.MonkeyPatch) -> JwksVerifier:
    v = JwksVerifier(
        AuthProvider.GOOGLE,
        jwks_url="https://example.invalid/jwks",
        issuers=(ISSUER,),
        audiences=[AUDIENCE],
    )
    monkeypatch.setattr(
        v._jwks, "get_signing_key_from_jwt", lambda token: SimpleNamespace(key=key.public_key())
    )
    return v


def _token(key: RSAPrivateKey, **claims: Any) -> str:
    now = int(time.time())
    payload = {"iss": ISSUER, "aud": AUDIENCE, "sub": "123", "iat": now, "exp": now + 300,
               "email": "noa@example.com", "email_verified": True, "nonce": "n-1"}  # fmt: skip
    payload.update(claims)
    return jwt.encode(payload, key, algorithm="RS256")


async def test_valid_token(verifier: JwksVerifier, key: RSAPrivateKey) -> None:
    identity = await verifier.verify(_token(key, name="Noa"), nonce="n-1")
    assert (identity.subject, identity.email, identity.email_verified, identity.name) == (
        "123",
        "noa@example.com",
        True,
        "Noa",
    )


async def test_apple_style_string_boolean(verifier: JwksVerifier, key: RSAPrivateKey) -> None:
    identity = await verifier.verify(_token(key, email_verified="true"), nonce=None)
    assert identity.email_verified is True


@pytest.mark.parametrize(
    ("claims", "nonce"),
    [
        ({"aud": "someone-else"}, None),
        ({"iss": "https://evil.example"}, None),
        ({"exp": int(time.time()) - 120}, None),  # past the 60 s clock leeway
        ({}, "different-nonce"),
    ],
)
async def test_rejects_bad_tokens(
    verifier: JwksVerifier, key: RSAPrivateKey, claims: dict[str, Any], nonce: str | None
) -> None:
    with pytest.raises(OAuthVerificationError):
        await verifier.verify(_token(key, **claims), nonce=nonce)


async def test_rejects_token_signed_by_another_key(verifier: JwksVerifier) -> None:
    other = generate_private_key(public_exponent=65537, key_size=2048)
    with pytest.raises(OAuthVerificationError):
        await verifier.verify(_token(other), nonce=None)


async def test_unconfigured_provider_rejects_everything(key: RSAPrivateKey) -> None:
    v = JwksVerifier(
        AuthProvider.APPLE, jwks_url="https://example.invalid", issuers=(), audiences=[]
    )
    with pytest.raises(OAuthVerificationError, match="not configured"):
        await v.verify(_token(key), nonce=None)


async def test_tolerates_a_server_clock_slightly_behind(
    verifier: JwksVerifier, key: RSAPrivateKey
) -> None:
    # Regression: a VPS clock a few seconds behind Google's rejected fresh tokens ("iat" in the future).
    ahead = int(time.time()) + 30
    identity = await verifier.verify(_token(key, iat=ahead, nbf=ahead), nonce="n-1")
    assert identity.subject == "123"
