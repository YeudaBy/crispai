from decimal import Decimal as D

import pytest

from app.modules.recipes.domain.quantities import Quantity
from app.modules.recipes.domain.scaling import (
    Amount,
    celsius_to_fahrenheit,
    scale_and_convert,
    scale_factor,
)
from app.modules.recipes.domain.units import MeasurementSystem

MET, IMP = MeasurementSystem.METRIC, MeasurementSystem.IMPERIAL


def A(q: str | None, unit: str | None, q_max: str | None = None) -> Amount:  # noqa: N802
    if q is None:
        return Amount(None, unit)
    return Amount(Quantity(D(q), D(q_max) if q_max else None), unit)


@pytest.mark.parametrize(
    ("amount", "factor", "system", "expected"),
    [
        # Scaling only (keeps the author's unit, rounds sensibly)
        (A("200", "g"), "2", None, A("400", "g")),
        (A("200", "g"), "0.5", None, A("100", "g")),
        (A("750", "g"), "2", None, A("1.5", "kg")),
        (A("3", "piece"), "0.5", None, A("1.5", "piece")),
        (A("3", None), "0.5", None, A("1.5", None)),
        (A("1", "cup"), "1.5", None, A("1.5", "cup")),
        (A("1", "tsp"), "3", None, A("1", "tbsp")),
        (A("1", "tsp"), "4", None, A("4", "tsp")),  # 1⅓ tbsp is not a clean measure
        (A("1", "tbsp"), "4", None, A("0.25", "cup")),
        (A("2", "tbsp"), "3", None, A("0.375", "cup")),
        (A("0.5", "cup"), "0.25", None, A("2", "tbsp")),
        (A("2", "cup", "3"), "2", None, A("4", "cup", "6")),
        (A(None, None), "2", None, A(None, None)),
        (A("1", "pinch"), "4", None, A("4", "pinch")),
        (A("1", "g"), "0.1", None, A("0.5", "g")),  # never rounds down to zero
        # Conversion
        (A("200", "g"), "1", IMP, A("7", "oz")),
        (A("500", "g"), "1", IMP, A("1.125", "lb")),
        (A("1", "lb"), "1", MET, A("455", "g")),
        (A("8", "oz"), "1", MET, A("225", "g")),
        (A("500", "ml"), "1", IMP, A("2.125", "cup")),
        (A("1", "l"), "1", IMP, A("4.125", "cup")),
        (A("2", "fl_oz"), "1", MET, A("60", "ml")),
        (A("1", "cup"), "1", MET, A("1", "cup")),  # cups are shared: kept
        (A("2", "tbsp"), "1", IMP, A("2", "tbsp")),
        (A("15", "ml"), "1", IMP, A("1", "tbsp")),
        (A("5", "ml"), "1", IMP, A("1", "tsp")),
        (A("2", "piece"), "1", IMP, A("2", "piece")),
        (A("1", "kg"), "1", MET, A("1", "kg")),
        # A viewer preference alone never touches amounts already in that system
        (A("112", "g"), "1", MET, A("112", "g")),
        (A("1500", "g"), "1", MET, A("1500", "g")),
        (A("1.3", "cup"), "1", IMP, A("1.3", "cup")),
        (A("3", "piece"), "1", MET, A("3", "piece")),
    ],
)
def test_scale_and_convert(
    amount: Amount, factor: str, system: MeasurementSystem | None, expected: Amount
) -> None:
    assert scale_and_convert(amount, D(factor), system) == expected


def test_scale_factor() -> None:
    assert scale_factor(D(4), D(6)) == D("1.5")
    with pytest.raises(ValueError, match="positive"):
        scale_factor(D(0), D(2))


@pytest.mark.parametrize(
    ("c", "f"), [("180", "355"), ("200", "390"), ("220", "430"), ("100", "210")]
)
def test_celsius_to_fahrenheit_rounds_to_oven_marks(c: str, f: str) -> None:
    assert celsius_to_fahrenheit(D(c)) == D(f)
