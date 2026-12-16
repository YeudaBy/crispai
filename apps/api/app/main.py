"""Application factory."""

from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

import httpx
from fastapi import APIRouter, FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.middleware.gzip import GZipMiddleware
from redis.asyncio import Redis

from app.core.config import Settings, get_settings
from app.core.errors import register_exception_handlers
from app.core.logging import configure_logging, get_logger
from app.core.middleware import (
    REQUEST_ID_HEADER,
    BodySizeLimitMiddleware,
    DropEmptyQueryParamsMiddleware,
    RequestContextMiddleware,
    SecurityHeadersMiddleware,
)
from app.core.security.secretbox import SecretBox
from app.core.security.tokens import TokenSigner
from app.db.session import create_engine, create_sessionmaker
from app.modules.activity.router import activity_router, user_activity_router
from app.modules.auth.oauth import build_verifiers
from app.modules.auth.router import me_router as auth_me_router
from app.modules.auth.router import router as auth_router
from app.modules.food_prefs.router import allergens_router as food_allergens_router
from app.modules.food_prefs.router import router as food_prefs_router
from app.modules.health.metrics import StorageMetrics
from app.modules.health.metrics import router as metrics_router
from app.modules.health.router import router as health_router
from app.modules.ingredients.router import admin_router as ingredients_admin_router
from app.modules.ingredients.router import router as ingredients_router
from app.modules.media.public import MediaFiles, build_media_redirect_router
from app.modules.media.router import router as media_router
from app.modules.media.storage import LocalStorage, S3Storage, build_storage
from app.modules.moderation.router import router as admin_router
from app.modules.notifications.router import routers as notifications_routers
from app.modules.recipes.router import feed_router, parse_router, user_recipes_router
from app.modules.recipes.router import router as recipes_router
from app.modules.shopping.router import router as shopping_router
from app.modules.social.router import routers as social_routers
from app.modules.taxonomy.router import router as taxonomy_router
from app.modules.users.router import me_router, users_router

API_PREFIX = "/v1"

log = get_logger(__name__)


def _build_v1_router() -> APIRouter:
    """All versioned routers are mounted here as modules are added."""
    v1 = APIRouter(prefix=API_PREFIX)
    v1.include_router(auth_router)
    v1.include_router(food_prefs_router)
    v1.include_router(me_router)
    v1.include_router(auth_me_router)
    v1.include_router(users_router)
    v1.include_router(user_recipes_router)
    v1.include_router(recipes_router)
    v1.include_router(parse_router)
    v1.include_router(taxonomy_router)
    v1.include_router(food_allergens_router)
    v1.include_router(ingredients_router)
    v1.include_router(media_router)
    v1.include_router(feed_router)
    v1.include_router(activity_router)
    v1.include_router(user_activity_router)
    v1.include_router(shopping_router)
    for social_router in social_routers:
        v1.include_router(social_router)
    v1.include_router(admin_router)
    v1.include_router(ingredients_admin_router)
    for notifications_router in notifications_routers:
        v1.include_router(notifications_router)
    return v1


def create_app(settings: Settings | None = None) -> FastAPI:
    settings = settings or get_settings()
    configure_logging(settings)

    @asynccontextmanager
    async def lifespan(app: FastAPI) -> AsyncIterator[None]:
        engine = create_engine(settings)
        redis = Redis.from_url(str(settings.redis_url))
        app.state.engine = engine
        app.state.sessionmaker = create_sessionmaker(engine)
        app.state.redis = redis
        app.state.http = httpx.AsyncClient(timeout=5.0)
        log.info("startup", env=settings.app_env.value)
        try:
            yield
        finally:
            app.state.storage_metrics.close()
            await app.state.http.aclose()
            await redis.aclose()
            await engine.dispose()
            log.info("shutdown")

    app = FastAPI(
        title="Crispi API",
        version="0.1.0",
        description=(
            "REST API for Crispi: recipes, social features, cooking mode and administration."
        ),
        lifespan=lifespan,
        docs_url="/docs" if settings.docs_enabled else None,
        redoc_url=None,
        openapi_url="/openapi.json" if settings.docs_enabled else None,
    )
    app.state.settings = settings
    app.state.token_signer = TokenSigner(settings)
    app.state.secret_box = SecretBox.from_settings(settings, app.state.token_signer.signing_key)
    app.state.oauth_verifiers = build_verifiers(settings)
    app.state.storage = build_storage(settings)
    app.state.storage_metrics = StorageMetrics(app.state.storage)

    register_exception_handlers(app)

    # Middleware runs outermost-last: RequestContext wraps everything so all logs carry the id.
    app.add_middleware(GZipMiddleware, minimum_size=1024)
    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origins,
        allow_credentials=True,
        allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],
        allow_headers=[
            "Authorization",
            "Content-Type",
            "If-Match",
            "Idempotency-Key",
            REQUEST_ID_HEADER,
        ],
        expose_headers=["ETag", "Location", REQUEST_ID_HEADER, "Retry-After"],
    )
    app.add_middleware(
        BodySizeLimitMiddleware,
        max_bytes=settings.max_request_body_bytes,
        overrides=(
            (
                f"{API_PREFIX}/media/local-upload/",
                max(settings.media_max_upload_bytes, settings.media_max_video_bytes),
            ),
        ),
    )
    app.add_middleware(SecurityHeadersMiddleware, hsts=settings.is_production)
    app.add_middleware(DropEmptyQueryParamsMiddleware)
    app.add_middleware(RequestContextMiddleware)

    app.include_router(health_router)
    app.include_router(metrics_router)
    app.include_router(_build_v1_router())

    if isinstance(app.state.storage, LocalStorage):
        # Files on this server's disk (development, and staging until R2 is switched on).
        app.state.storage.root.mkdir(parents=True, exist_ok=True)
        app.mount("/media", MediaFiles(directory=app.state.storage.root), name="media")
    elif isinstance(app.state.storage, S3Storage):
        # A private bucket: /media answers with a redirect to a signed link.
        app.include_router(build_media_redirect_router(app.state.storage))
    return app
