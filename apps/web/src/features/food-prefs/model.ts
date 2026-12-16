import type { Schemas } from "@crispai/api-client";

export type FoodPreferences = Schemas["FoodPreferences"];
export type FoodFacts = Schemas["FoodFacts"];
export type Diet = FoodPreferences["diet"];
export type Kosher = FoodPreferences["kosher"];

export const DIETS: Diet[] = ["omnivore", "pescatarian", "vegetarian", "vegan"];
export const KOSHER: Kosher[] = ["none", "kosher", "kosher_separate"];
/** What a new person sees chosen before they touch anything (Yeuda, Dec 16). */
export const DEFAULT_KOSHER: Kosher = "kosher";

/** Diet levels each diet can eat. Mirrors the API's DIET_ALLOWS. */
const DIET_ALLOWS: Record<Diet, ReadonlySet<NonNullable<FoodFacts["diet_level"]>>> = {
  vegan: new Set(["vegan"]),
  vegetarian: new Set(["vegan", "vegetarian"]),
  pescatarian: new Set(["vegan", "vegetarian", "pescatarian"]),
  omnivore: new Set(["vegan", "vegetarian", "pescatarian", "omnivore"]),
};

export type Conflict =
  | { kind: "allergen"; code: string }
  | { kind: "diet"; diet: Diet }
  | { kind: "kosher"; reason: "not_kosher" | "meat_and_dairy" };

/** Shellfish only makes sense to ask about when the kitchen isn't kosher. */
export function allergenEnabled(code: string, kosher: Kosher): boolean {
  return code !== "shellfish" || kosher === "none";
}

/** True when the person chose something that can rule a recipe out. */
export function hasPreferences(
  prefs: FoodPreferences | null | undefined,
): prefs is FoodPreferences {
  return (
    !!prefs && (prefs.diet !== "omnivore" || prefs.kosher !== "none" || prefs.allergens.length > 0)
  );
}

/**
 * Why this recipe may not suit them, from its catalog-linked ingredients. Empty when it fits,
 * when nothing is chosen, or when the recipe's facts aren't worked out yet.
 */
export function conflicts(
  food: FoodFacts | undefined,
  prefs: FoodPreferences | null | undefined,
): Conflict[] {
  if (!food || !hasPreferences(prefs)) return [];
  const found: Conflict[] = [];
  const mine = new Set(prefs.allergens);
  for (const code of food.allergens ?? []) {
    if (mine.has(code)) found.push({ kind: "allergen", code });
  }
  if (food.diet_level && !DIET_ALLOWS[prefs.diet].has(food.diet_level)) {
    found.push({ kind: "diet", diet: prefs.diet });
  }
  if (prefs.kosher !== "none" && food.kosher_class === "not_kosher") {
    found.push({ kind: "kosher", reason: "not_kosher" });
  } else if (prefs.kosher === "kosher_separate" && food.kosher_class === "meat_and_dairy") {
    found.push({ kind: "kosher", reason: "meat_and_dairy" });
  }
  return found;
}

/** Reads the choices a food-preferences form sent. Unknown values fall back to defaults. */
export function preferencesFromForm(form: FormData): {
  diet: Diet;
  kosher: Kosher;
  allergens: string[];
  hide_unsuitable: boolean;
} {
  const diet = String(form.get("diet") ?? "");
  const kosher = String(form.get("kosher") ?? "");
  const safeKosher = (KOSHER as string[]).includes(kosher) ? (kosher as Kosher) : "none";
  return {
    diet: (DIETS as string[]).includes(diet) ? (diet as Diet) : "omnivore",
    kosher: safeKosher,
    allergens: form
      .getAll("allergens")
      .map(String)
      .filter((code) => allergenEnabled(code, safeKosher)),
    hide_unsuitable: form.get("hide_unsuitable") === "on",
  };
}
