from decimal import Decimal as D

import pytest

from app.modules.recipes.domain.ingredient_parser import (
    parse_ingredient_line,
    parse_ingredient_lines,
)
from app.modules.recipes.domain.quantities import Quantity

Q = Quantity

# (line, quantity, unit, name, note, optional)
CASES: list[tuple[str, Quantity | None, str | None, str, str | None, bool]] = [
    # ── English ──
    ("2 cups flour", Q(D(2)), "cup", "flour", None, False),
    ("2 cups of flour, sifted", Q(D(2)), "cup", "flour", "sifted", False),
    ("2–3 cups flour", Q(D(2), D(3)), "cup", "flour", None, False),
    ("1 1/2 tsp salt", Q(D("1.5")), "tsp", "salt", None, False),
    ("1½ Tbsp. olive oil", Q(D("1.5")), "tbsp", "olive oil", None, False),
    ("1 T sugar", Q(D(1)), "tbsp", "sugar", None, False),
    ("1 t vanilla", Q(D(1)), "tsp", "vanilla", None, False),
    ("200g butter, softened", Q(D(200)), "g", "butter", "softened", False),
    ("200 g butter (room temperature)", Q(D(200)), "g", "butter", "room temperature", False),
    ("3 eggs", Q(D(3)), None, "eggs", None, False),
    ("3 large eggs", Q(D(3)), None, "large eggs", None, False),
    ("1 (400 g) can chopped tomatoes", Q(D(1)), "can", "chopped tomatoes", "400 g", False),
    ("a pinch of salt", Q(D(1)), "pinch", "salt", None, False),
    ("half a cup milk", Q(D("0.5")), "cup", "milk", None, False),
    ("salt to taste", None, None, "salt", "to taste", False),
    ("Salt, to taste", None, None, "Salt", "to taste", False),
    ("fresh parsley (optional)", None, None, "fresh parsley", None, True),
    ("1 cup walnuts, chopped, optional", Q(D(1)), "cup", "walnuts", "chopped", True),
    ("2 fl oz cream", Q(D(2)), "fl_oz", "cream", None, False),
    ("1 lb ground beef", Q(D(1)), "lb", "ground beef", None, False),
    ("4 cloves garlic, minced", Q(D(4)), "clove", "garlic", "minced", False),
    ("- 1 kg potatoes", Q(D(1)), "kg", "potatoes", None, False),
    ("• 500 ml water", Q(D(500)), "ml", "water", None, False),
    ("a few basil leaves", None, None, "a few basil leaves", None, False),
    ("olive oil for serving", None, None, "olive oil", "for serving", False),
    # ── Hebrew ──
    ("2 כוסות קמח", Q(D(2)), "cup", "קמח", None, False),
    ("כוס סוכר", Q(D(1)), "cup", "סוכר", None, False),
    ("כוס וחצי סוכר", Q(D("1.5")), "cup", "סוכר", None, False),
    ("2 כוסות וחצי קמח", Q(D("2.5")), "cup", "קמח", None, False),
    ("חצי כוס שמן", Q(D("0.5")), "cup", "שמן", None, False),
    ("3 ביצים", Q(D(3)), None, "ביצים", None, False),
    ("200 גרם חמאה רכה", Q(D(200)), "g", "חמאה רכה", None, False),
    ("200 ג' שוקולד מריר, קצוץ", Q(D(200)), "g", "שוקולד מריר", "קצוץ", False),
    ('1 ק"ג תפוחי אדמה', Q(D(1)), "kg", "תפוחי אדמה", None, False),
    ('500 מ"ל מים', Q(D(500)), "ml", "מים", None, False),
    ("1 כפית מלח", Q(D(1)), "tsp", "מלח", None, False),
    ("2 כפות שמן זית", Q(D(2)), "tbsp", "שמן זית", None, False),
    ("קורט מלח", Q(D(1)), "pinch", "מלח", None, False),
    ("4 שיני שום", Q(D(4)), None, "שיני שום", None, False),
    ("מלח לפי הטעם", None, None, "מלח", "לפי הטעם", False),
    ("פטרוזיליה (לא חובה)", None, None, "פטרוזיליה", None, True),
    ("1-2 פלפלים חריפים", Q(D(1), D(2)), None, "פלפלים חריפים", None, False),
]


@pytest.mark.parametrize(("line", "quantity", "unit", "name", "note", "optional"), CASES)
def test_parse_ingredient_line(
    line: str,
    quantity: Quantity | None,
    unit: str | None,
    name: str,
    note: str | None,
    optional: bool,
) -> None:
    parsed = parse_ingredient_line(line)
    assert (parsed.quantity, parsed.unit_code, parsed.name, parsed.note, parsed.optional) == (
        quantity,
        unit,
        name,
        note,
        optional,
    )
    assert parsed.raw_text == line.strip()


def test_confidence_reflects_how_much_was_understood() -> None:
    assert parse_ingredient_line("2 cups flour").confidence == 1.0
    assert parse_ingredient_line("3 eggs").confidence == 0.85
    assert parse_ingredient_line("salt to taste").confidence == 0.7
    assert parse_ingredient_line("a few basil leaves").confidence == 0.5


def test_never_fails_and_keeps_raw_text() -> None:
    for line in ["!!!", "()", "2", "cups"]:
        parsed = parse_ingredient_line(line)
        assert parsed.name  # always has a display name
        assert parsed.raw_text == line.strip()


def test_parse_lines_skips_blank_lines() -> None:
    parsed = parse_ingredient_lines("2 cups flour\n\n  \n3 eggs\n")
    assert [p.name for p in parsed] == ["flour", "eggs"]


def test_paste_corpus_parse_rate() -> None:
    """Product AC: at least 90% of realistic lines get a quantity (and unit when present)."""
    corpus = [line for line, *_ in CASES]
    expected_with_quantity = [c for c in CASES if c[1] is not None]
    parsed_with_quantity = [
        c for c in expected_with_quantity if parse_ingredient_line(c[0]).quantity is not None
    ]
    assert len(corpus) >= 40
    assert len(parsed_with_quantity) / len(expected_with_quantity) >= 0.9


@pytest.mark.parametrize(
    ("line", "title"),
    [
        ("לרוטב:", "לרוטב"),
        ("לזיגוג :", "לזיגוג"),
        ("# Sauce", "Sauce"),
        ("## For the dough:", "For the dough"),
        ("For the glaze:", "For the glaze"),
        ("2 cups flour", None),
        ("salt to taste", None),
        ("Step 2:", None),  # digits: not a section title
        ("x" * 70 + ":", None),
        ("#", None),
    ],
)
def test_section_header(line: str, title: str | None) -> None:
    from app.modules.recipes.domain.ingredient_parser import section_header

    assert section_header(line) == title


def test_parse_ingredient_sections() -> None:
    from app.modules.recipes.domain.ingredient_parser import parse_ingredient_sections

    sections = parse_ingredient_sections(
        '1 ק"ג עוף\nמלח\n\nלרוטב:\n2 כפות סילאן\n1 כפית חרדל\n\n# לזיגוג\n100 גרם שוקולד'
    )
    assert [(s.title, [i.name for i in s.items]) for s in sections] == [
        (None, ["עוף", "מלח"]),
        ("לרוטב", ["סילאן", "חרדל"]),
        ("לזיגוג", ["שוקולד"]),
    ]
    only_headed = parse_ingredient_sections("For the dough:\n500 g flour")
    assert [s.title for s in only_headed] == ["For the dough"]
