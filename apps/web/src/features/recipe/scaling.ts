import type { RecipeDocument } from "@crispai/api-client";

/**
 * Scales a recipe by servings in the browser, so changing servings needs no request.
 *
 * This is a port of the API's scaling rules (apps/api/app/modules/recipes/domain/
 * scaling.py, quantities.py and units.py): keep the author's unit, move to a bigger or
 * smaller unit of the same system when the number gets unwieldy, and round to amounts a
 * cook can measure. The page starts from the document the API sent, which is already in
 * the viewer's measurement system, so nothing here converts between systems.
 * Keep the unit table below in step with units.py.
 */

type Dimension = "mass" | "volume" | "count" | "other";
type System = "metric" | "imperial" | "both";
type Names = Record<"en" | "he", [singular: string, plural: string]>;
type Unit = { dimension: Dimension; system: System; toBase: number | null; names: Names };

const u = (
  dimension: Dimension,
  system: System,
  toBase: number | null,
  en: [string, string],
  he: [string, string],
): Unit => ({ dimension, system, toBase, names: { en, he } });

export const UNITS: Record<string, Unit> = {
  mg: u("mass", "metric", 0.001, ["mg", "mg"], ['מ"ג', 'מ"ג']),
  g: u("mass", "metric", 1, ["g", "g"], ["גרם", "גרם"]),
  kg: u("mass", "metric", 1000, ["kg", "kg"], ['ק"ג', 'ק"ג']),
  oz: u("mass", "imperial", 28.349523125, ["oz", "oz"], ["אונקיה", "אונקיות"]),
  lb: u("mass", "imperial", 453.59237, ["lb", "lb"], ["ליברה", "ליברות"]),
  ml: u("volume", "metric", 1, ["ml", "ml"], ['מ"ל', 'מ"ל']),
  l: u("volume", "metric", 1000, ["l", "l"], ["ליטר", "ליטרים"]),
  tsp: u("volume", "both", 5, ["tsp", "tsp"], ["כפית", "כפיות"]),
  tbsp: u("volume", "both", 15, ["tbsp", "tbsp"], ["כף", "כפות"]),
  cup: u("volume", "both", 240, ["cup", "cups"], ["כוס", "כוסות"]),
  fl_oz: u(
    "volume",
    "imperial",
    29.5735295625,
    ["fl oz", "fl oz"],
    ["אונקיית נוזל", "אונקיות נוזל"],
  ),
  pint: u("volume", "imperial", 473.176473, ["pint", "pints"], ["פיינט", "פיינטים"]),
  quart: u("volume", "imperial", 946.352946, ["quart", "quarts"], ["קווארט", "קווארטים"]),
  gallon: u("volume", "imperial", 3785.411784, ["gallon", "gallons"], ["גלון", "גלונים"]),
  piece: u("count", "both", null, ["piece", "pieces"], ["יחידה", "יחידות"]),
  clove: u("count", "both", null, ["clove", "cloves"], ["שן", "שיניים"]),
  slice: u("count", "both", null, ["slice", "slices"], ["פרוסה", "פרוסות"]),
  can: u("count", "both", null, ["can", "cans"], ["פחית", "פחיות"]),
  package: u("count", "both", null, ["package", "packages"], ["חבילה", "חבילות"]),
  bunch: u("count", "both", null, ["bunch", "bunches"], ["צרור", "צרורות"]),
  pinch: u("other", "both", null, ["pinch", "pinches"], ["קורט", "קורטים"]),
  dash: u("other", "both", null, ["dash", "dashes"], ["מעט", "מעט"]),
  handful: u("other", "both", null, ["handful", "handfuls"], ["חופן", "חופנים"]),
};

type Amount = { min: number; max: number | null };
type Line = RecipeDocument["ingredient_sections"][number]["items"][number];

/** Drops float noise: 0.30000000000000004 -> 0.3. */
const tidy = (value: number) => Number(value.toFixed(6));

function roundStep(code: string | null): number {
  switch (code) {
    case "kg":
    case "l":
      return 0.05;
    case "tsp":
    case "tbsp":
    case "cup":
    case "lb":
      return 0.125;
    case "mg":
      return 1;
    default:
      return 0.25; // oz, fl oz, pieces, cans, pinches and lines with no unit
  }
}

export function roundValue(value: number, code: string | null): number {
  let step = roundStep(code);
  if (code === "g" || code === "ml") step = value < 10 ? 0.5 : value < 50 ? 1 : 5;
  // Half up, with a nudge so 2.4999999 from float maths still rounds like 2.5.
  const rounded = tidy(Math.floor(value / step + 0.5 + 1e-9) * step);
  return rounded === 0 && value > 0 ? step : rounded; // never round a real amount to nothing
}

function roundAmount(amount: Amount, code: string | null): Amount {
  const min = roundValue(amount.min, code);
  const max = amount.max === null ? null : roundValue(amount.max, code);
  return { min, max: max !== null && max > min ? max : null };
}

/** Prefer the largest cup or spoon measure that gives a clean amount (3 tsp -> 1 tbsp). */
function bestSpoonOrCup(baseMl: number): string {
  for (const [code, minimum, step] of [
    ["cup", 0.25, 0.125],
    ["tbsp", 1, 0.5],
  ] as const) {
    const value = baseMl / UNITS[code]!.toBase!;
    const steps = value / step;
    if (value >= minimum && Math.abs(steps - Math.round(steps)) < 0.05) return code;
  }
  if (baseMl >= 60) return "cup";
  if (baseMl >= 45) return "tbsp"; // "4 tsp" reads better than "1⅜ tbsp"
  return "tsp";
}

function bestUnit(code: string, unit: Unit, value: number): string {
  const base = value * unit.toBase!;
  if (unit.dimension === "mass") {
    if (unit.system === "imperial") return base >= 453.59237 ? "lb" : "oz";
    if (code === "mg" && base < 1) return code;
    return base >= 1000 ? "kg" : "g";
  }
  if (unit.system === "metric") return base >= 1000 ? "l" : "ml";
  return bestSpoonOrCup(base);
}

export function scaleAmount(
  amount: Amount,
  code: string | null,
  factor: number,
): { amount: Amount; code: string | null } {
  const scaled = {
    min: amount.min * factor,
    max: amount.max === null ? null : amount.max * factor,
  };
  const unit = code ? UNITS[code] : undefined;
  if (
    !code ||
    !unit ||
    unit.toBase === null ||
    unit.dimension === "count" ||
    unit.dimension === "other"
  ) {
    return { amount: roundAmount(scaled, code), code };
  }
  const best = bestUnit(code, unit, scaled.min);
  const ratio = unit.toBase / UNITS[best]!.toBase!;
  const converted = {
    min: scaled.min * ratio,
    max: scaled.max === null ? null : scaled.max * ratio,
  };
  return { amount: roundAmount(converted, best), code: best };
}

const FRACTIONS: [number, string][] = [
  [1 / 8, "⅛"],
  [1 / 4, "¼"],
  [1 / 3, "⅓"],
  [3 / 8, "⅜"],
  [1 / 2, "½"],
  [5 / 8, "⅝"],
  [2 / 3, "⅔"],
  [3 / 4, "¾"],
  [7 / 8, "⅞"],
];

/** 1.5 -> "1½", 0.25 -> "¼", 12.5 -> "12½", 0.15 -> "0.15". */
export function formatNumber(value: number): string {
  const whole = Math.trunc(value);
  const remainder = value - whole;
  if (Math.abs(remainder) < 1e-9) return String(whole);
  for (const [fraction, glyph] of FRACTIONS) {
    if (Math.abs(remainder - fraction) < 0.01) return whole ? `${whole}${glyph}` : glyph;
  }
  return String(tidy(value));
}

export function formatAmount(amount: Amount): string {
  const low = formatNumber(amount.min);
  return amount.max === null ? low : `${low}–${formatNumber(amount.max)}`;
}

function unitName(code: string, amount: Amount | null, locale: string, fallback: string): string {
  const unit = UNITS[code];
  if (!unit) return fallback;
  const [singular, plural] = locale === "he" ? unit.names.he : unit.names.en;
  return amount === null || (amount.max === null && amount.min <= 1) ? singular : plural;
}

function scaleLine(line: Line, factor: number, locale: string): Line {
  if (!line.quantity) return line;
  const original = {
    min: Number(line.quantity.min),
    max: line.quantity.max === null ? null : Number(line.quantity.max),
  };
  const { amount, code } = scaleAmount(original, line.unit?.code ?? null, factor);
  const unit =
    code && line.unit ? { code, name: unitName(code, amount, locale, line.unit.name) } : line.unit;
  const parts = [formatAmount(amount)];
  if (unit) parts.push(unit.name);
  else if (line.unit_text) parts.push(line.unit_text);
  parts.push(line.name);
  const text = parts.join(" ");
  return {
    ...line,
    quantity: { min: String(amount.min), max: amount.max === null ? null : String(amount.max) },
    unit,
    display: line.note ? `${text}, ${line.note}` : text,
  };
}

/** The recipe at `servings`, computed from the document the API sent. */
export function scaleRecipe(recipe: RecipeDocument, servings: number): RecipeDocument {
  const base = Number(recipe.servings.amount);
  if (!(base > 0) || !(servings > 0) || servings === base) return recipe;
  const factor = servings / base;
  return {
    ...recipe,
    servings: { ...recipe.servings, amount: String(servings) },
    ingredient_sections: recipe.ingredient_sections.map((section) => ({
      ...section,
      items: section.items.map((line) => scaleLine(line, factor, recipe.language)),
    })),
  };
}
