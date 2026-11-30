import type { RecipeDocument } from "@crispai/api-client";

/** A small but complete recipe document, shaped exactly like the API response. */
export function recipeFixture(overrides: Partial<RecipeDocument> = {}): RecipeDocument {
  const author = {
    id: "u1",
    handle: "noa_cooks",
    display_name: "Noa Cohen",
    avatar_url: null,
    is_verified_creator: true,
  };
  const line = (id: string, display: string, optional = false) => ({
    id,
    quantity: { min: "1", max: null },
    unit: null,
    unit_text: null,
    name: display,
    note: null,
    optional,
    raw_text: display,
    ingredient_id: null,
    parse_confidence: 1,
    display,
  });
  return {
    id: "01a22dbe-ae09-7489-a4d7-ed12fba14604",
    version: 3,
    slug: "shakshuka",
    title: "Shakshuka",
    description: "Eggs in tomato sauce.",
    language: "en",
    cover: null,
    gallery: [],
    servings: { amount: "4", unit: "servings" },
    times: { prep_minutes: 10, cook_minutes: 85, rest_minutes: null, total_minutes: 95 },
    difficulty: "easy",
    cuisine: { id: "c1", slug: "israeli", name: "Israeli" },
    categories: [{ id: "k1", slug: "breakfast", name: "Breakfast" }],
    tags: ["eggs"],
    dietary_flags: ["vegetarian"],
    ingredient_sections: [
      {
        id: "s1",
        title: null,
        items: [
          line("i1", "2 tbsp olive oil"),
          line("i2", "800 g tomatoes"),
          line("i3", "6 eggs"),
          line("i4", "parsley", true),
        ],
      },
    ],
    step_sections: [
      {
        id: "t1",
        title: null,
        steps: [
          {
            id: "st1",
            text: "Heat the oil and simmer the tomatoes 10 minutes.",
            media: null,
            temperature_c: null,
            temperature_f: null,
            timers: [{ id: "tm1", label: "Simmer", duration_seconds: 600 }],
            ingredient_ids: ["i1", "i2"],
          },
          {
            id: "st2",
            text: "Crack in the eggs, cover, cook 6 minutes.",
            media: null,
            temperature_c: null,
            temperature_f: null,
            timers: [{ id: "tm2", label: null, duration_seconds: 360 }],
            ingredient_ids: ["i3"],
          },
        ],
      },
      {
        id: "t2",
        title: "To serve",
        steps: [
          {
            id: "st3",
            text: "Sprinkle with parsley.",
            media: null,
            temperature_c: null,
            temperature_f: null,
            timers: [],
            ingredient_ids: ["i4"],
          },
        ],
      },
    ],
    equipment: [{ name: "Skillet", equipment_id: null }],
    tips: null,
    source: { type: "original", url: null, name: null },
    visibility: "public",
    status: "published",
    author,
    forked_from_id: null,
    stats: {
      likes: 0,
      saves: 0,
      comments: 0,
      cooked: 0,
      forks: 0,
      rating_avg: null,
      rating_count: 0,
    },
    viewer: { can_edit: false, liked: false, saved: false, rating: null },
    scaling: null,
    published_at: "2026-11-30T10:00:00Z",
    created_at: "2026-11-30T09:00:00Z",
    updated_at: "2026-11-30T10:00:00Z",
    ...overrides,
  } as RecipeDocument;
}
