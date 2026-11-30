"""Scaling by servings and converting between metric and imperial.

Rules:
- Scaling multiplies quantities and keeps the author's unit, except that it moves to a
  bigger/smaller unit of the same system when the number gets unwieldy (1500 g -> 1.5 kg).
- Converting to another system only touches units that belong to the *other* system;
  spoons and cups are shared and kept as is.
- Count units (pieces, cans) and unparsed lines are scaled but never converted.
- Results are rounded to values a cook can measure.
"""

from dataclasses import dataclass
from decimal import ROUND_HALF_UP, Decimal

from app.modules.recipes.domain.quantities import Quantity, clean_decimal
from app.modules.recipes.domain.units import (
    UNITS_BY_CODE,
    Dimension,
    MeasurementSystem,
    Unit,
    UnitSystem,
)

_EIGHTH = Decimal("0.125")
_QUARTER = Decimal("0.25")


@dataclass(frozen=True, slots=True)
class Amount:
    quantity: Quantity | None
    unit_code: str | None


def scale_factor(base_servings: Decimal, target_servings: Decimal) -> Decimal:
    if base_servings <= 0 or target_servings <= 0:
        raise ValueError("servings must be positive")
    return target_servings / base_servings


def scale_and_convert(
    amount: Amount, factor: Decimal, system: MeasurementSystem | None = None
) -> Amount:
    if amount.quantity is None:
        return amount
    unit = UNITS_BY_CODE.get(amount.unit_code) if amount.unit_code else None
    if factor == 1 and _already_in(unit, system):
        return amount  # nothing to scale or convert: keep the author's exact amount
    quantity = amount.quantity.scaled(factor)

    if unit is None or not unit.convertible:
        return Amount(_round_quantity(quantity, unit), amount.unit_code)

    target_system = _target_system(unit, system)
    best = _best_unit(unit, quantity.min, target_system)
    converted = _convert(quantity, unit, best)
    return Amount(_round_quantity(converted, best), best.code)


def _already_in(unit: Unit | None, system: MeasurementSystem | None) -> bool:
    if unit is None or not unit.convertible or system is None:
        return True
    return unit.system in (UnitSystem.BOTH, UnitSystem(system.value))


def _target_system(unit: Unit, requested: MeasurementSystem | None) -> UnitSystem:
    if requested is None or unit.system is UnitSystem.BOTH:
        return unit.system
    return UnitSystem(requested.value)


def _convert(quantity: Quantity, source: Unit, target: Unit) -> Quantity:
    if source.code == target.code:
        return quantity
    return quantity.scaled(_to_base(source) / _to_base(target))


def _to_base(unit: Unit) -> Decimal:
    if unit.to_base is None:
        raise ValueError(f"unit {unit.code!r} is not convertible")
    return unit.to_base


def _base_amount(unit: Unit, value: Decimal) -> Decimal:
    return value * _to_base(unit)


def _best_unit(unit: Unit, value: Decimal, system: UnitSystem) -> Unit:
    base = _base_amount(unit, value)
    if unit.dimension is Dimension.MASS:
        if system is UnitSystem.IMPERIAL:
            return UNITS_BY_CODE["lb" if base >= Decimal("453.59237") else "oz"]
        if unit.code == "mg" and base < 1:
            return unit
        return UNITS_BY_CODE["kg" if base >= 1000 else "g"]

    # Volume
    if system in (UnitSystem.BOTH, UnitSystem.IMPERIAL):
        return _best_spoon_or_cup(base)
    return UNITS_BY_CODE["l" if base >= 1000 else "ml"]


# (unit, minimum amount, measurable step) from largest to smallest.
_SPOON_CUP_LADDER = (("cup", Decimal("0.25"), _EIGHTH), ("tbsp", Decimal(1), Decimal("0.5")))


def _best_spoon_or_cup(base_ml: Decimal) -> Unit:
    """Prefer the largest cup/spoon measure that gives a clean amount (3 tsp -> 1 tbsp)."""
    for code, minimum, step in _SPOON_CUP_LADDER:
        unit = UNITS_BY_CODE[code]
        value = base_ml / _to_base(unit)
        if value >= minimum and abs(value / step - (value / step).to_integral()) < Decimal("0.05"):
            return unit
    if base_ml >= 60:
        return UNITS_BY_CODE["cup"]
    # Teaspoons stay readable up to 3 tbsp ("4 tsp" beats "1⅜ tbsp").
    if base_ml >= 45:
        return UNITS_BY_CODE["tbsp"]
    return UNITS_BY_CODE["tsp"]


def _round_value(value: Decimal, unit: Unit | None) -> Decimal:
    code = unit.code if unit else None
    if code in {"g", "ml"}:
        if value < 10:
            step = Decimal("0.5")
        elif value < 50:
            step = Decimal(1)
        else:
            step = Decimal(5)
    elif code in {"kg", "l"}:
        step = Decimal("0.05")
    elif code in {"tsp", "tbsp", "cup", "lb"}:
        step = _EIGHTH
    elif code in {"oz", "fl_oz"}:
        step = _QUARTER
    elif code == "mg":
        step = Decimal(1)
    else:
        step = _QUARTER  # pieces, cans, pinches, unparsed lines
    rounded = (value / step).quantize(Decimal(1), rounding=ROUND_HALF_UP) * step
    if rounded == 0 and value > 0:
        rounded = step  # never round a real amount down to nothing
    return clean_decimal(rounded)


def _round_quantity(quantity: Quantity, unit: Unit | None) -> Quantity:
    low = _round_value(quantity.min, unit)
    high = _round_value(quantity.max, unit) if quantity.max is not None else None
    if high is not None and high <= low:
        high = None
    return Quantity(low, high)


def celsius_to_fahrenheit(celsius: Decimal) -> Decimal:
    """Oven temperatures are rounded to the nearest 5 °F, as ovens are marked."""
    fahrenheit = celsius * 9 / 5 + 32
    return (fahrenheit / 5).quantize(Decimal(1), rounding=ROUND_HALF_UP) * 5
