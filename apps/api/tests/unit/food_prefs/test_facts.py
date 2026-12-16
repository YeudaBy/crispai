import pytest

from app.modules.food_prefs.facts import DietLevel, KosherClass, facts_for


@pytest.mark.parametrize(
    ("rows", "allergens", "diet", "kosher"),
    [
        ([], (), DietLevel.VEGAN, KosherClass.PARVE),
        ([("tomato", "vegetables", [])], (), DietLevel.VEGAN, KosherClass.PARVE),
        ([("honey", "sweeteners", [])], (), DietLevel.VEGETARIAN, KosherClass.PARVE),
        ([("egg", "eggs", ["egg"])], ("egg",), DietLevel.VEGETARIAN, KosherClass.PARVE),
        (
            [("flour", "grains", ["gluten"]), ("butter", "dairy", ["dairy"])],
            ("dairy", "gluten"),
            DietLevel.VEGETARIAN,
            KosherClass.DAIRY,
        ),
        ([("salmon", "fish", ["fish"])], ("fish",), DietLevel.PESCATARIAN, KosherClass.PARVE),
        (
            [("shrimp", "fish", ["shellfish"])],
            ("shellfish",),
            DietLevel.PESCATARIAN,
            KosherClass.NOT_KOSHER,
        ),
        ([("chicken", "poultry", [])], (), DietLevel.OMNIVORE, KosherClass.MEAT),
        (
            [("chicken", "poultry", []), ("butter", "dairy", ["dairy"])],
            ("dairy",),
            DietLevel.OMNIVORE,
            KosherClass.MEAT_AND_DAIRY,
        ),
        ([("bacon", "meat", [])], (), DietLevel.OMNIVORE, KosherClass.NOT_KOSHER),
        # Gelatin rules out vegetarians, but isn't meat for kashrut.
        ([("gelatin", "baking", [])], (), DietLevel.OMNIVORE, KosherClass.PARVE),
    ],
)
def test_facts_for(
    rows: list[tuple[str, str, list[str]]],
    allergens: tuple[str, ...],
    diet: DietLevel,
    kosher: KosherClass,
) -> None:
    facts = facts_for(rows)
    assert (facts.allergens, facts.diet_level, facts.kosher_class) == (allergens, diet, kosher)
