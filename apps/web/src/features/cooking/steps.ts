import type { IngredientLine, RecipeDocument, Schemas, Timer } from "@crispai/api-client";

export interface CookingStep {
  id: string;
  number: number;
  text: string;
  sectionTitle: string | null;
  timers: Timer[];
  temperatureC: string | null;
  temperatureF: string | null;
  /** The author's own time for the step, and what it counts towards. */
  time: { minutes: number; kind: "prep" | "cook" | "rest" } | null;
  /** Ingredients linked to this step, in recipe order, with scaled display text. */
  ingredients: IngredientLine[];
  /** A photo or short video that shows the step. */
  media: Schemas["MediaRef"] | null;
}

/** Flattens step sections into one sequence for the pager. */
export function cookingSteps(recipe: RecipeDocument): CookingStep[] {
  const byId = new Map(
    recipe.ingredient_sections.flatMap((s) => s.items).map((item) => [item.id, item] as const),
  );
  const steps: CookingStep[] = [];
  for (const section of recipe.step_sections) {
    for (const step of section.steps) {
      steps.push({
        id: step.id,
        number: steps.length + 1,
        text: step.text,
        sectionTitle: section.title,
        timers: step.timers,
        temperatureC: step.temperature_c,
        temperatureF: step.temperature_f,
        time:
          step.minutes && step.time_kind ? { minutes: step.minutes, kind: step.time_kind } : null,
        ingredients: step.ingredient_ids
          .map((id) => byId.get(id))
          .filter((i): i is IngredientLine => i !== undefined),
        media: step.media ?? null,
      });
    }
  }
  return steps;
}
