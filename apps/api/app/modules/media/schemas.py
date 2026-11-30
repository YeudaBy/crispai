import uuid
from datetime import datetime
from typing import Annotated, Literal

from pydantic import BaseModel, ConfigDict, Field

from app.modules.media.models import MediaStatus

AllowedType = Literal["image/jpeg", "image/png", "image/webp"]


class UploadRequest(BaseModel):
    model_config = ConfigDict(extra="forbid", frozen=True)

    content_type: AllowedType
    size: Annotated[int, Field(gt=0, description="Exact file size in bytes.")]
    alt_text: Annotated[str, Field(max_length=300)] | None = None


class UploadInstructions(BaseModel):
    model_config = ConfigDict(frozen=True)

    method: Literal["PUT"]
    url: str
    headers: dict[str, str] = Field(description="Send these headers with the upload.")
    expires_at: datetime


class UploadTicket(BaseModel):
    model_config = ConfigDict(frozen=True)

    media_id: uuid.UUID
    upload: UploadInstructions


class MediaOut(BaseModel):
    model_config = ConfigDict(frozen=True)

    id: uuid.UUID
    status: MediaStatus
    width: int | None
    height: int | None
    blurhash: str | None
    alt_text: str | None
    urls: dict[str, str] = Field(description="Variant name -> URL (thumb, md, lg) once ready.")
