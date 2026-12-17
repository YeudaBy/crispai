"""Demo data for local development and QA (`python -m app.cli seed`). Idempotent."""

import uuid
from dataclasses import dataclass
from decimal import Decimal

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.core.auth_deps import CurrentUser
from app.core.clock import now
from app.core.config import Environment, Settings
from app.core.security.passwords import hash_password
from app.modules.auth.models import AuthIdentity, AuthProvider
from app.modules.recipes.domain.ingredient_parser import parse_ingredient_sections, section_header
from app.modules.recipes.domain.timer_parser import detect_timers
from app.modules.recipes.models import Recipe, Visibility
from app.modules.recipes.schemas import RecipeIn
from app.modules.recipes.service import RecipeService
from app.modules.taxonomy.models import Category, Cuisine
from app.modules.users.models import Role, User, VerificationKind
from app.seed.recipes import RECIPES, SeedRecipe

DEMO_PASSWORD = "crispai-demo-password"  # noqa: S105 - documented demo credential
DEMO_USERS = (
    ("noa@demo.crispai.app", "noa_cooks", "נועה כהן", "he", Role.MEMBER, True),
    ("sam@demo.crispai.app", "sam_bakes", "Sam Taylor", "en", Role.MEMBER, False),
    ("admin@demo.crispai.app", "crispai_admin", "Crispi Admin", "en", Role.SUPER_ADMIN, False),
)


@dataclass(frozen=True)
class SeedResult:
    users_created: int
    recipes_created: int


def recipe_input(
    seed: SeedRecipe, categories: dict[str, uuid.UUID], cuisines: dict[str, uuid.UUID]
) -> RecipeIn:
    ingredient_sections: list[dict[str, object]] = []
    linkable: list[tuple[str, str]] = []  # (tmp id, first word of the name)
    for section in parse_ingredient_sections(seed.ingredients):
        items = []
        for p in section.items:
            tmp = f"tmp_i{len(linkable)}"
            linkable.append((tmp, p.name.split()[0].casefold()))
            items.append(
                {
                    "id": tmp,
                    "quantity": {"min": p.quantity.min, "max": p.quantity.max}
                    if p.quantity
                    else None,
                    "unit_code": p.unit_code,
                    "name": p.name[:120],
                    "note": p.note,
                    "optional": p.optional,
                    "raw_text": p.raw_text,
                    "parse_confidence": p.confidence,
                }
            )
        ingredient_sections.append({"title": section.title, "items": items})

    # Steps: "# Title" (or "Title:") entries start a new step section.
    step_sections: list[dict[str, object]] = [{"title": None, "steps": []}]
    step_index = 0
    for text in seed.steps:
        title = section_header(text) if text.startswith("#") else None
        if title is not None:
            if not step_sections[-1]["steps"] and step_sections[-1]["title"] is None:
                step_sections.pop()
            step_sections.append({"title": title, "steps": []})
            continue
        steps = step_sections[-1]["steps"]
        assert isinstance(steps, list)  # noqa: S101 - built just above
        steps.append(
            {
                "text": text,
                "timers": [
                    {"duration_seconds": t.duration_seconds} for t in detect_timers(text)[:5]
                ],
                "ingredient_ids": [tmp for tmp, word in linkable if word in text.casefold()],
                "temperature_c": seed.temperature_c.get(step_index),
            }
        )
        step_index += 1
    return RecipeIn.model_validate(
        {
            "title": seed.title,
            "description": seed.description,
            "language": seed.language,
            "servings": {"amount": Decimal(seed.servings)},
            "times": {"prep_minutes": seed.prep, "cook_minutes": seed.cook or None},
            "difficulty": seed.difficulty,
            "tags": list(seed.tags),
            "category_ids": [categories[c] for c in seed.categories if c in categories],
            "cuisine_id": cuisines.get(seed.cuisine) if seed.cuisine else None,
            "dietary_flags": list(seed.dietary),
            "ingredient_sections": ingredient_sections,
            "step_sections": step_sections,
            "visibility": Visibility.PUBLIC,
        }
    )


async def seed(sessionmaker: async_sessionmaker[AsyncSession], settings: Settings) -> SeedResult:
    if settings.app_env not in (Environment.LOCAL, Environment.TEST):
        raise RuntimeError("Seeding is only allowed in local and test environments.")

    users: dict[str, User] = {}
    created_users = 0
    async with sessionmaker() as session, session.begin():
        password_hash = hash_password(DEMO_PASSWORD)
        for email, handle, name, locale, role, creator in DEMO_USERS:
            user = await session.scalar(select(User).where(User.email == email))
            if user is None:
                user = User(
                    email=email,
                    handle=handle,
                    display_name=name,
                    locale=locale,
                    role=role,
                    is_verified_creator=creator,
                    verification_kind=VerificationKind.CREATOR if creator else None,
                    email_verified_at=now(),
                )
                session.add(user)
                await session.flush()
                session.add(
                    AuthIdentity(
                        user_id=user.id,
                        provider=AuthProvider.PASSWORD,
                        provider_subject=email,
                        password_hash=password_hash,
                    )
                )
                created_users += 1
            users[locale] = users.get(locale) or user
        categories = {c.slug: c.id for c in (await session.execute(select(Category))).scalars()}
        cuisines = {c.slug: c.id for c in (await session.execute(select(Cuisine))).scalars()}
        existing = {
            (author_id, title)
            for author_id, title in (
                await session.execute(
                    select(Recipe.author_id, Recipe.title).where(Recipe.deleted_at.is_(None))
                )
            )
        }

    created_recipes = 0
    for seed_recipe in RECIPES:
        author = users[seed_recipe.language]
        if (author.id, seed_recipe.title) in existing:
            continue
        viewer = CurrentUser(
            id=author.id,
            role=author.role,
            is_verified=True,
            session_id=author.id,
            amr=("seed",),
            locale=author.locale,
        )
        async with sessionmaker() as session:
            service = RecipeService(session=session, settings=settings)
            document = await service.create(viewer, recipe_input(seed_recipe, categories, cuisines))
        async with sessionmaker() as session:
            await RecipeService(session=session, settings=settings).publish(
                viewer, document.id, None
            )
        created_recipes += 1
    return SeedResult(users_created=created_users, recipes_created=created_recipes)
