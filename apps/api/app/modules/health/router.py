from fastapi import APIRouter, Request, Response, status

from app.core.auth_deps import public
from app.modules.health.schemas import CheckStatus, Liveness, Readiness
from app.modules.health.service import check_readiness

router = APIRouter(tags=["ops"], dependencies=[public])


@router.get(
    "/healthz",
    operation_id="health_liveness",
    summary="Liveness probe",
    description="Returns 200 while the process is able to serve requests. Checks no dependencies.",
    response_model=Liveness,
)
async def liveness() -> Liveness:
    return Liveness(status=CheckStatus.OK)


@router.get(
    "/readyz",
    operation_id="health_readiness",
    summary="Readiness probe",
    description="Checks the database and cache. Returns 503 if any dependency is unavailable.",
    response_model=Readiness,
    responses={503: {"model": Readiness, "description": "A dependency is unavailable."}},
)
async def readiness(request: Request, response: Response) -> Readiness:
    result = await check_readiness(request.app.state.engine, request.app.state.redis)
    if result.status is not CheckStatus.OK:
        response.status_code = status.HTTP_503_SERVICE_UNAVAILABLE
    return result
