"""ORM aggregate -> RecipeDocument, including display strings and optional scaling."""

import uuid
from dataclasses import dataclass, field
from decimal import Decimal
from typing import cast

from app.core.config import Settings
from app.modules.ingredients.schemas import IngredientRef
from app.modules.ingredients.service import CatalogItem, CatalogSnapshot, to_ref
from app.modules.media.models import Media
from app.modules.media.urls import media_url, media_urls, video_url
from app.modules.recipes.domain.links import classify
from app.modules.recipes.domain.quantities import Quantity as DomainQuantity
from app.modules.recipes.domain.quantities import format_quantity
from app.modules.recipes.domain.scaling import Amount, celsius_to_fahrenheit, scale_and_convert
from app.modules.recipes.domain.units import UNITS_BY_CODE, MeasurementSystem
from app.modules.recipes.models import Recipe, RecipeIngredient
from app.modules.recipes.schemas import (
    Equipment,
    FoodFacts,
    IngredientLine,
    IngredientSection,
    MediaRef,
    Quantity,
    RecipeDocument,
    RecipeLink,
    RecipeSummary,
    Scaling,
    Servings,
    Source,
    Stats,
    Step,
    StepSection,
    StepTimeKind,
    TaxonomyRef,
    Timer,
    Times,
    UnitRef,
    ViewerState,
)
from app.modules.taxonomy.models import Cuisine
from app.modules.users.models import User
from app.modules.users.service import to_summary


@dataclass(frozen=True, slots=True)
class RenderContext:
    settings: Settings
    locale: str  # UI language: taxonomy names (categories, cuisine)
    content_locale: str  # the recipe's language: unit names inside ingredient lines
    media: dict[uuid.UUID, Media]
    cuisine: Cuisine | None = None
    can_edit: bool = False
    scale_factor: Decimal | None = None
    scale_servings: Decimal | None = None
    system: MeasurementSystem | None = None
    avatars: dict[uuid.UUID, str | None] = field(default_factory=dict)
    catalog: CatalogSnapshot | None = None  # for the ingredient lines' catalog items
    # Ingredients the viewer added that wait for approval: shown only on their own recipes.
    own_ingredients: dict[uuid.UUID, CatalogItem] = field(default_factory=dict)


def localized(names: dict[str, object], locale: str) -> str:
    value = names.get(locale) or names.get("en") or next(iter(names.values()), "")
    return str(value)


def unit_name(code: str, quantity: DomainQuantity | None, locale: str) -> str:
    unit = UNITS_BY_CODE.get(code)
    if unit is None:
        return code
    singular, plural = unit.names.get(locale) or unit.names["en"]
    # "1 cup", "0.25 cup", "1½ cups", "2–3 cups"
    singular_amount = quantity is None or (quantity.max is None and quantity.min <= 1)
    return singular if singular_amount else plural


def ingredient_display(
    quantity: DomainQuantity | None,
    unit_code: str | None,
    unit_text: str | None,
    name: str,
    note: str | None,
    locale: str,
) -> str:
    parts: list[str] = []
    if quantity is not None:
        parts.append(format_quantity(quantity))
    if unit_code:
        parts.append(unit_name(unit_code, quantity, locale))
    elif unit_text:
        parts.append(unit_text)
    parts.append(name)
    text = " ".join(parts)
    return f"{text}, {note}" if note else text


def media_ref(settings: Settings, media: Media) -> MediaRef:
    urls = media_urls(settings, media)
    urls.pop("video", None)
    return MediaRef(
        media_id=media.id,
        kind=media.kind,
        url=media_url(settings, media),
        urls=urls,
        video_url=video_url(settings, media),
        duration_ms=media.duration_ms,
        blurhash=media.blurhash,
        width=media.width,
        height=media.height,
        alt=media.alt_text,
    )


def _media_ref(media_id: uuid.UUID | None, ctx: RenderContext) -> MediaRef | None:
    if media_id is None:
        return None
    media = ctx.media.get(media_id)
    if media is None:
        return MediaRef(media_id=media_id, url=None)
    return media_ref(ctx.settings, media)


def _catalog_ref(ingredient_id: uuid.UUID | None, ctx: RenderContext) -> IngredientRef | None:
    if ingredient_id is None or ctx.catalog is None:
        return None
    item = ctx.catalog.items.get(ingredient_id)
    if item is not None:
        return to_ref(ctx.settings, item, ctx.catalog, ctx.content_locale)
    own = ctx.own_ingredients.get(ingredient_id)
    if own is not None:
        return to_ref(ctx.settings, own, ctx.catalog, ctx.content_locale, pending=True)
    return None


def _line(item: RecipeIngredient, ctx: RenderContext) -> IngredientLine:
    quantity = (
        DomainQuantity(item.quantity_min, item.quantity_max)
        if item.quantity_min is not None
        else None
    )
    unit_code = item.unit_code
    if ctx.scale_factor is not None or ctx.system is not None:
        scaled = scale_and_convert(
            Amount(quantity, unit_code), ctx.scale_factor or Decimal(1), ctx.system
        )
        quantity, unit_code = scaled.quantity, scaled.unit_code
    return IngredientLine(
        id=item.id,
        quantity=Quantity(min=quantity.min, max=quantity.max) if quantity else None,
        unit=UnitRef(code=unit_code, name=unit_name(unit_code, quantity, ctx.content_locale))
        if unit_code
        else None,
        unit_text=item.unit_text,
        name=item.name,
        note=item.note,
        optional=item.is_optional,
        raw_text=item.raw_text,
        ingredient_id=item.ingredient_id,
        ingredient=_catalog_ref(item.ingredient_id, ctx),
        match_source=item.match_source,  # type: ignore[arg-type]  # checked by the database
        parse_confidence=item.parse_confidence,
        display=ingredient_display(
            quantity, unit_code, item.unit_text, item.name, item.note, ctx.content_locale
        ),
    )


def total_minutes(recipe: Recipe) -> int | None:
    parts = [recipe.prep_minutes, recipe.cook_minutes, recipe.rest_minutes]
    return sum(p for p in parts if p) if any(p is not None for p in parts) else None


def link_out(url: str) -> RecipeLink:
    info = classify(url)
    return RecipeLink.model_validate(
        {"url": url, "platform": info.platform, "kind": info.kind, "embed_url": info.embed_url}
    )


def stats(recipe: Recipe) -> Stats:
    return Stats(
        likes=recipe.like_count,
        saves=recipe.save_count,
        comments=recipe.comment_count,
        cooked=recipe.cooked_count,
        forks=recipe.fork_count,
        rating_avg=recipe.rating_avg,
        rating_count=recipe.rating_count,
    )


def food_facts(recipe: Recipe) -> FoodFacts:
    return FoodFacts.model_validate(
        {
            "allergens": list(recipe.allergens or []),
            "diet_level": recipe.diet_level,
            "kosher_class": recipe.kosher_class,
        }
    )


def to_document(recipe: Recipe, author: User, ctx: RenderContext) -> RecipeDocument:
    return RecipeDocument(
        id=recipe.id,
        version=recipe.version,
        slug=recipe.slug,
        title=recipe.title,
        description=recipe.description,
        language=recipe.language,
        cover=_media_ref(recipe.cover_media_id, ctx),
        gallery=[ref for g in recipe.gallery if (ref := _media_ref(g.media_id, ctx)) is not None],
        servings=Servings(
            amount=ctx.scale_servings or recipe.servings_amount, unit=recipe.servings_unit
        ),
        times=Times(
            prep_minutes=recipe.prep_minutes,
            cook_minutes=recipe.cook_minutes,
            rest_minutes=recipe.rest_minutes,
            total_minutes=total_minutes(recipe),
        ),
        difficulty=recipe.difficulty,
        cuisine=TaxonomyRef(
            id=ctx.cuisine.id, slug=ctx.cuisine.slug, name=localized(ctx.cuisine.names, ctx.locale)
        )
        if ctx.cuisine
        else None,
        categories=[
            TaxonomyRef(id=c.id, slug=c.slug, name=localized(c.names, ctx.locale))
            for c in sorted(recipe.categories, key=lambda c: c.position)
        ],
        tags=sorted(t.name for t in recipe.tags),
        dietary_flags=list(recipe.dietary_flags),
        food=food_facts(recipe),
        ingredient_sections=[
            IngredientSection(id=s.id, title=s.title, items=[_line(i, ctx) for i in s.items])
            for s in recipe.ingredient_sections
        ],
        step_sections=[
            StepSection(
                id=s.id,
                title=s.title,
                steps=[
                    Step(
                        id=step.id,
                        text=step.text,
                        media=_media_ref(step.media_id, ctx),
                        temperature_c=step.temperature_c,
                        temperature_f=celsius_to_fahrenheit(step.temperature_c)
                        if step.temperature_c is not None
                        else None,
                        minutes=step.minutes,
                        time_kind=cast(StepTimeKind | None, step.time_kind),
                        timers=[
                            Timer(id=t.id, label=t.label, duration_seconds=t.duration_seconds)
                            for t in step.timers
                        ],
                        ingredient_ids=[i.id for i in step.ingredients],
                    )
                    for step in s.steps
                ],
            )
            for s in recipe.step_sections
        ],
        equipment=[Equipment(name=e.name, equipment_id=e.equipment_id) for e in recipe.equipment],
        tips=recipe.tips,
        links=[link_out(item["url"]) for item in recipe.links or []],
        source=Source(type=recipe.source_type, url=recipe.source_url, name=recipe.source_name),
        visibility=recipe.visibility,
        status=recipe.status,
        author=to_summary(author, ctx.avatars.get(author.id)),
        forked_from_id=recipe.forked_from_id,
        stats=stats(recipe),
        viewer=ViewerState(can_edit=ctx.can_edit),
        scaling=Scaling(
            servings=ctx.scale_servings or recipe.servings_amount,
            factor=ctx.scale_factor or Decimal(1),
            system=ctx.system,
        )
        if ctx.scale_factor is not None or ctx.system is not None
        else None,
        published_at=recipe.published_at,
        created_at=recipe.created_at,
        updated_at=recipe.updated_at,
    )


def to_summary_out(recipe: Recipe, author: User, ctx: RenderContext) -> RecipeSummary:
    return RecipeSummary(
        id=recipe.id,
        slug=recipe.slug,
        title=recipe.title,
        description=recipe.description,
        cover=_media_ref(recipe.cover_media_id, ctx),
        total_minutes=total_minutes(recipe),
        difficulty=recipe.difficulty,
        status=recipe.status,
        visibility=recipe.visibility,
        author=to_summary(author, ctx.avatars.get(author.id)),
        stats=stats(recipe),
        food=food_facts(recipe),
        published_at=recipe.published_at,
        updated_at=recipe.updated_at,
    )
