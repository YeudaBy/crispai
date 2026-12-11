/**
 * Short vibrations for meaningful actions only (added to a list, saved, a timer done), never for
 * every tap. Phones that cannot vibrate, and desktop browsers, ignore it. See docs/motion.md.
 */
const PATTERNS: Record<string, number | number[]> = {
  /** A light tick: something was added or toggled on. */
  tick: 12,
  /** Something finished well: saved, published. */
  success: [10, 40, 14],
  /** It did not work. */
  error: [30, 50, 30],
};

export type Haptic = "tick" | "success" | "error";

export function haptic(kind: Haptic = "tick"): void {
  if (typeof navigator === "undefined" || typeof navigator.vibrate !== "function") return;
  try {
    navigator.vibrate(PATTERNS[kind] ?? 12);
  } catch {
    // Some browsers throw when vibration is blocked (e.g. no user gesture yet); it is only a nicety.
  }
}
