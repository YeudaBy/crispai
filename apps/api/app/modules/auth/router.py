from typing import Annotated

from fastapi import APIRouter, Depends, Request, Response, status

from app.core.auth_deps import AuthUser, Public
from app.core.errors import problem_responses
from app.core.rate_limit import AUTH_PER_ACCOUNT, AUTH_PER_IP, client_ip, enforce, rate_limit
from app.db.session import SessionDep
from app.modules.auth.models import AuthProvider, ClientKind
from app.modules.auth.schemas import (
    Accepted,
    AuthResult,
    ChangePasswordRequest,
    ForgotPasswordRequest,
    LoginRequest,
    LogoutRequest,
    OAuthLoginRequest,
    RefreshRequest,
    RegisterRequest,
    ResetPasswordRequest,
    VerifyEmailRequest,
)
from app.modules.auth.service import AuthService, ClientInfo

router = APIRouter(prefix="/auth", tags=["auth"])
me_router = APIRouter(prefix="/me", tags=["me"])

AuthRateLimit = Depends(rate_limit(AUTH_PER_IP))


def get_auth_service(request: Request, session: SessionDep) -> AuthService:
    state = request.app.state
    return AuthService(
        session=session,
        settings=state.settings,
        signer=state.token_signer,
        http=state.http,
        oauth=state.oauth_verifiers,
    )


Service = Annotated[AuthService, Depends(get_auth_service)]


def _client(request: Request, kind: ClientKind) -> ClientInfo:
    return ClientInfo(
        kind=kind,
        ip=client_ip(request) if request.client else None,
        user_agent=request.headers.get("user-agent"),
    )


@router.post(
    "/register",
    operation_id="auth_register",
    summary="Create an account with email and password",
    description="Signs the user in immediately and emails a verification link. "
    "Publishing and commenting require a verified email.",
    status_code=status.HTTP_201_CREATED,
    response_model=AuthResult,
    responses=problem_responses(409, 422, 429),
    dependencies=[Public, AuthRateLimit],
)
async def register(body: RegisterRequest, request: Request, service: Service) -> AuthResult:
    return await service.register(body, _client(request, body.client))


@router.post(
    "/login",
    operation_id="auth_login",
    summary="Sign in with email and password",
    response_model=AuthResult,
    responses=problem_responses(401, 403, 429),
    dependencies=[Public, AuthRateLimit],
)
async def login(
    body: LoginRequest, request: Request, response: Response, service: Service
) -> AuthResult:
    await enforce(request, response, AUTH_PER_ACCOUNT, f"login:{body.email.lower()}")
    return await service.login(body.email, body.password, _client(request, body.client))


@router.post(
    "/oauth/{provider}",
    operation_id="auth_oauth_login",
    summary="Sign in with Google or Apple",
    description="Send the provider's ID token. Creates the account on first sign-in "
    "(`is_new_user: true`) or links it to an existing account with the same verified email.",
    response_model=AuthResult,
    responses=problem_responses(401, 403, 429),
    dependencies=[Public, AuthRateLimit],
)
async def oauth_login(
    provider: AuthProvider, body: OAuthLoginRequest, request: Request, service: Service
) -> AuthResult:
    return await service.oauth_login(
        provider,
        body.id_token,
        nonce=body.nonce,
        display_name=body.display_name,
        locale=body.locale,
        client=_client(request, body.client),
    )


@router.post(
    "/refresh",
    operation_id="auth_refresh",
    summary="Exchange a refresh token for a new token pair",
    description="Refresh tokens are single-use. Presenting a used token ends the whole session.",
    response_model=AuthResult,
    responses=problem_responses(401, 403, 429),
    dependencies=[Public, AuthRateLimit],
)
async def refresh(body: RefreshRequest, request: Request, service: Service) -> AuthResult:
    return await service.refresh(body.refresh_token, _client(request, ClientKind.WEB))


@router.post(
    "/logout",
    operation_id="auth_logout",
    summary="End this session",
    status_code=status.HTTP_204_NO_CONTENT,
    dependencies=[Public],
)
async def logout(body: LogoutRequest, service: Service) -> None:
    await service.logout(body.refresh_token)


@router.post(
    "/verify-email",
    operation_id="auth_verify_email",
    summary="Confirm an email address with the emailed token",
    status_code=status.HTTP_204_NO_CONTENT,
    responses=problem_responses(401, 429),
    dependencies=[Public, AuthRateLimit],
)
async def verify_email(body: VerifyEmailRequest, service: Service) -> None:
    await service.verify_email(body.token)


@router.post(
    "/verify-email/resend",
    operation_id="auth_resend_verification",
    summary="Send the verification email again",
    status_code=status.HTTP_202_ACCEPTED,
    response_model=Accepted,
    responses=problem_responses(401, 429),
    dependencies=[AuthRateLimit],
)
async def resend_verification(user: AuthUser, service: Service) -> Accepted:
    await service.resend_verification(user.id)
    return Accepted()


@router.post(
    "/password/forgot",
    operation_id="auth_forgot_password",
    summary="Email a password reset link",
    description="Always returns 202, whether or not an account exists for the email.",
    status_code=status.HTTP_202_ACCEPTED,
    response_model=Accepted,
    responses=problem_responses(429),
    dependencies=[Public, AuthRateLimit],
)
async def forgot_password(
    body: ForgotPasswordRequest, request: Request, response: Response, service: Service
) -> Accepted:
    await enforce(request, response, AUTH_PER_ACCOUNT, f"forgot:{body.email.lower()}")
    await service.forgot_password(body.email)
    return Accepted()


@router.post(
    "/password/reset",
    operation_id="auth_reset_password",
    summary="Set a new password with the emailed token",
    description="Signs the user out on every device.",
    status_code=status.HTTP_204_NO_CONTENT,
    responses=problem_responses(401, 422, 429),
    dependencies=[Public, AuthRateLimit],
)
async def reset_password(body: ResetPasswordRequest, service: Service) -> None:
    await service.reset_password(body.token, body.password)


@me_router.post(
    "/password",
    operation_id="me_change_password",
    summary="Change my password",
    status_code=status.HTTP_204_NO_CONTENT,
    responses=problem_responses(401, 403, 422, 429),
    dependencies=[AuthRateLimit],
)
async def change_password(body: ChangePasswordRequest, user: AuthUser, service: Service) -> None:
    await service.change_password(user.id, body.current_password, body.new_password)


@me_router.delete(
    "/sessions",
    operation_id="me_logout_everywhere",
    summary="Sign out on every device",
    status_code=status.HTTP_204_NO_CONTENT,
    responses=problem_responses(401),
)
async def logout_everywhere(user: AuthUser, service: Service) -> None:
    await service.logout_everywhere(user.id)
