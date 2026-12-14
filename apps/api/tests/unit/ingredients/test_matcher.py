import pytest

from app.modules.ingredients.catalog import ALLERGENS, CATEGORIES, load_catalog
from app.modules.ingredients.domain.matcher import IndexItem, IngredientIndex, normalize
from app.modules.ingredients.service import IMAGE_NAME, available_images
from app.modules.recipes.domain.units import UNITS_BY_CODE


def catalog_index() -> IngredientIndex[str]:
    return IngredientIndex(
        IndexItem(
            key=e.slug,
            parent=e.parent,
            name=e.names["he"],
            primary=tuple(e.names.values()),
            texts=(*e.names.values(), *e.plurals.values(), *e.aliases),
        )
        for e in load_catalog()
    )


INDEX = catalog_index()


@pytest.mark.parametrize(
    ("text", "expected"),
    [
        ("Shakshuka, Café!", "shakshuka cafe"),
        ("עַגְבָנִיָּה", "עגבניה"),  # niqqud and doubled yod
        ("עגבנייה", "עגבניה"),
        ("צ׳ילי", "צ'ילי"),
        ('תפו"א', 'תפו"א'),
        ('"quoted"', "quoted"),
        ("  olive_oil  ", "olive oil"),
    ],
)
def test_normalize(text: str, expected: str) -> None:
    assert normalize(text) == expected


@pytest.mark.parametrize(
    ("line", "slug"),
    [
        ("ביצים", "egg"),
        ("קמח לבן מנופה", "flour"),
        ("קמח חיטה", "wheat_flour"),
        ("בצל גדול קצוץ דק", "onion"),
        ("שמן זית", "olive_oil"),  # the longer name wins over "שמן"
        ("קמח תפוחי אדמה", "potato_starch"),
        ("מיץ לימון", "lemon_juice"),
        ("עגבניות שרי", "cherry_tomato"),
        ("עגבנייה", "tomato"),
        ("עגבניה", "tomato"),
        ("והבצל", "onion"),  # prefix letters
        ('תפו"א', "potato"),
        ("all-purpose flour", "flour"),
        ("Eggs", "egg"),
        ("fresh basil leaves", "basil"),
        ("שוקולד מריר 70%", "chocolate"),
    ],
)
def test_match_catalog_lines(line: str, slug: str) -> None:
    match = INDEX.match(line)
    assert match is not None
    assert match.key == slug


def test_whole_name_is_surer_than_part_of_a_line() -> None:
    whole, part, stripped = INDEX.match("קמח"), INDEX.match("קמח מנופה"), INDEX.match("והקמח")
    assert whole
    assert part
    assert stripped
    assert whole.confidence == 1.0
    assert part.confidence == 0.9
    assert stripped.confidence == 0.95


@pytest.mark.parametrize("line", ["מלח ופלפל", "משהו לא קשור", "", "   ", "קמך"])
def test_no_match_when_unclear(line: str) -> None:
    assert INDEX.match(line) is None


def test_two_kinds_of_one_family_link_to_the_family() -> None:
    index = IngredientIndex(
        [
            IndexItem(key="oil", texts=("oil",)),
            IndexItem(key="olive", texts=("olive oil",), parent="oil"),
            IndexItem(key="canola", texts=("canola oil",), parent="oil"),
            IndexItem(key="salt", texts=("salt",)),
        ]
    )
    match = index.match("olive oil or canola oil")
    assert match is not None
    assert (match.key, match.confidence) == ("oil", 0.7)
    assert index.match("salt or olive oil") is not None  # "olive oil" is longer
    assert index.match("salt and pepper") is not None
    assert index.match("olive oil") == index.match("Olive Oil")


def test_close_spelling_links_to_the_family() -> None:
    match = INDEX.match("עגבנית")
    assert match is not None
    assert match.key == "tomato"
    assert match.confidence < 0.9


def test_search_ranks_names_before_aliases() -> None:
    assert INDEX.search("גבינ", 3)[0] == "cheese"
    assert INDEX.search("flo", 1) == ["flour"]
    assert INDEX.search("קמ", 1) == ["flour"]
    assert INDEX.search("", 5) == []
    assert len(INDEX.search("ש", 7)) == 7


def test_shipped_catalog_is_consistent() -> None:
    entries = load_catalog()
    slugs = [e.slug for e in entries]
    assert len(slugs) == len(set(slugs)) > 250
    for e in entries:
        assert e.names.keys() == {"he", "en"}, e.slug
        assert e.category in CATEGORIES, e.slug
        assert e.parent is None or e.parent in slugs, e.slug
        assert e.unit is None or e.unit in UNITS_BY_CODE, e.slug
        assert set(e.allergens) <= ALLERGENS.keys(), e.slug
    # Every name points at exactly one item, or matching would be a coin toss.
    owners: dict[str, set[str]] = {}
    for e in entries:
        for text in (*e.names.values(), *e.plurals.values(), *e.aliases):
            owners.setdefault(normalize(text), set()).add(e.slug)
    clashes = {text: s for text, s in owners.items() if len(s) > 1}
    assert clashes == {}


def test_every_drawing_belongs_to_the_catalog() -> None:
    slugs = {entry.slug for entry in load_catalog()}
    drawings = set(available_images())
    assert all(IMAGE_NAME.match(name) for name in drawings)
    assert {f"category-{code}" for code in CATEGORIES} <= drawings
    assert {name for name in drawings if not name.startswith("category-")} <= slugs
