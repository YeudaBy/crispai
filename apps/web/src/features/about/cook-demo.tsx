"use client";

import { useTranslations } from "next-intl";
import { useCallback, useEffect, useState } from "react";

import { ClockIcon, CloseIcon, SunIcon } from "@/components/icons";
import { cn } from "@/lib/utils";

import { clock } from "./demo";

type Step = { text: string; minutes: number; need: string[] };
type Running = { step: number; startedAt: number; minutes: number };

/**
 * A small working copy of cooking mode for the about page: one step at a time, the step's
 * ingredients under it, and a timer chip that really counts down. It uses one of cooking mode's
 * own themes, so it looks like the real screen in either site theme.
 */
export function CookDemo({
  className,
  theme = "light",
}: {
  className?: string;
  theme?: "light" | "dark";
}) {
  const t = useTranslations("about.cookDemo");
  const steps = t.raw("steps") as Step[];
  const [index, setIndex] = useState(0);
  const [running, setRunning] = useState<Running | null>(null);
  const [now, setNow] = useState(0);

  useEffect(() => {
    if (!running) return;
    const id = window.setInterval(() => setNow(Date.now()), 1000);
    return () => window.clearInterval(id);
  }, [running]);

  const startTimer = useCallback((at: number, minutes: number) => {
    const started = Date.now();
    setNow(started);
    setRunning({ step: at, startedAt: started, minutes });
  }, []);

  const step = steps[index]!;
  const total = steps.length;
  const timerHere = running?.step === index ? running : null;
  const left = timerHere ? timerHere.minutes * 60 - (now - timerHere.startedAt) / 1000 : null;

  return (
    <section
      aria-label={t("label")}
      data-cook-theme={theme}
      className={cn(
        "flex aspect-[9/17] w-full max-w-[19rem] flex-col overflow-hidden rounded-[1.75rem] bg-bg text-ink",
        className,
      )}
    >
      <div className="flex items-center gap-2 px-4 pt-4 text-sm">
        <CloseIcon size={18} className="text-ink-muted" />
        <span className="font-medium">{t("recipe")}</span>
        <span className="ms-auto inline-flex items-center gap-1 text-xs text-ink-muted">
          <SunIcon size={14} />
          {t("awake")}
        </span>
      </div>
      <div className="mt-3 flex gap-1 px-4" aria-hidden>
        {steps.map((_, i) => (
          <span
            key={i}
            className={cn(
              "h-1 flex-1 rounded-full transition-colors duration-300",
              i <= index ? "bg-accent" : "bg-line",
            )}
          />
        ))}
      </div>

      <div className="flex flex-1 flex-col gap-4 px-5 pt-5" aria-live="polite">
        <p className="text-sm text-ink-muted">{t("stepOf", { n: index + 1, total })}</p>
        <p key={index} className="animate-rise-in text-[1.375rem] leading-snug">
          {step.text}
        </p>
        <button
          type="button"
          onClick={() => startTimer(index, step.minutes)}
          disabled={left !== null && left > 0}
          aria-label={t("timerLabel", { minutes: step.minutes })}
          className="inline-flex min-h-11 items-center gap-1.5 self-start rounded-full bg-accent-soft px-4 text-accent tabular-nums transition-transform duration-150 active:scale-95 disabled:cursor-default"
        >
          <ClockIcon size={18} />
          {left !== null ? clock(left) : t("timer", { minutes: step.minutes })}
        </button>
        <div className="mt-auto flex flex-col gap-1 border-t border-line pt-3 pb-1 text-sm">
          <p className="text-ink-muted">{t("need")}</p>
          <ul className="flex flex-col gap-0.5 text-ink-soft">
            {step.need.map((line) => (
              <li key={line}>{line}</li>
            ))}
          </ul>
        </div>
      </div>

      <div className="grid grid-cols-2 gap-2 p-3">
        <button
          type="button"
          onClick={() => setIndex((i) => Math.max(0, i - 1))}
          disabled={index === 0}
          className="min-h-12 rounded-full border border-line-strong font-medium disabled:opacity-40"
        >
          {t("back")}
        </button>
        <button
          type="button"
          onClick={() => setIndex((i) => Math.min(total - 1, i + 1))}
          disabled={index === total - 1}
          className="min-h-12 rounded-full bg-accent font-medium text-accent-ink disabled:opacity-40"
        >
          {t("next")}
        </button>
      </div>
    </section>
  );
}
