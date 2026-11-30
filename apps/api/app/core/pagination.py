"""Opaque cursor pagination (docs/api-guidelines.md)."""

import base64
import json
from typing import Any

from pydantic import BaseModel, ConfigDict, Field

from app.core.errors import BadRequestError

DEFAULT_LIMIT = 20
MAX_LIMIT = 100


class Page[T](BaseModel):
    model_config = ConfigDict(frozen=True)

    items: list[T]
    next_cursor: str | None = Field(description="Pass as `cursor` to get the next page.")


def encode_cursor(values: dict[str, Any]) -> str:
    raw = json.dumps(values, separators=(",", ":"), default=str).encode()
    return base64.urlsafe_b64encode(raw).decode().rstrip("=")


def decode_cursor(cursor: str) -> dict[str, Any]:
    try:
        padded = cursor + "=" * (-len(cursor) % 4)
        value = json.loads(base64.urlsafe_b64decode(padded.encode()))
    except (ValueError, json.JSONDecodeError) as exc:
        raise BadRequestError("Invalid cursor.", code="invalid_cursor") from exc
    if not isinstance(value, dict):
        raise BadRequestError("Invalid cursor.", code="invalid_cursor")
    return value
