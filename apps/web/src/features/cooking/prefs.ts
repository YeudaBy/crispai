export type CookTheme = "auto" | "light" | "dark" | "contrast";

export interface CookPrefs {
  fontSize: number;
  theme: CookTheme;
}

/** The stops the A−/A+ buttons move between. A pinch can land anywhere from MIN to MAX. */
export const FONT_SIZES = [24, 28, 32, 40, 48] as const;
export const MIN_FONT = 20;
export const MAX_FONT = 72;
export const DEFAULT_PREFS: CookPrefs = { fontSize: 28, theme: "auto" };
export const PREFS_KEY = "crispai.cook.prefs";
const THEMES: readonly CookTheme[] = ["auto", "light", "dark", "contrast"];

export function parsePrefs(value: unknown): CookPrefs {
  if (typeof value !== "object" || value === null) return DEFAULT_PREFS;
  const v = value as Record<string, unknown>;
  return {
    fontSize:
      typeof v.fontSize === "number" && v.fontSize >= MIN_FONT && v.fontSize <= MAX_FONT
        ? Math.round(v.fontSize)
        : DEFAULT_PREFS.fontSize,
    theme: THEMES.includes(v.theme as CookTheme) ? (v.theme as CookTheme) : DEFAULT_PREFS.theme,
  };
}

export function clampFont(size: number): number {
  return Math.min(MAX_FONT, Math.max(MIN_FONT, Math.round(size)));
}

/** The next stop up or down from `current`, which may sit between stops after a pinch. */
export function stepFont(current: number, delta: 1 | -1): number {
  const stops: readonly number[] = FONT_SIZES;
  const next =
    delta > 0 ? stops.find((s) => s > current) : [...stops].reverse().find((s) => s < current);
  return next ?? (delta > 0 ? Math.max(current, stops.at(-1)!) : Math.min(current, stops[0]!));
}

/** The size while two fingers move apart or together: it follows the change in their spread. */
export function pinchFont(startSize: number, startSpread: number, spread: number): number {
  if (startSpread <= 0) return clampFont(startSize);
  return clampFont(startSize * (spread / startSpread));
}
