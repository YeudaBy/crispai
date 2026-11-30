/**
 * Timer model. Timers are stored as `startedAt + duration`, never as a ticking counter,
 * so they survive reloads, background tabs and sleep (product-spec §4).
 */
export interface TimerState {
  id: string;
  /** The recipe timer this came from (lets chips show "running"). */
  sourceId: string | null;
  label: string;
  durationMs: number;
  /** Epoch ms when the current run started; null while paused. */
  startedAt: number | null;
  /** Remaining ms captured when paused; null while running. */
  pausedRemainingMs: number | null;
  /** The alarm was acknowledged by the user. */
  dismissed: boolean;
}

export function createTimer(
  args: { id: string; sourceId?: string | null; label: string; durationMs: number },
  now: number,
): TimerState {
  return {
    id: args.id,
    sourceId: args.sourceId ?? null,
    label: args.label,
    durationMs: args.durationMs,
    startedAt: now,
    pausedRemainingMs: null,
    dismissed: false,
  };
}

export function remainingMs(timer: TimerState, now: number): number {
  if (timer.pausedRemainingMs !== null) return Math.max(0, timer.pausedRemainingMs);
  if (timer.startedAt === null) return timer.durationMs;
  return Math.max(0, timer.durationMs - (now - timer.startedAt));
}

export const isRunning = (t: TimerState, now: number) =>
  t.pausedRemainingMs === null && t.startedAt !== null && remainingMs(t, now) > 0;
export const isFinished = (t: TimerState, now: number) => remainingMs(t, now) === 0;
export const isRinging = (t: TimerState, now: number) => isFinished(t, now) && !t.dismissed;

export function pause(timer: TimerState, now: number): TimerState {
  if (!isRunning(timer, now)) return timer;
  return { ...timer, pausedRemainingMs: remainingMs(timer, now), startedAt: null };
}

export function resume(timer: TimerState, now: number): TimerState {
  if (timer.pausedRemainingMs === null) return timer;
  // Restart the clock so that durationMs - elapsed == remaining.
  return {
    ...timer,
    startedAt: now - (timer.durationMs - timer.pausedRemainingMs),
    pausedRemainingMs: null,
  };
}

export function addTime(timer: TimerState, ms: number, now: number): TimerState {
  if (timer.pausedRemainingMs !== null) {
    return {
      ...timer,
      durationMs: timer.durationMs + ms,
      pausedRemainingMs: timer.pausedRemainingMs + ms,
    };
  }
  if (isFinished(timer, now)) {
    // A finished timer restarts with the extra time ("+1 min" on a ringing alarm).
    return { ...timer, startedAt: now, durationMs: ms, dismissed: false };
  }
  return { ...timer, durationMs: timer.durationMs + ms };
}

export function dismiss(timer: TimerState): TimerState {
  return { ...timer, dismissed: true };
}

/** "1:05:09" / "5:09" / "0:42" for screen display. */
export function formatClock(ms: number): string {
  const total = Math.ceil(ms / 1000);
  const h = Math.floor(total / 3600);
  const m = Math.floor((total % 3600) / 60);
  const s = total % 60;
  const ss = String(s).padStart(2, "0");
  return h > 0 ? `${h}:${String(m).padStart(2, "0")}:${ss}` : `${m}:${ss}`;
}

export function isTimerState(value: unknown): value is TimerState {
  if (typeof value !== "object" || value === null) return false;
  const t = value as Record<string, unknown>;
  return (
    typeof t.id === "string" &&
    typeof t.label === "string" &&
    typeof t.durationMs === "number" &&
    (t.startedAt === null || typeof t.startedAt === "number") &&
    (t.pausedRemainingMs === null || typeof t.pausedRemainingMs === "number") &&
    typeof t.dismissed === "boolean"
  );
}
