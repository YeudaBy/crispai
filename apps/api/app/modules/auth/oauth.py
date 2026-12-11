"""Verification of Google and Apple ID tokens against the providers' published keys."""

import asyncio
from dataclasses import dataclass
from typing import Protocol

import jwt

from app.core.config import Settings
from app.modules.auth.models import AuthProvider

CLOCK_SKEW_SECONDS = 60


@dataclass(frozen=True, slots=True)
class OAuthIdentity:
    provider: AuthProvider
    subject: str
    email: str | None
    email_verified: bool
    name: str | None


class OAuthVerificationError(Exception):
    pass


class OAuthVerifier(Protocol):
    async def verify(self, id_token: str, *, nonce: str | None) -> OAuthIdentity: ...


class JwksVerifier:
    """Generic OIDC ID-token verifier: signature (JWKS), issuer, audience, expiry, nonce."""

    def __init__(
        self,
        provider: AuthProvider,
        *,
        jwks_url: str,
        issuers: tuple[str, ...],
        audiences: list[str],
    ) -> None:
        self.provider = provider
        self.issuers = issuers
        self.audiences = audiences
        self._jwks = jwt.PyJWKClient(jwks_url, cache_keys=True, lifespan=3600, timeout=5)

    async def verify(self, id_token: str, *, nonce: str | None) -> OAuthIdentity:
        if not self.audiences:
            raise OAuthVerificationError(f"{self.provider} sign-in is not configured")
        try:
            signing_key = await asyncio.to_thread(self._jwks.get_signing_key_from_jwt, id_token)
            claims = jwt.decode(
                id_token,
                signing_key.key,
                algorithms=["RS256", "ES256"],
                audience=self.audiences,
                options={"require": ["exp", "iat", "iss", "aud", "sub"]},
                # A server clock a little behind Google's must not reject a token minted just now.
                leeway=CLOCK_SKEW_SECONDS,
            )
        except jwt.PyJWTError as exc:
            raise OAuthVerificationError(str(exc)) from exc
        if claims["iss"] not in self.issuers:
            raise OAuthVerificationError("unexpected issuer")
        if nonce is not None and claims.get("nonce") != nonce:
            raise OAuthVerificationError("nonce mismatch")
        verified = claims.get("email_verified")
        return OAuthIdentity(
            provider=self.provider,
            subject=str(claims["sub"]),
            email=claims.get("email"),
            # Apple sends "true" as a string.
            email_verified=verified is True or verified == "true",
            name=claims.get("name"),
        )


def build_verifiers(settings: Settings) -> dict[AuthProvider, OAuthVerifier]:
    return {
        AuthProvider.GOOGLE: JwksVerifier(
            AuthProvider.GOOGLE,
            jwks_url="https://www.googleapis.com/oauth2/v3/certs",
            issuers=("https://accounts.google.com", "accounts.google.com"),
            audiences=settings.google_oauth_client_ids,
        ),
        AuthProvider.APPLE: JwksVerifier(
            AuthProvider.APPLE,
            jwks_url="https://appleid.apple.com/auth/keys",
            issuers=("https://appleid.apple.com",),
            audiences=settings.apple_oauth_client_ids,
        ),
    }
