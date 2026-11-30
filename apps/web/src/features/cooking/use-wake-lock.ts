"use client";

import { useEffect, useSyncExternalStore } from "react";

const noopSubscribe = () => () => {};

/** Whether the Screen Wake Lock API exists. Assumed true on the server to avoid a flash. */
export function useWakeLockSupported(): boolean {
  return useSyncExternalStore(
    noopSubscribe,
    () => "wakeLock" in navigator,
    () => true,
  );
}

/**
 * Keeps the screen on while `enabled`. Browsers release the lock when the tab is hidden,
 * so it is re-acquired whenever the page becomes visible again (product-spec §4).
 */
export function useWakeLock(enabled: boolean): void {
  useEffect(() => {
    if (!enabled || !("wakeLock" in navigator)) return;
    let sentinel: WakeLockSentinel | null = null;
    let cancelled = false;

    const acquire = async () => {
      if (document.visibilityState !== "visible" || (sentinel && !sentinel.released)) return;
      try {
        const lock = await navigator.wakeLock.request("screen");
        if (cancelled) await lock.release();
        else sentinel = lock;
      } catch {
        /* denied (e.g. low battery): the hint banner covers it */
      }
    };
    const onVisibility = () => void acquire();

    void acquire();
    document.addEventListener("visibilitychange", onVisibility);
    return () => {
      cancelled = true;
      document.removeEventListener("visibilitychange", onVisibility);
      void sentinel?.release().catch(() => undefined);
    };
  }, [enabled]);
}
