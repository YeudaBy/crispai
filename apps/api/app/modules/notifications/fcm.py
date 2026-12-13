"""Android push through Firebase Cloud Messaging (HTTP v1 API).

Authenticates with a service account key: a short RS256 JWT is exchanged for an access token,
which is cached until shortly before it expires.
"""

import json
import time
from dataclasses import dataclass, field
from typing import Any

import httpx
import jwt

_SCOPE = "https://www.googleapis.com/auth/firebase.messaging"
# The only token endpoint we post a key to. A URL, not a secret.
_TOKEN_URI = "https://oauth2.googleapis.com/token"  # noqa: S105
ANDROID_CHANNEL_ID = "crispai_default"


class FcmTokenGoneError(Exception):
    """The registration token is no longer valid: forget it."""


@dataclass
class FcmClient:
    project_id: str
    client_email: str
    private_key: str
    _access_token: str | None = field(default=None, repr=False)
    _expires_at: float = 0.0

    @classmethod
    def from_service_account_json(cls, raw: str) -> "FcmClient":
        info: dict[str, Any] = json.loads(raw)
        return cls(
            project_id=str(info["project_id"]),
            client_email=str(info["client_email"]),
            private_key=str(info["private_key"]),
        )

    async def _token(self, client: httpx.AsyncClient) -> str:
        if self._access_token and time.time() < self._expires_at - 60:
            return self._access_token
        issued = int(time.time())
        assertion = jwt.encode(
            {
                "iss": self.client_email,
                "scope": _SCOPE,
                "aud": _TOKEN_URI,
                "iat": issued,
                "exp": issued + 3600,
            },
            self.private_key,
            algorithm="RS256",
        )
        response = await client.post(
            _TOKEN_URI,
            data={
                "grant_type": "urn:ietf:params:oauth:grant-type:jwt-bearer",
                "assertion": assertion,
            },
        )
        response.raise_for_status()
        body = response.json()
        self._access_token = str(body["access_token"])
        self._expires_at = issued + int(body.get("expires_in", 3600))
        return self._access_token

    async def send(
        self,
        client: httpx.AsyncClient,
        *,
        token: str,
        title: str,
        body: str,
        data: dict[str, str],
        tag: str | None = None,
    ) -> None:
        notification: dict[str, Any] = {"channel_id": ANDROID_CHANNEL_ID}
        if tag:
            notification["tag"] = tag
        message = {
            "message": {
                "token": token,
                "notification": {"title": title, "body": body},
                "data": data,
                "android": {"priority": "high", "notification": notification},
            }
        }
        response = await client.post(
            f"https://fcm.googleapis.com/v1/projects/{self.project_id}/messages:send",
            json=message,
            headers={"Authorization": f"Bearer {await self._token(client)}"},
        )
        if response.status_code == 404:
            raise FcmTokenGoneError("unregistered")
        if response.status_code == 400:
            details = json.dumps(response.json().get("error", {}).get("details", []))
            if "UNREGISTERED" in details or "registration token" in details.lower():
                raise FcmTokenGoneError("invalid token")
        response.raise_for_status()
