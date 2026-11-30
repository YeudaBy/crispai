"use client";

import type { MeasurementSystem, RecipeDocument } from "@crispai/api-client";
import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";

import { TimerTray } from "@/features/timers/timer-tray";
import { useTimers } from "@/features/timers/use-timers";
import { Link } from "@/i18n/navigation";
import { useStoredSet } from "@/lib/use-stored-set";

import { cleanNumber, humanDuration } from "./format";
import { recipePath } from "./params";
import { ServingsControl } from "./servings-control";
import { useScaledRecipe } from "./use-scaled-recipe";

export const timersKey = (recipeId: string) => `crispai.timers.${recipeId}`;
export const checksKey = (recipeId: string) => `crispai.checks.${recipeId}`;

export function RecipeBody({ initial }: { initial: RecipeDocument }) {
  const t = useTranslations("recipe");
  const tc = useTranslations("cook");
  const locale = useLocale();
  const [servings, setServings] = useState(() =>
    Math.max(1, Math.round(Number(initial.servings.amount))),
  );
  const [system, setSystem] = useState<MeasurementSystem | null>(null);
  const { recipe, loading, error } = useScaledRecipe(initial, servings, system);
  const checks = useStoredSet(checksKey(initial.id));
  const timers = useTimers(timersKey(initial.id), (label) => tc("timerDone", { label }));

  const items = recipe.ingredient_sections.flatMap((s) => s.items);
  const checkedCount = items.filter((i) => checks.values.has(i.id)).length;
  const steps = recipe.step_sections.flatMap((s) => s.steps);
  const stepNumbers = new Map(steps.map((step, i) => [step.id, i + 1]));

  const cookQuery: Record<string, string> = {};
  if (servings !== Number(initial.servings.amount)) cookQuery.servings = String(servings);
  if (system) cookQuery.system = system;

  const segment = (active: boolean) =>
    `min-h-11 rounded-full px-4 text-sm font-semibold ${
      active ? "bg-accent text-accent-ink" : "border border-line hover:bg-surface-2"
    }`;

  return (
    <div className="mt-8 grid gap-10 lg:grid-cols-[minmax(0,2fr)_minmax(0,3fr)]">
      <div className="flex flex-wrap items-center gap-3 lg:col-span-2 print:hidden">
        <Link
          href={{ pathname: `${recipePath(initial)}/cook`, query: cookQuery }}
          className="inline-flex min-h-12 items-center gap-2 rounded-full bg-accent px-6 text-lg font-bold text-accent-ink shadow-sm hover:opacity-90"
        >
          <span aria-hidden>👩‍🍳</span> {t("startCooking")}
        </Link>
        <button
          type="button"
          onClick={() => window.print()}
          className="min-h-12 rounded-full border border-line px-5 font-semibold hover:bg-surface-2"
        >
          {t("print")}
        </button>
      </div>

      {timers.timers.length > 0 && (
        <div className="sticky top-2 z-10 lg:col-span-2 print:hidden">
          <TimerTray timers={timers} />
        </div>
      )}

      <section aria-labelledby="ingredients-title" className="flex flex-col gap-4">
        <h2 id="ingredients-title" className="text-2xl font-bold">
          {t("ingredients")}
        </h2>
        <div className="flex flex-wrap items-center gap-4 print:hidden">
          <ServingsControl
            value={servings}
            // "servings" is the API's default unit: show it in the reader's language.
            unit={recipe.servings.unit === "servings" ? t("servings") : recipe.servings.unit}
            onChange={setServings}
          />
          <div role="group" aria-label={t("units")} className="flex gap-2">
            {(["metric", "imperial"] as const).map((value) => (
              <button
                key={value}
                type="button"
                aria-pressed={system === value}
                onClick={() => setSystem((current) => (current === value ? null : value))}
                className={segment(system === value)}
              >
                {t(value)}
              </button>
            ))}
          </div>
        </div>
        <p aria-live="polite" className="min-h-5 text-sm text-ink-muted">
          {loading ? t("loadingScaled") : error ? t("scaleError") : null}
        </p>

        {recipe.ingredient_sections.map((section) => (
          <div key={section.id}>
            {section.title && <h3 className="mb-2 text-lg font-semibold">{section.title}</h3>}
            <ul className="flex flex-col gap-1">
              {section.items.map((item) => (
                <li key={item.id}>
                  <label className="flex min-h-11 cursor-pointer items-start gap-3 rounded-lg px-2 py-2 hover:bg-surface-2">
                    <input
                      type="checkbox"
                      checked={checks.values.has(item.id)}
                      onChange={() => checks.toggle(item.id)}
                      className="mt-1 size-5 shrink-0 accent-[var(--accent)] print:hidden"
                    />
                    <span
                      className={checks.values.has(item.id) ? "text-ink-muted line-through" : ""}
                    >
                      <bdi>{item.display}</bdi>
                      {item.optional && (
                        <span className="text-sm text-ink-muted"> ({t("optional")})</span>
                      )}
                    </span>
                  </label>
                </li>
              ))}
            </ul>
          </div>
        ))}
        {items.length > 0 && (
          <div className="flex items-center gap-3 text-sm text-ink-muted print:hidden">
            <span>{t("checkedCount", { checked: checkedCount, total: items.length })}</span>
            {checkedCount > 0 && (
              <button type="button" onClick={checks.clear} className="min-h-11 underline">
                {t("clearChecks")}
              </button>
            )}
          </div>
        )}

        {recipe.equipment.length > 0 && (
          <>
            <h3 className="mt-4 text-lg font-semibold">{t("equipment")}</h3>
            <ul className="list-disc ps-6">
              {recipe.equipment.map((e) => (
                <li key={e.name}>{e.name}</li>
              ))}
            </ul>
          </>
        )}
      </section>

      <section aria-labelledby="steps-title" className="flex flex-col gap-6">
        <h2 id="steps-title" className="text-2xl font-bold">
          {t("steps")}
        </h2>
        {recipe.step_sections.map((section) => (
          <div key={section.id}>
            {section.title && <h3 className="mb-3 text-lg font-semibold">{section.title}</h3>}
            <ol className="flex flex-col gap-5">
              {section.steps.map((step) => {
                const stepNumber = stepNumbers.get(step.id) ?? 0;
                return (
                  <li key={step.id} className="flex gap-4">
                    <span
                      aria-hidden
                      className="flex size-9 shrink-0 items-center justify-center rounded-full bg-accent-soft font-bold text-accent"
                    >
                      {stepNumber}
                    </span>
                    <div className="flex flex-col gap-2">
                      <span className="sr-only">{t("stepNumber", { n: stepNumber })}</span>
                      <p className="text-lg leading-relaxed">{step.text}</p>
                      {step.temperature_c && step.temperature_f && (
                        <p className="text-sm font-semibold text-ink-muted">
                          🌡{" "}
                          {tc("temperature", {
                            c: cleanNumber(step.temperature_c),
                            f: cleanNumber(step.temperature_f),
                          })}
                        </p>
                      )}
                      {step.timers.length > 0 && (
                        <div className="flex flex-wrap gap-2 print:hidden">
                          {step.timers.map((timer) => {
                            const duration = humanDuration(timer.duration_seconds, locale);
                            return (
                              <button
                                key={timer.id}
                                type="button"
                                onClick={() =>
                                  timers.start({
                                    sourceId: timer.id,
                                    label:
                                      timer.label ??
                                      `${t("stepNumber", { n: stepNumber })} · ${duration}`,
                                    durationMs: timer.duration_seconds * 1000,
                                  })
                                }
                                aria-label={t("startTimer", { duration })}
                                className="inline-flex min-h-11 items-center gap-2 rounded-full border border-fresh px-4 text-sm font-semibold text-fresh hover:bg-fresh-soft"
                              >
                                <span aria-hidden>⏱</span> {timer.label ? `${timer.label} · ` : ""}
                                {duration}
                              </button>
                            );
                          })}
                        </div>
                      )}
                    </div>
                  </li>
                );
              })}
            </ol>
          </div>
        ))}
        {steps.length === 0 && <p className="text-ink-muted">—</p>}
        {recipe.tips && (
          <aside className="rounded-card bg-surface-2 p-4">
            <h3 className="mb-1 font-semibold">{t("tips")}</h3>
            <p className="whitespace-pre-line">{recipe.tips}</p>
          </aside>
        )}
      </section>
    </div>
  );
}
