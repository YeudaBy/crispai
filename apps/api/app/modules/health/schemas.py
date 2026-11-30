from enum import StrEnum

from pydantic import BaseModel, ConfigDict, Field


class CheckStatus(StrEnum):
    OK = "ok"
    FAIL = "fail"


class Liveness(BaseModel):
    model_config = ConfigDict(frozen=True)

    status: CheckStatus = Field(description="Always `ok` when the process can serve requests.")


class Readiness(BaseModel):
    model_config = ConfigDict(frozen=True)

    status: CheckStatus = Field(description="`ok` only if every dependency check passed.")
    checks: dict[str, CheckStatus] = Field(
        description="Result per dependency.", examples=[{"database": "ok", "cache": "ok"}]
    )
