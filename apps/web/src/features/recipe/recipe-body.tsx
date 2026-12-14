"use client";

import type { RecipeDocument } from "@crispai/api-client";
import Link from "next/link";
import { useTranslations } from "next-intl";
import { useMemo, useState } from "react";

import { IngredientPicture } from "@/components/ingredient-picture";
import { TimerTray } from "@/features/timers/timer-tray";
import { useTimers } from "@/features/timers/use-timers";
import { useDuration } from "@/lib/use-duration";
import { useStoredSet } from "@/lib/use-stored-set";

import { cn } from "@/lib/utils";

import { cleanNumber } from "./format";
import { recipePath } from "./params";
import { ServingsControl } from "./servings-control";
import { StepMedia } from "./step-media";
import { scaleRecipe } from "./scaling";
import {
  CartPlusIcon,
  CheckIcon,
  ChefHatIcon,
  ClockIcon,
  TemperatureIcon,
} from "@/components/icons";
import { useAddToShoppingList } from "@/features/shopping/use-add-to-list";

export const timersKey = (recipeId: string) => `crispai.timers.${recipeId}`;
export const checksKey = (recipeId: string) => `crispai.checks.${recipeId}`;

export function RecipeBody({
  initial,
  signedIn = false,
}: {
  initial: RecipeDocument;
  signedIn?: boolean;
}) {
  const t = useTranslations("recipe");
  const ts = useTranslations("shopping");
  const shopping = useAddToShoppingList(initial.id, signedIn);
  const tc = useTranslations("cook");
  const duration = useDuration();
  const [servings, setServings] = useState(() =>
    Math.max(1, Math.round(Number(initial.servings.amount))),
  );
  // Scaling runs here in the browser: a change of servings needs no request.
  const recipe = useMemo(() => scaleRecipe(initial, servings), [initial, servings]);
  const checks = useStoredSet(checksKey(initial.id));
  const timers = useTimers(timersKey(initial.id), (label) => tc("timerDone", { label }));

  const items = recipe.ingredient_sections.flatMap((s) => s.items);
  const checkedCount = items.filter((i) => checks.values.has(i.id)).length;
  const steps = recipe.step_sections.flatMap((s) => s.steps);
  const stepNumbers = new Map(steps.map((step, i) => [step.id, i + 1]));

  // Phones show one of the two columns at a time; wide screens show both side by side.
  const [view, setView] = useState<"ingredients" | "steps">("ingredients");

  const cookQuery: Record<string, string> = {};
  if (servings !== Number(initial.servings.amount)) cookQuery.servings = String(servings);

  const cookHref = { pathname: `${recipePath(initial)}/cook`, query: cookQuery };
  const addMissing = () =>
    shopping.add(
      items.filter((i) => !checks.values.has(i.id) && !i.optional).map((i) => i.display),
      "missing",
    );
  const tabs = [
    { id: "ingredients", label: t("ingredients") },
    { id: "steps", label: t("stepsTab", { count: steps.length }) },
  ] as const;

  return (
    <div className="mt-6 grid gap-8 sm:mt-8 sm:gap-10 lg:grid-cols-[minmax(0,2fr)_minmax(0,3fr)]">
      <div className="hidden flex-wrap items-center gap-3 lg:col-span-2 lg:flex print:hidden">
        <Link
          href={cookHref}
          className="inline-flex min-h-11 items-center gap-2 rounded-card bg-accent px-6 text-base font-medium text-accent-ink hover:opacity-90"
        >
          <ChefHatIcon size={22} /> {t("startCooking")}
        </Link>
      </div>

      <div
        role="tablist"
        aria-label={t("viewLabel")}
        className="grid grid-cols-2 rounded-full bg-surface-2 p-1 lg:hidden print:hidden"
      >
        {tabs.map((tab) => (
          <button
            key={tab.id}
            type="button"
            role="tab"
            id={`${tab.id}-tab`}
            aria-selected={view === tab.id}
            aria-controls={`${tab.id}-panel`}
            onClick={() => setView(tab.id)}
            className="min-h-11 rounded-full px-3 text-sm font-medium text-ink-soft transition-colors duration-(--duration-fast) aria-selected:bg-surface aria-selected:text-ink aria-selected:shadow-sm"
          >
            {tab.label}
          </button>
        ))}
      </div>

      {timers.timers.length > 0 && (
        <div className="sticky top-2 z-10 lg:col-span-2 print:hidden">
          <TimerTray timers={timers} />
        </div>
      )}

      <section
        id="ingredients-panel"
        aria-labelledby="ingredients-title"
        className={cn("flex flex-col gap-4", view !== "ingredients" && "max-lg:hidden print:flex")}
      >
        <h2 id="ingredients-title" className="text-2xl font-medium">
          {t("ingredients")}
        </h2>
        <div className="flex flex-wrap items-center gap-4 print:hidden">
          <ServingsControl
            value={servings}
            // "servings" is the API's default unit: show it in the reader's language.
            unit={recipe.servings.unit === "servings" ? t("servings") : recipe.servings.unit}
            onChange={setServings}
          />
        </div>

        {recipe.ingredient_sections.map((section) => (
          <div key={section.id}>
            {section.title && <h3 className="mb-2 text-lg font-medium">{section.title}</h3>}
            <ul className="flex flex-col gap-1">
              {section.items.map((item) => (
                <li key={item.id} className="group flex items-start gap-1">
                  <label className="flex min-h-11 flex-1 cursor-pointer items-start gap-3 rounded-lg px-2 py-2 hover:bg-surface-2">
                    <input
                      type="checkbox"
                      checked={checks.values.has(item.id)}
                      onChange={() => checks.toggle(item.id)}
                      className="mt-0.5 size-5 shrink-0 print:hidden"
                    />
                    {item.ingredient && (
                      <IngredientPicture
                        src={item.ingredient.image_url}
                        className="-my-1.5 print:hidden"
                      />
                    )}
                    <span
                      className={checks.values.has(item.id) ? "text-ink-muted line-through" : ""}
                    >
                      <bdi>{item.display}</bdi>
                      {item.optional && (
                        <span className="text-sm text-ink-muted"> ({t("optional")})</span>
                      )}
                    </span>
                  </label>
                  <button
                    type="button"
                    onClick={() => shopping.add([item.display], item.id)}
                    disabled={shopping.busy}
                    aria-label={ts("addOne", { item: item.display })}
                    title={ts("add")}
                    data-added={shopping.added === item.id || undefined}
                    className="flex size-11 shrink-0 items-center justify-center rounded-full text-ink-muted transition-[color,background-color,transform] duration-(--duration-fast) ease-out hover:bg-surface-2 hover:text-accent active:scale-90 data-added:animate-pop data-added:bg-primary data-added:text-primary-foreground print:hidden"
                  >
                    {shopping.added === item.id ? <CheckIcon /> : <CartPlusIcon />}
                  </button>
                </li>
              ))}
            </ul>
          </div>
        ))}
        {items.length > 0 && (
          <div className="flex flex-col gap-2 print:hidden">
            <button
              type="button"
              disabled={shopping.busy}
              onClick={addMissing}
              data-added={shopping.added === "missing" || undefined}
              className="inline-flex min-h-11 items-center gap-2 self-start rounded-card border border-line px-4 font-medium transition-[color,background-color,border-color,transform] duration-(--duration-fast) ease-out hover:border-accent active:scale-[0.97] disabled:opacity-60 data-added:animate-pop data-added:border-primary data-added:bg-primary data-added:text-primary-foreground data-added:disabled:opacity-100"
            >
              {shopping.added === "missing" ? (
                <>
                  <CheckIcon /> {ts("addedState")}
                </>
              ) : (
                <>
                  <CartPlusIcon /> {ts("addMissing")}
                </>
              )}
            </button>
          </div>
        )}
        {items.length > 0 && (
          <div className="flex items-center gap-3 text-sm text-ink-muted print:hidden">
            <span>{t("checkedCount", { checked: checkedCount, total: items.length })}</span>
            {checkedCount > 0 && (
              <button
                type="button"
                onClick={checks.clear}
                className="min-h-11 rounded-full px-3 text-sm font-medium text-accent hover:bg-secondary hover:text-ink"
              >
                {t("clearChecks")}
              </button>
            )}
          </div>
        )}

        {recipe.equipment.length > 0 && (
          <>
            <h3 className="mt-4 text-lg font-medium">{t("equipment")}</h3>
            <ul className="list-disc ps-6">
              {recipe.equipment.map((e) => (
                <li key={e.name}>{e.name}</li>
              ))}
            </ul>
          </>
        )}
      </section>

      <section
        id="steps-panel"
        aria-labelledby="steps-title"
        className={cn("flex flex-col gap-6", view !== "steps" && "max-lg:hidden print:flex")}
      >
        <h2 id="steps-title" className="text-2xl font-medium">
          {t("steps")}
        </h2>
        {recipe.step_sections.map((section) => (
          <div key={section.id}>
            {section.title && <h3 className="mb-3 text-lg font-medium">{section.title}</h3>}
            <ol className="flex flex-col gap-5">
              {section.steps.map((step) => {
                const stepNumber = stepNumbers.get(step.id) ?? 0;
                return (
                  <li key={step.id} className="flex gap-4">
                    <span
                      aria-hidden
                      className="flex size-9 shrink-0 items-center justify-center rounded-full bg-accent-soft font-medium text-accent"
                    >
                      {stepNumber}
                    </span>
                    <div className="flex min-w-0 flex-1 flex-col gap-2">
                      <span className="sr-only">{t("stepNumber", { n: stepNumber })}</span>
                      <p className="text-lg leading-relaxed">{step.text}</p>
                      {step.media && (
                        <StepMedia
                          media={step.media}
                          stepName={t("stepNumber", { n: stepNumber })}
                          className="my-1 max-w-xl"
                        />
                      )}
                      {step.temperature_c && step.temperature_f && (
                        <p className="inline-flex items-center gap-1.5 text-sm font-medium text-ink-muted">
                          <TemperatureIcon size={18} />
                          {tc("temperature", {
                            c: cleanNumber(step.temperature_c),
                            f: cleanNumber(step.temperature_f),
                          })}
                        </p>
                      )}
                      {step.minutes && step.time_kind && (
                        <p className="inline-flex items-center gap-1.5 text-sm font-medium text-ink-muted">
                          <ClockIcon size={18} />
                          {tc("stepTime", {
                            kind: tc(`timeKind_${step.time_kind}`),
                            time: duration.minutes(step.minutes),
                          })}
                        </p>
                      )}
                      {step.timers.length > 0 && (
                        <div className="flex flex-wrap gap-2 print:hidden">
                          {step.timers.map((timer) => {
                            const label = duration.seconds(timer.duration_seconds);
                            return (
                              <button
                                key={timer.id}
                                type="button"
                                onClick={() =>
                                  timers.start({
                                    sourceId: timer.id,
                                    label:
                                      timer.label ??
                                      `${t("stepNumber", { n: stepNumber })} · ${label}`,
                                    durationMs: timer.duration_seconds * 1000,
                                  })
                                }
                                aria-label={t("startTimer", { duration: label })}
                                className="inline-flex min-h-11 items-center gap-2 rounded-card border border-fresh px-4 text-sm font-medium text-fresh hover:bg-fresh-soft"
                              >
                                <ClockIcon size={18} /> {timer.label ? `${timer.label} · ` : ""}
                                {label}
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
            <h3 className="mb-1 font-medium">{t("tips")}</h3>
            <p className="whitespace-pre-line">{recipe.tips}</p>
          </aside>
        )}
      </section>

      <div className="fixed inset-x-0 bottom-0 z-30 flex gap-2 border-t border-line bg-bg/95 px-3 pt-3 pb-[calc(0.75rem+env(safe-area-inset-bottom))] backdrop-blur lg:hidden print:hidden">
        <Link
          href={cookHref}
          className="inline-flex min-h-13 flex-1 items-center justify-center gap-2 rounded-full bg-accent px-6 text-base font-medium text-accent-ink hover:opacity-90"
        >
          <ChefHatIcon size={22} /> {t("startCooking")}
        </Link>
        {items.length > 0 && (
          <button
            type="button"
            disabled={shopping.busy}
            onClick={addMissing}
            aria-label={ts("addMissing")}
            title={ts("addMissing")}
            data-added={shopping.added === "missing" || undefined}
            className="flex size-13 shrink-0 items-center justify-center rounded-full border border-line text-ink transition-[color,background-color,border-color,transform] duration-(--duration-fast) ease-out hover:border-accent active:scale-90 disabled:opacity-60 data-added:animate-pop data-added:border-primary data-added:bg-primary data-added:text-primary-foreground data-added:disabled:opacity-100"
          >
            {shopping.added === "missing" ? <CheckIcon /> : <CartPlusIcon />}
          </button>
        )}
      </div>
    </div>
  );
}
