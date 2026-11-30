"use client";

import { useMemo, useSyncExternalStore } from "react";

/**
 * localStorage as an external store (per-viewer conveniences only: checked ingredients,
 * timers, cooking preferences). Falls back to memory when storage is blocked. The server
 * snapshot is always `null`, so SSR and hydration render the empty state.
 */
const listeners = new Set<() => void>();
const memory = new Map<string, string>();

function read(key: string): string | null {
  try {
    return window.localStorage.getItem(key);
  } catch {
    return memory.get(key) ?? null;
  }
}

export function readStored(key: string): string | null {
  return typeof window === "undefined" ? null : read(key);
}

export function writeStored(key: string, value: string | null): void {
  try {
    if (value === null) window.localStorage.removeItem(key);
    else window.localStorage.setItem(key, value);
  } catch {
    if (value === null) memory.delete(key);
    else memory.set(key, value);
  }
  listeners.forEach((notify) => notify());
}

function subscribe(notify: () => void): () => void {
  listeners.add(notify);
  window.addEventListener("storage", notify); // other tabs
  return () => {
    listeners.delete(notify);
    window.removeEventListener("storage", notify);
  };
}

export function useStoredString(key: string): string | null {
  return useSyncExternalStore(
    subscribe,
    () => read(key),
    () => null,
  );
}

/** Parsed JSON value; `parse` must validate and return `fallback` for anything unexpected. */
export function useStoredJson<T>(key: string, parse: (value: unknown) => T, fallback: T): T {
  const raw = useStoredString(key);
  return useMemo(() => {
    if (raw === null) return fallback;
    try {
      return parse(JSON.parse(raw));
    } catch {
      return fallback;
    }
    // `parse` and `fallback` are module-level constants at every call site.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [raw]);
}

export function readStoredJson<T>(key: string, parse: (value: unknown) => T, fallback: T): T {
  const raw = readStored(key);
  if (raw === null) return fallback;
  try {
    return parse(JSON.parse(raw));
  } catch {
    return fallback;
  }
}
