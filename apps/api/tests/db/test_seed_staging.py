import pytest
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.core.config import Environment, Settings
from app.modules.recipes.models import Recipe, RecipeStatus
from app.modules.social.models import Comment, CookedPost, Notification, Report
from app.modules.users.models import User
from app.seed.staging import seed_staging
from app.seed.staging_content import FORKS, PERSONAS, STAGING_RECIPES, TEST_EMAIL_DOMAIN


async def test_seed_staging_fills_the_site_and_is_idempotent(
    settings: Settings, test_sessionmaker: async_sessionmaker[AsyncSession], db: AsyncSession
) -> None:
    staging = settings.model_copy(update={"app_env": Environment.STAGING})
    first = await seed_staging(test_sessionmaker, staging)
    assert first.users_created == len(PERSONAS)
    assert set(first.passwords) == {p.email for p in PERSONAS}
    assert all(email.endswith("@" + TEST_EMAIL_DOMAIN) for email in first.passwords)
    assert first.recipes_created == 13 + len(STAGING_RECIPES)
    assert first.forks_created == len(FORKS)
    assert first.activity_ran
    assert first.likes > 20
    assert first.comments > 20
    assert first.replies > 5
    assert first.cooked_posts > 10
    assert first.reports == 8

    published = await db.scalar(
        select(func.count()).select_from(Recipe).where(Recipe.status == RecipeStatus.PUBLISHED)
    )
    assert published == first.recipes_created + first.forks_created
    forks = await db.scalar(
        select(func.count()).select_from(Recipe).where(Recipe.forked_from_id.is_not(None))
    )
    assert forks == len(FORKS)
    assert await db.scalar(select(func.count()).select_from(Report)) == 8
    assert await db.scalar(select(func.count()).select_from(CookedPost)) == first.cooked_posts
    # Dates are spread into the past, and notifications follow the actions that made them.
    oldest = await db.scalar(select(func.min(Recipe.published_at)))
    newest = await db.scalar(select(func.max(Recipe.published_at)))
    assert oldest is not None
    assert newest is not None
    assert (newest - oldest).days >= 20
    assert await db.scalar(select(func.count()).select_from(Notification))
    users = (await db.execute(select(User))).scalars().all()
    assert all(u.email_verified_at is not None for u in users)

    second = await seed_staging(test_sessionmaker, staging)
    assert (second.users_created, second.recipes_created, second.forks_created) == (0, 0, 0)
    assert not second.activity_ran
    assert second.passwords == {}
    assert await db.scalar(select(func.count()).select_from(Comment)) == (
        first.comments + first.replies
    )

    reset = await seed_staging(test_sessionmaker, staging, reset_passwords=True)
    assert set(reset.passwords) == {p.email for p in PERSONAS}
    assert reset.passwords != first.passwords


async def test_seed_staging_refuses_production(
    settings: Settings, test_sessionmaker: async_sessionmaker[AsyncSession]
) -> None:
    with pytest.raises(RuntimeError, match="never runs in production"):
        await seed_staging(
            test_sessionmaker, settings.model_copy(update={"app_env": Environment.PRODUCTION})
        )
