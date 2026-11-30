import { describe, expect, it } from "vitest";

import {
  addTime,
  createTimer,
  dismiss,
  formatClock,
  isFinished,
  isRinging,
  isRunning,
  isTimerState,
  pause,
  remainingMs,
  resume,
} from "./model";

const T0 = 1_000_000;
const tenMin = () => createTimer({ id: "a", label: "Simmer", durationMs: 600_000 }, T0);

describe("timer model", () => {
  it("counts down from the start time", () => {
    const timer = tenMin();
    expect(remainingMs(timer, T0)).toBe(600_000);
    expect(remainingMs(timer, T0 + 61_000)).toBe(539_000);
    expect(isRunning(timer, T0 + 61_000)).toBe(true);
  });

  it("finishes, rings until dismissed, never goes negative", () => {
    const timer = tenMin();
    const later = T0 + 700_000;
    expect(remainingMs(timer, later)).toBe(0);
    expect(isFinished(timer, later)).toBe(true);
    expect(isRinging(timer, later)).toBe(true);
    expect(isRinging(dismiss(timer), later)).toBe(false);
  });

  it("pauses and resumes without losing or gaining time", () => {
    const paused = pause(tenMin(), T0 + 100_000);
    expect(remainingMs(paused, T0 + 500_000)).toBe(500_000); // frozen while paused
    expect(isRunning(paused, T0 + 500_000)).toBe(false);
    const resumed = resume(paused, T0 + 500_000);
    expect(remainingMs(resumed, T0 + 500_000)).toBe(500_000);
    expect(remainingMs(resumed, T0 + 600_000)).toBe(400_000);
  });

  it("adds a minute while running, while paused, and restarts a finished timer", () => {
    expect(remainingMs(addTime(tenMin(), 60_000, T0), T0)).toBe(660_000);
    const paused = pause(tenMin(), T0 + 1000);
    expect(remainingMs(addTime(paused, 60_000, T0 + 1000), T0 + 9_999)).toBe(659_000);
    const finished = addTime(tenMin(), 60_000, T0 + 700_000);
    expect(remainingMs(finished, T0 + 700_000)).toBe(60_000);
    expect(isRinging(finished, T0 + 700_000)).toBe(false);
  });

  it("formats clocks", () => {
    expect(formatClock(0)).toBe("0:00");
    expect(formatClock(42_000)).toBe("0:42");
    expect(formatClock(309_000)).toBe("5:09");
    expect(formatClock(3_909_000)).toBe("1:05:09");
    expect(formatClock(59_001)).toBe("1:00"); // rounds up: never shows 0:00 early
  });

  it("validates persisted data", () => {
    expect(isTimerState(tenMin())).toBe(true);
    expect(isTimerState({ id: "x" })).toBe(false);
    expect(isTimerState(null)).toBe(false);
  });
});
