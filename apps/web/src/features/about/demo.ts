import { formatAmount, scaleAmount, UNITS } from "@/features/recipe/scaling";

/**
 * The servings demo on the about page. It runs the recipe page's own scaling rules, so what a
 * visitor sees here is what a real recipe does: grams become kilograms past 1000, and amounts
 * round to something you can measure.
 */
export type DemoIngredient = { amount: number; unit: string | null; name: string };

export const DEMO_BASE_SERVINGS = 4;
export const DEMO_MIN_SERVINGS = 1;
export const DEMO_MAX_SERVINGS = 12;

/** Shakshuka for four. */
export const DEMO_INGREDIENTS: readonly DemoIngredient[] = [
  { amount: 2, unit: "tbsp", name: "שמן זית" },
  { amount: 1, unit: null, name: "בצל" },
  { amount: 800, unit: "g", name: "עגבניות מרוסקות" },
  { amount: 1, unit: "tsp", name: "כמון" },
  { amount: 6, unit: null, name: "ביצים" },
];

export function clampServings(value: number): number {
  return Math.min(DEMO_MAX_SERVINGS, Math.max(DEMO_MIN_SERVINGS, Math.round(value)));
}

/** One ingredient line for this many servings, in Hebrew ("1.5 כפות שמן זית"). */
export function demoLine(item: DemoIngredient, servings: number): string {
  const factor = servings / DEMO_BASE_SERVINGS;
  const { amount, code } = scaleAmount({ min: item.amount, max: null }, item.unit, factor);
  const unit = code ? UNITS[code] : undefined;
  const parts = [formatAmount(amount)];
  if (unit) {
    const [singular, plural] = unit.names.he;
    parts.push(amount.min <= 1 ? singular : plural);
  }
  parts.push(item.name);
  return parts.join(" ");
}

/** m:ss for a number of seconds, never below 0:00. */
export function clock(seconds: number): string {
  const s = Math.max(0, Math.ceil(seconds));
  return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
}
