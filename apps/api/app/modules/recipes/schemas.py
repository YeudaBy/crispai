"""The recipe contract shared by the editor, viewer and cooking mode.

Inputs accept client-side temporary ids (`tmp_…`) for new children so that steps can link
to ingredients created in the same request; the response maps them to real ids (`id_map`).
"""

import uuid
from datetime import datetime
from decimal import Decimal
from typing import Annotated, Literal

from pydantic import (
    AnyHttpUrl,
    BaseModel,
    ConfigDict,
    Field,
    StringConstraints,
    field_validator,
    model_validator,
)

from app.modules.ingredients.schemas import IngredientRef
from app.modules.media.models import MediaKind
from app.modules.recipes.domain.units import MeasurementSystem
from app.modules.recipes.models import Difficulty, RecipeStatus, SourceType, Visibility
from app.modules.social.reaction_types import ReactionSummary
from app.modules.users.schemas import UserSummary

TEMP_ID_PATTERN = r"^tmp_[A-Za-z0-9_-]{1,40}$"

ClientId = Annotated[
    uuid.UUID | Annotated[str, StringConstraints(pattern=TEMP_ID_PATTERN)],
    Field(description="An existing id, or a temporary `tmp_…` id for new items."),
]
Text = Annotated[str, StringConstraints(strip_whitespace=True)]
Minutes = Annotated[int, Field(ge=0, le=10_080)]
Amount = Annotated[Decimal, Field(gt=0, le=100_000, max_digits=10, decimal_places=3)]

MAX_SECTIONS = 20
MAX_ITEMS_PER_SECTION = 100
MAX_TIMERS_PER_STEP = 5
MAX_TAGS = 10
MAX_CATEGORIES = 3


class _In(BaseModel):
    model_config = ConfigDict(extra="forbid")


# ── Inputs ─────────────────────────────────────────────────────────────────


class QuantityIn(_In):
    min: Amount
    max: Amount | None = None

    @model_validator(mode="after")
    def _range(self) -> "QuantityIn":
        if self.max is not None and self.max <= self.min:
            raise ValueError("max must be greater than min")
        return self


class IngredientLineIn(_In):
    id: ClientId | None = None
    quantity: QuantityIn | None = None
    unit_code: Annotated[str, StringConstraints(max_length=16)] | None = None
    unit_text: Annotated[Text, StringConstraints(max_length=40)] | None = None
    name: Annotated[Text, StringConstraints(min_length=1, max_length=120)]
    note: Annotated[Text, StringConstraints(max_length=200)] | None = None
    optional: bool = False
    raw_text: Annotated[Text, StringConstraints(max_length=300)] | None = Field(
        default=None, description="The line as typed. Composed from the fields if omitted."
    )
    ingredient_id: uuid.UUID | None = Field(
        default=None,
        description="Catalog link the author picked. Omit it and the server links the line "
        "by its name when it can. Clear it when the name changes.",
    )
    unlinked: bool = Field(
        default=False,
        description="The author removed the catalog link: leave this line without one.",
    )
    parse_confidence: Annotated[float, Field(ge=0, le=1)] | None = None


class IngredientSectionIn(_In):
    id: ClientId | None = None
    title: Annotated[Text, StringConstraints(max_length=80)] | None = None
    items: Annotated[list[IngredientLineIn], Field(max_length=MAX_ITEMS_PER_SECTION)] = []


class TimerIn(_In):
    id: ClientId | None = None
    label: Annotated[Text, StringConstraints(max_length=60)] | None = None
    duration_seconds: Annotated[int, Field(gt=0, le=172_800)]


StepTimeKind = Literal["prep", "cook", "rest"]
"""What a step's time counts towards: hands-on work, cooking or baking, or waiting."""


class StepIn(_In):
    id: ClientId | None = None
    text: Annotated[Text, StringConstraints(min_length=1, max_length=2000)]
    media_id: uuid.UUID | None = None
    temperature_c: Annotated[Decimal, Field(ge=-50, le=500, decimal_places=1)] | None = None
    minutes: Annotated[int, Field(ge=1, le=2880)] | None = Field(
        default=None, description="How long the step takes, set by the author."
    )
    time_kind: StepTimeKind | None = Field(
        default=None,
        description="Which recipe time the step's minutes count towards. Required with minutes.",
    )
    timers: Annotated[list[TimerIn], Field(max_length=MAX_TIMERS_PER_STEP)] = []
    ingredient_ids: list[ClientId] = Field(
        default=[], description="Ingredients used in this step (shown in cooking mode)."
    )

    @model_validator(mode="after")
    def _time_needs_kind(self) -> "StepIn":
        if (self.minutes is None) != (self.time_kind is None):
            raise ValueError("minutes and time_kind go together: set both or neither")
        return self


class StepSectionIn(_In):
    id: ClientId | None = None
    title: Annotated[Text, StringConstraints(max_length=80)] | None = None
    steps: Annotated[list[StepIn], Field(max_length=MAX_ITEMS_PER_SECTION)] = []


class ServingsIn(_In):
    amount: Amount = Decimal(4)
    unit: Annotated[Text, StringConstraints(min_length=1, max_length=40)] = "servings"


class TimesIn(_In):
    prep_minutes: Minutes | None = None
    cook_minutes: Minutes | None = None
    rest_minutes: Minutes | None = None


class EquipmentIn(_In):
    name: Annotated[Text, StringConstraints(min_length=1, max_length=80)]
    equipment_id: uuid.UUID | None = None


class SourceIn(_In):
    type: SourceType = SourceType.ORIGINAL
    url: AnyHttpUrl | None = None
    name: Annotated[Text, StringConstraints(max_length=200)] | None = None


TagText = Annotated[Text, StringConstraints(min_length=1, max_length=30)]


class RecipeIn(_In):
    """Full recipe document. `POST /recipes` and `PUT /recipes/{id}` both take this."""

    title: Annotated[Text, StringConstraints(min_length=1, max_length=120)]
    description: Annotated[Text, StringConstraints(max_length=2000)] | None = None
    language: Literal["en", "he"] = "he"
    cover_media_id: uuid.UUID | None = None
    gallery_media_ids: Annotated[list[uuid.UUID], Field(max_length=12)] = []
    servings: ServingsIn = ServingsIn()
    times: TimesIn = TimesIn()
    difficulty: Difficulty | None = None
    cuisine_id: uuid.UUID | None = None
    category_ids: Annotated[list[uuid.UUID], Field(max_length=MAX_CATEGORIES)] = []
    tags: Annotated[list[TagText], Field(max_length=MAX_TAGS)] = []
    dietary_flags: Annotated[
        list[Annotated[str, StringConstraints(max_length=32)]], Field(max_length=12)
    ] = []
    ingredient_sections: Annotated[list[IngredientSectionIn], Field(max_length=MAX_SECTIONS)] = []
    step_sections: Annotated[list[StepSectionIn], Field(max_length=MAX_SECTIONS)] = []
    equipment: Annotated[list[EquipmentIn], Field(max_length=30)] = []
    tips: Annotated[Text, StringConstraints(max_length=4000)] | None = None
    links: Annotated[list[AnyHttpUrl], Field(max_length=5)] = Field(
        default=[],
        description="Posts or videos of this recipe (YouTube, TikTok, Instagram, Facebook…).",
    )
    source: SourceIn = SourceIn()
    visibility: Visibility = Visibility.PRIVATE

    @field_validator("category_ids", "dietary_flags", "gallery_media_ids")
    @classmethod
    def _unique(cls, value: list[object]) -> list[object]:
        if len(set(value)) != len(value):
            raise ValueError("items must be unique")
        return value


class RecipeVisibilityIn(_In):
    visibility: Visibility


# ── Outputs ────────────────────────────────────────────────────────────────


class _Out(BaseModel):
    model_config = ConfigDict(frozen=True)


class Quantity(_Out):
    min: Decimal
    max: Decimal | None


class UnitRef(_Out):
    code: str
    name: str = Field(description="Localized display name (singular or plural by quantity).")


class IngredientLine(_Out):
    id: uuid.UUID
    quantity: Quantity | None
    unit: UnitRef | None
    unit_text: str | None
    name: str
    note: str | None
    optional: bool
    raw_text: str
    ingredient_id: uuid.UUID | None
    ingredient: IngredientRef | None = Field(description="The catalog item, with its picture.")
    match_source: Literal["author", "auto", "none"] | None = Field(
        description="`author`: picked by the author. `auto`: matched by name. `none`: the "
        "author removed the link. Null: no catalog item matched."
    )
    parse_confidence: float | None
    display: str = Field(description='Ready-to-show line, e.g. "1½ cups flour, sifted".')


class IngredientSection(_Out):
    id: uuid.UUID
    title: str | None
    items: list[IngredientLine]


class Timer(_Out):
    id: uuid.UUID
    label: str | None
    duration_seconds: int


class MediaRef(_Out):
    media_id: uuid.UUID
    kind: MediaKind = MediaKind.IMAGE
    url: str | None
    urls: dict[str, str] = Field(
        default_factory=dict,
        description="Variant name -> URL (thumb 320px, md 800px, lg 1600px). `url` is lg. "
        "For a video these are its poster frame.",
    )
    video_url: str | None = Field(
        default=None, description="Videos only: the clip (H.264 MP4, at most 720p, one minute)."
    )
    duration_ms: int | None = Field(default=None, description="Videos only: the clip's length.")
    blurhash: str | None = None
    width: int | None = None
    height: int | None = None
    alt: str | None = None


class Step(_Out):
    id: uuid.UUID
    text: str
    media: MediaRef | None
    temperature_c: Decimal | None
    temperature_f: Decimal | None
    minutes: int | None
    time_kind: StepTimeKind | None
    timers: list[Timer]
    ingredient_ids: list[uuid.UUID]


class StepSection(_Out):
    id: uuid.UUID
    title: str | None
    steps: list[Step]


class Servings(_Out):
    amount: Decimal
    unit: str


class Times(_Out):
    prep_minutes: int | None
    cook_minutes: int | None
    rest_minutes: int | None
    total_minutes: int | None


class TaxonomyRef(_Out):
    id: uuid.UUID
    slug: str
    name: str


class Equipment(_Out):
    name: str
    equipment_id: uuid.UUID | None


class Source(_Out):
    type: SourceType
    url: str | None
    name: str | None


class Stats(_Out):
    likes: int
    saves: int
    comments: int
    cooked: int
    forks: int
    rating_avg: Decimal | None
    rating_count: int


class ViewerState(_Out):
    can_edit: bool
    liked: bool = False
    saved: bool = False
    rating: int | None = None
    reactions: ReactionSummary = Field(
        default_factory=ReactionSummary, description="Emoji reactions on the recipe, and yours."
    )


class Scaling(_Out):
    servings: Decimal
    factor: Decimal
    system: MeasurementSystem | None


class RecipeLink(_Out):
    url: str
    platform: Literal["youtube", "tiktok", "instagram", "facebook", "other"]
    kind: Literal["video", "post", "link"]
    embed_url: str | None = Field(description="Embeddable player URL, when the platform has one.")


class FoodFacts(_Out):
    """What the recipe's catalog-linked ingredients contain. Lines not linked to the catalog
    add nothing, so treat this as a guide, not a guarantee."""

    allergens: list[str] = Field(
        default=[], description="Allergen codes from /v1/taxonomy/allergens."
    )
    diet_level: Literal["vegan", "vegetarian", "pescatarian", "omnivore"] | None = Field(
        default=None, description="The strictest diet the recipe fits. Null: not worked out yet."
    )
    kosher_class: Literal["parve", "dairy", "meat", "meat_and_dairy", "not_kosher"] | None = Field(
        default=None, description="Null: not worked out yet."
    )


class RecipeDocument(_Out):
    id: uuid.UUID
    version: int = Field(description="Send as `If-Match` when saving.")
    slug: str
    title: str
    description: str | None
    language: str
    cover: MediaRef | None
    gallery: list[MediaRef]
    servings: Servings
    times: Times
    difficulty: Difficulty | None
    cuisine: TaxonomyRef | None
    categories: list[TaxonomyRef]
    tags: list[str]
    dietary_flags: list[str]
    food: FoodFacts = Field(default_factory=FoodFacts)
    ingredient_sections: list[IngredientSection]
    step_sections: list[StepSection]
    equipment: list[Equipment]
    tips: str | None
    links: list[RecipeLink] = []
    source: Source
    visibility: Visibility
    status: RecipeStatus
    author: UserSummary
    forked_from_id: uuid.UUID | None
    stats: Stats
    viewer: ViewerState
    scaling: Scaling | None = None
    published_at: datetime | None
    created_at: datetime
    updated_at: datetime


class RecipeSaveResult(RecipeDocument):
    id_map: dict[str, uuid.UUID] = Field(
        default={}, description="Temporary client ids mapped to the ids the server assigned."
    )


class RecipeSummary(_Out):
    id: uuid.UUID
    slug: str
    title: str
    description: str | None
    cover: MediaRef | None
    total_minutes: int | None
    difficulty: Difficulty | None
    status: RecipeStatus
    visibility: Visibility
    author: UserSummary
    stats: Stats
    food: FoodFacts = Field(default_factory=FoodFacts)
    published_at: datetime | None
    updated_at: datetime


class IngredientMatch(_Out):
    recipe: RecipeSummary
    matched: list[str] = Field(description="Which of your ingredients the recipe uses.")
    missing_count: int = Field(description="Required ingredient lines you did not list.")
    total_count: int = Field(description="Required ingredient lines in the recipe.")


class Revision(_Out):
    revision_number: int
    created_at: datetime


class RevisionDetail(Revision):
    snapshot: RecipeDocument


# ── Parsing helpers ────────────────────────────────────────────────────────


class ParseIngredientsIn(_In):
    text: Annotated[str, StringConstraints(min_length=1, max_length=20_000)]


class ParsedIngredient(_Out):
    section: str | None = Field(
        default=None, description='Section title from a header line such as "לרוטב:" or "# Glaze".'
    )
    raw_text: str
    quantity: Quantity | None
    unit_code: str | None
    name: str
    note: str | None
    optional: bool
    confidence: float
    ingredient: IngredientRef | None = Field(
        default=None, description="The catalog item this line names, when it is clear."
    )


class ParseTimersIn(_In):
    text: Annotated[str, StringConstraints(min_length=1, max_length=2000)]


class DetectedTimer(_Out):
    duration_seconds: int
    max_seconds: int | None
    start: int
    end: int
    text: str
