/** Progress in cooking mode, saved per recipe so a reload or a phone call loses nothing. */
export interface CookingSession {
  /** -1 = "get everything ready" screen, 0..n-1 = steps, n = done. */
  step: number;
  updatedAt: number;
}

export const sessionKey = (recipeId: string) => `crispai.cook.${recipeId}`;
export const RESUME_WINDOW_MS = 24 * 60 * 60 * 1000;
export const FRESH: CookingSession = { step: -1, updatedAt: 0 };

export function parseSession(value: unknown): CookingSession {
  if (typeof value !== "object" || value === null) return FRESH;
  const v = value as Record<string, unknown>;
  if (typeof v.step !== "number" || !Number.isInteger(v.step) || typeof v.updatedAt !== "number") {
    return FRESH;
  }
  return { step: v.step, updatedAt: v.updatedAt };
}

/** Offer "resume at step N?" for a recent session that got past the first step. */
export function shouldOfferResume(session: CookingSession, totalSteps: number, now: number) {
  return (
    session.step > 0 && session.step < totalSteps && now - session.updatedAt < RESUME_WINDOW_MS
  );
}

export function clampStep(step: number, totalSteps: number): number {
  return Math.min(Math.max(step, -1), totalSteps);
}
