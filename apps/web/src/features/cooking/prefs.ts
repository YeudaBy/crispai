export type CookTheme = "auto" | "light" | "dark" | "contrast";

export interface CookPrefs {
  fontSize: number;
  theme: CookTheme;
}

export const FONT_SIZES = [24, 28, 32, 40, 48] as const;
export const DEFAULT_PREFS: CookPrefs = { fontSize: 28, theme: "auto" };
export const PREFS_KEY = "crispai.cook.prefs";
const THEMES: readonly CookTheme[] = ["auto", "light", "dark", "contrast"];

export function parsePrefs(value: unknown): CookPrefs {
  if (typeof value !== "object" || value === null) return DEFAULT_PREFS;
  const v = value as Record<string, unknown>;
  return {
    fontSize: FONT_SIZES.includes(v.fontSize as never)
      ? (v.fontSize as number)
      : DEFAULT_PREFS.fontSize,
    theme: THEMES.includes(v.theme as CookTheme) ? (v.theme as CookTheme) : DEFAULT_PREFS.theme,
  };
}

export function stepFont(current: number, delta: 1 | -1): number {
  const index = FONT_SIZES.indexOf(current as (typeof FONT_SIZES)[number]);
  const next = Math.min(FONT_SIZES.length - 1, Math.max(0, (index < 0 ? 1 : index) + delta));
  return FONT_SIZES[next] ?? DEFAULT_PREFS.fontSize;
}
