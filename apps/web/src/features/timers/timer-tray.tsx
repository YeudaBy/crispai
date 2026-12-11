"use client";

import { useTranslations } from "next-intl";

import { formatClock, isRinging, isRunning, remainingMs } from "./model";
import type { UseTimers } from "./use-timers";
import { CloseIcon } from "@/components/icons";

/** Running timers with large controls. Rendered by the viewer and by cooking mode. */
export function TimerTray({ timers: api, large = false }: { timers: UseTimers; large?: boolean }) {
  const t = useTranslations("cook");
  const { timers, now } = api;
  if (!timers.length) return null;
  const button =
    "inline-flex min-h-11 min-w-11 items-center justify-center rounded-full border border-line px-3 text-sm font-medium hover:bg-surface-2";

  return (
    <section aria-label={t("timers")} className="flex flex-col gap-2">
      {api.ringing.length > 0 && (
        <div
          role="alert"
          className="flex flex-wrap items-center justify-between gap-3 rounded-card bg-accent px-4 py-3 text-accent-ink"
        >
          <span className={large ? "text-2xl font-medium" : "text-lg font-medium"}>
            {t("timerDone", { label: api.ringing.map((r) => r.label).join(", ") })}
          </span>
          <button
            type="button"
            onClick={api.dismissAll}
            className="min-h-11 rounded-card bg-accent-ink px-5 font-medium text-accent"
          >
            {t("stopAlarm")}
          </button>
        </div>
      )}
      <ul className="flex flex-wrap gap-2">
        {timers.map((timer) => {
          const ringing = isRinging(timer, now);
          const running = isRunning(timer, now);
          const left = remainingMs(timer, now);
          return (
            <li
              key={timer.id}
              className={`flex items-center gap-2 rounded-full border px-3 py-1 ${
                ringing ? "border-accent bg-accent-soft" : "border-line bg-surface"
              }`}
            >
              <span className="max-w-40 truncate text-sm">{timer.label}</span>
              <span
                className={`font-mono tabular-nums ${large ? "text-2xl" : "text-lg"} font-medium`}
                aria-live={ringing ? "assertive" : "off"}
                role="timer"
              >
                {formatClock(left)}
              </span>
              {running ? (
                <button type="button" className={button} onClick={() => api.pause(timer.id)}>
                  {t("pause")}
                </button>
              ) : left > 0 ? (
                <button type="button" className={button} onClick={() => api.resume(timer.id)}>
                  {t("resumeTimer")}
                </button>
              ) : null}
              <button type="button" className={button} onClick={() => api.addMinute(timer.id)}>
                <bdi>{t("addMinute")}</bdi>
              </button>
              <button
                type="button"
                className={button}
                onClick={() => api.remove(timer.id)}
                aria-label={`${t("removeTimer")}: ${timer.label}`}
              >
                <CloseIcon size={18} />
              </button>
            </li>
          );
        })}
      </ul>
    </section>
  );
}
