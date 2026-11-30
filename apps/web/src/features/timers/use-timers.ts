"use client";

import { useCallback, useEffect, useEffectEvent, useState } from "react";

import { readStoredJson, useStoredJson, writeStored } from "@/lib/local-store";

import { primeAudio, requestNotificationPermission, startAlarm, stopAlarm } from "./alarm";
import {
  addTime,
  createTimer,
  dismiss as dismissTimer,
  isRinging,
  isRunning,
  isTimerState,
  pause as pauseTimer,
  resume as resumeTimer,
  type TimerState,
} from "./model";

const TICK_MS = 250;
const NONE: readonly TimerState[] = [];
const parseTimers = (value: unknown): readonly TimerState[] =>
  Array.isArray(value) ? value.filter(isTimerState) : NONE;

export interface UseTimers {
  timers: readonly TimerState[];
  now: number;
  ringing: TimerState[];
  start: (args: { sourceId?: string | null; label: string; durationMs: number }) => void;
  pause: (id: string) => void;
  resume: (id: string) => void;
  addMinute: (id: string) => void;
  remove: (id: string) => void;
  dismissAll: () => void;
  anyActive: boolean;
}

/**
 * Several concurrent timers persisted under `storageKey` (shared by the recipe page and
 * cooking mode, and across tabs). `alarmMessage` builds the text for a finished timer.
 */
export function useTimers(storageKey: string, alarmMessage: (label: string) => string): UseTimers {
  const timers = useStoredJson(storageKey, parseTimers, NONE);
  const [now, setNow] = useState(() => Date.now());

  const change = useCallback(
    (fn: (all: readonly TimerState[], at: number) => readonly TimerState[]) => {
      const at = Date.now();
      setNow(at);
      const next = fn(readStoredJson(storageKey, parseTimers, NONE), at);
      writeStored(storageKey, next.length ? JSON.stringify(next) : null);
    },
    [storageKey],
  );
  const update = useCallback(
    (id: string, fn: (t: TimerState, at: number) => TimerState) =>
      change((all, at) => all.map((t) => (t.id === id ? fn(t, at) : t))),
    [change],
  );

  const anyActive = timers.some((t) => isRunning(t, now) || isRinging(t, now));
  useEffect(() => {
    if (!anyActive) return;
    const id = setInterval(() => setNow(Date.now()), TICK_MS);
    return () => clearInterval(id);
  }, [anyActive]);

  const ringing = timers.filter((t) => isRinging(t, now));
  const ringingLabel = ringing[0]?.label ?? null;
  const onRing = useEffectEvent((label: string) => startAlarm(alarmMessage(label)));
  useEffect(() => {
    if (ringingLabel !== null) onRing(ringingLabel);
    else stopAlarm();
  }, [ringingLabel]);
  useEffect(() => () => stopAlarm(), []);

  return {
    timers,
    now,
    ringing,
    anyActive,
    start: useCallback(
      ({ sourceId = null, label, durationMs }) => {
        primeAudio();
        requestNotificationPermission();
        change((all, at) => [
          ...all,
          createTimer(
            { id: `${at}-${Math.random().toString(36).slice(2, 8)}`, sourceId, label, durationMs },
            at,
          ),
        ]);
      },
      [change],
    ),
    pause: useCallback((id: string) => update(id, pauseTimer), [update]),
    resume: useCallback((id: string) => update(id, resumeTimer), [update]),
    addMinute: useCallback((id: string) => update(id, (t, at) => addTime(t, 60_000, at)), [update]),
    remove: useCallback((id: string) => change((all) => all.filter((t) => t.id !== id)), [change]),
    dismissAll: useCallback(
      () => change((all, at) => all.map((t) => (isRinging(t, at) ? dismissTimer(t) : t))),
      [change],
    ),
  };
}
