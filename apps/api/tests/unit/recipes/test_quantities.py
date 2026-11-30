from decimal import Decimal as D

import pytest

from app.modules.recipes.domain.quantities import (
    Quantity,
    format_number,
    format_quantity,
    parse_quantity,
)


@pytest.mark.parametrize(
    ("text", "expected"),
    [
        ("2", Quantity(D(2))),
        ("1.5", Quantity(D("1.5"))),
        ("1,5", Quantity(D("1.5"))),
        ("1/2", Quantity(D("0.5"))),
        ("1 1/2", Quantity(D("1.5"))),
        ("½", Quantity(D("0.5"))),
        ("1½", Quantity(D("1.5"))),
        ("1 ½", Quantity(D("1.5"))),
        ("⅓", Quantity(D("0.333"))),
        ("2-3", Quantity(D(2), D(3))),
        ("2–3", Quantity(D(2), D(3))),
        ("2 to 3", Quantity(D(2), D(3))),
        ("2 עד 3", Quantity(D(2), D(3))),
        ("½-1", Quantity(D("0.5"), D(1))),
        ("3-2", Quantity(D(3))),  # inverted range: keep the first number
    ],
)
def test_parse_quantity(text: str, expected: Quantity) -> None:
    assert parse_quantity(text) == expected


@pytest.mark.parametrize("text", ["", "abc", "0", "2 cups"])
def test_parse_quantity_rejects_non_quantities(text: str) -> None:
    assert parse_quantity(text) is None


@pytest.mark.parametrize(
    ("value", "fractions", "expected"),
    [
        (D(2), True, "2"),
        (D("1.5"), True, "1½"),
        (D("0.25"), True, "¼"),
        (D("0.333"), True, "⅓"),
        (D("2.75"), True, "2¾"),
        (D("0.15"), True, "0.15"),
        (D("1.5"), False, "1.5"),
        (D("12.50"), False, "12.5"),
        (D("100"), False, "100"),
    ],
)
def test_format_number(value: D, fractions: bool, expected: str) -> None:
    assert format_number(value, fractions=fractions) == expected


def test_format_range() -> None:
    assert format_quantity(Quantity(D(2), D(3))) == "2–3"


@pytest.mark.parametrize(
    ("value", "expected"),
    [
        (D("800"), "800"),
        (D("800.000"), "800"),
        (D("1600"), "1600"),
        (D("1.500"), "1.5"),
        (D("0.250"), "0.25"),
    ],
)
def test_clean_decimal_never_uses_exponent_form(value: D, expected: str) -> None:
    from app.modules.recipes.domain.quantities import clean_decimal

    assert str(clean_decimal(value)) == expected
