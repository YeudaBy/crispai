import type { RecipeDocument } from "@crispai/api-client";

import { isoDuration } from "./format";

/** schema.org/Recipe for rich results (product-spec §3). */
export function recipeJsonLd(doc: RecipeDocument, url: string): Record<string, unknown> {
  const lines = doc.ingredient_sections.flatMap((s) => s.items.map((i) => i.display));
  const steps = doc.step_sections.flatMap((s) => s.steps);
  return {
    "@context": "https://schema.org",
    "@type": "Recipe",
    name: doc.title,
    ...(doc.description ? { description: doc.description } : {}),
    ...(doc.cover?.url ? { image: [doc.cover.url] } : {}),
    url,
    inLanguage: doc.language,
    author: { "@type": "Person", name: doc.author.display_name },
    ...(doc.published_at ? { datePublished: doc.published_at } : {}),
    ...(isoDuration(doc.times.prep_minutes)
      ? { prepTime: isoDuration(doc.times.prep_minutes) }
      : {}),
    ...(isoDuration(doc.times.cook_minutes)
      ? { cookTime: isoDuration(doc.times.cook_minutes) }
      : {}),
    ...(isoDuration(doc.times.total_minutes)
      ? { totalTime: isoDuration(doc.times.total_minutes) }
      : {}),
    recipeYield: `${Number(doc.servings.amount)} ${doc.servings.unit}`,
    ...(doc.categories.length ? { recipeCategory: doc.categories.map((c) => c.name) } : {}),
    ...(doc.cuisine ? { recipeCuisine: doc.cuisine.name } : {}),
    ...(doc.tags.length ? { keywords: doc.tags.join(", ") } : {}),
    recipeIngredient: lines,
    recipeInstructions: steps.map((step, i) => ({
      "@type": "HowToStep",
      position: i + 1,
      text: step.text,
      ...(step.media?.url ? { image: step.media.url } : {}),
    })),
    ...(doc.stats.rating_count > 0 && doc.stats.rating_avg
      ? {
          aggregateRating: {
            "@type": "AggregateRating",
            ratingValue: Number(doc.stats.rating_avg),
            ratingCount: doc.stats.rating_count,
          },
        }
      : {}),
  };
}

/** Safe for a <script type="application/ld+json"> (no "</script>" breakouts). */
export function serializeJsonLd(data: unknown): string {
  return JSON.stringify(data).replace(/</g, "\\u003c");
}
