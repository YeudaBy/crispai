import type { RecipeDocument } from "@crispai/api-client";
import { useTranslations } from "next-intl";
import type { ComponentType } from "react";

import { ClockIcon, DifficultyIcon, PeopleIcon } from "@/components/icons";
import { useDuration } from "@/lib/use-duration";

import { cleanNumber } from "./format";

type Part = { key: "prep" | "wait" | "cook"; label: string; minutes: number };

/** The segment colors: prep in the accent, waiting striped, cooking a darker accent. */
const SEGMENT: Record<Part["key"], string> = {
  prep: "bg-accent",
  wait: "bg-accent-soft bg-[repeating-linear-gradient(-45deg,transparent_0_3px,color-mix(in_oklab,var(--color-accent)_45%,transparent)_3px_5px)]",
  cook: "bg-[color-mix(in_oklab,var(--color-accent),black_30%)]",
};

/**
 * The recipe's numbers in a card: total time, difficulty and servings in columns, then how the
 * time splits into prep, waiting and cooking as one bar with each part named under it. Only what
 * the recipe has. The app draws the same card (docs/design.md, "Recipe page").
 */
export function FactsCard({ recipe }: { recipe: RecipeDocument }) {
  const t = useTranslations("recipe");
  const time = useDuration().minutes;
  const prep = recipe.times.prep_minutes ?? 0;
  const cook = recipe.times.cook_minutes ?? 0;
  const total = recipe.times.total_minutes ?? prep + cook + (recipe.times.rest_minutes ?? 0);
  const wait = recipe.times.rest_minutes ?? Math.max(0, total - prep - cook);

  const columns: Array<{ icon: ComponentType<{ size?: number }>; label: string; value: string }> =
    [];
  if (total > 0) columns.push({ icon: ClockIcon, label: t("totalTime"), value: time(total) });
  if (recipe.difficulty) {
    columns.push({
      icon: DifficultyIcon,
      label: t("difficultyLabel"),
      value: t(`difficulty.${recipe.difficulty}`),
    });
  }
  const servings = Number(recipe.servings.amount);
  if (servings > 0) {
    const unit = recipe.servings.unit === "servings" ? t("servings") : recipe.servings.unit;
    columns.push({ icon: PeopleIcon, label: unit, value: cleanNumber(recipe.servings.amount) });
  }
  const parts: Part[] = [];
  if (prep > 0) parts.push({ key: "prep", label: t("prep"), minutes: prep });
  if (wait > 0) parts.push({ key: "wait", label: t("wait"), minutes: wait });
  if (cook > 0) parts.push({ key: "cook", label: t("cook"), minutes: cook });
  const showBar = parts.length >= 2;
  if (!columns.length && !showBar) return null;

  const sum = parts.reduce((a, p) => a + p.minutes, 0);
  // Every part keeps room for its words, however short it is.
  const share = (minutes: number) => Math.max(minutes, 0.22 * sum);

  return (
    <div className="rounded-[1.25rem] border border-line bg-surface p-4" dir="rtl" lang="he">
      {columns.length > 0 && (
        <dl className="grid auto-cols-fr grid-flow-col">
          {columns.map(({ icon: Icon, label, value }) => (
            <div
              key={label}
              className="flex min-w-0 flex-col items-center gap-0.5 px-1 text-center not-first:border-s not-first:border-line"
            >
              <dt className="order-3 truncate text-xs text-ink-muted">{label}</dt>
              <span className="order-1 mb-1 text-ink-muted" aria-hidden>
                <Icon size={20} />
              </span>
              <dd className="order-2 text-[1.0625rem] font-semibold leading-tight tabular-nums">
                {value}
              </dd>
            </div>
          ))}
        </dl>
      )}
      {columns.length > 0 && showBar && <hr className="my-3.5 border-line" />}
      {showBar && (
        <figure aria-label={t("timeSplit")}>
          <ol className="flex gap-[3px]">
            {parts.map((part) => (
              <li key={part.key} className="min-w-0" style={{ flex: `${share(part.minutes)} 1 0` }}>
                <span
                  className={`block h-2 rounded-full ${SEGMENT[part.key]}`}
                  data-part={part.key}
                  aria-hidden
                />
                <span className="mt-2 block truncate text-sm font-semibold tabular-nums">
                  {time(part.minutes)}
                </span>
                <span className="block truncate text-xs text-ink-muted">{part.label}</span>
              </li>
            ))}
          </ol>
        </figure>
      )}
    </div>
  );
}
