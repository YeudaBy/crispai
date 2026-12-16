import type { CSSProperties } from "react";

/**
 * Each category gets its own color, so the category tiles read as a set of distinct places to go
 * rather than a row of grey circles. The tile mixes this hue into the surface for its background
 * and into the ink for its icon (see the hue-tile utilities in globals.css), so one value works
 * in light and dark mode. Contrast is checked in category-hue.test.ts.
 */
export const CATEGORY_HUES: Record<string, string> = {
  all: "#b5381f",
  breakfast: "#b8800f",
  main: "#b5381f",
  soup: "#c4622d",
  salad: "#5e7f2e",
  baking: "#a9772e",
  dessert: "#b2456e",
  side: "#7d7a2a",
  snack: "#8a5a9e",
  sauce: "#c0392b",
  drink: "#2f7f86",
};

const FALLBACK = "#8a6a4a";

export function categoryHue(slug: string): string {
  return CATEGORY_HUES[slug] ?? FALLBACK;
}

/** The inline style that hands a tile its category's hue. */
export function hueStyle(slug: string): CSSProperties {
  return { "--h": categoryHue(slug) } as CSSProperties;
}
