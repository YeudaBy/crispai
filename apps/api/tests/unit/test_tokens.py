import uuid
from pathlib import Path

import jwt
import pytest
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
from pydantic import SecretStr

from app.core.config import Environment
from app.core.security.tokens import (
    InvalidTokenError,
    TokenSigner,
    hash_opaque_token,
    new_opaque_token,
)
from tests.conftest import make_settings


def _pem(key: Ed25519PrivateKey) -> str:
    return key.private_bytes(
        serialization.Encoding.PEM, serialization.PrivateFormat.PKCS8, serialization.NoEncryption()
    ).decode()


def _issue(signer: TokenSigner) -> str:
    token, _ = signer.issue_access_token(
        user_id=uuid.uuid4(), role="member", session_id=uuid.uuid4(), amr=("pwd",)
    )
    return token


def test_round_trip() -> None:
    signer = TokenSigner(make_settings())
    user_id, sid = uuid.uuid4(), uuid.uuid4()
    token, _ = signer.issue_access_token(
        user_id=user_id, role="admin", session_id=sid, amr=("pwd",)
    )
    claims = signer.verify_access_token(token)
    assert (claims.user_id, claims.session_id, claims.role, claims.amr) == (
        user_id,
        sid,
        "admin",
        ("pwd",),
    )
    assert jwt.get_unverified_header(token)["alg"] == "EdDSA"


def test_rejects_token_from_another_key() -> None:
    a, b = TokenSigner(make_settings()), TokenSigner(make_settings())
    with pytest.raises(InvalidTokenError):
        b.verify_access_token(_issue(a))


def test_rejects_expired_and_wrong_audience() -> None:
    key = Ed25519PrivateKey.generate()
    signer = TokenSigner(make_settings(jwt_private_key=SecretStr(_pem(key))))
    expired = jwt.encode(
        {"sub": str(uuid.uuid4()), "sid": str(uuid.uuid4()), "iat": 1, "exp": 2,
         "aud": "crispai-api", "iss": "crispai"},
        key, algorithm="EdDSA", headers={"kid": signer.kid},
    )  # fmt: skip
    with pytest.raises(InvalidTokenError):
        signer.verify_access_token(expired)
    other_audience = TokenSigner(
        make_settings(jwt_private_key=SecretStr(_pem(key)), jwt_audience="someone-else")
    )
    with pytest.raises(InvalidTokenError):
        other_audience.verify_access_token(_issue(signer))


def test_key_rotation_accepts_previous_public_key(tmp_path: Path) -> None:
    old_key = Ed25519PrivateKey.generate()
    old_signer = TokenSigner(make_settings(jwt_private_key=SecretStr(_pem(old_key))))
    old_token = _issue(old_signer)

    public_path = tmp_path / "old.pub.pem"
    public_path.write_bytes(
        old_key.public_key().public_bytes(
            serialization.Encoding.PEM, serialization.PublicFormat.SubjectPublicKeyInfo
        )
    )
    new_signer = TokenSigner(
        make_settings(
            jwt_private_key=SecretStr(_pem(Ed25519PrivateKey.generate())),
            jwt_previous_public_key_paths=[public_path],
        )
    )
    assert new_signer.verify_access_token(old_token)
    assert new_signer.verify_access_token(_issue(new_signer))


def test_production_requires_a_configured_key() -> None:
    with pytest.raises(RuntimeError, match="not configured"):
        TokenSigner(make_settings(app_env=Environment.PRODUCTION))


def test_opaque_tokens_are_random_and_hashed() -> None:
    a, b = new_opaque_token(), new_opaque_token()
    assert a != b
    assert len(a) >= 43
    assert hash_opaque_token(a) == hash_opaque_token(a)
    assert len(hash_opaque_token(a)) == 32
