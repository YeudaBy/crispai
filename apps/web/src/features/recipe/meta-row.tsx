import type { RecipeDocument } from "@crispai/api-client";
import { useTranslations } from "next-intl";

import { useDuration } from "@/lib/use-duration";

import { cleanNumber } from "./format";

/**
 * The recipe's numbers in a row of equal columns between two hairlines: the value large, what it
 * is under it. Only the numbers the recipe has.
 */
export function MetaRow({ recipe }: { recipe: RecipeDocument }) {
  const t = useTranslations("recipe");
  const time = useDuration().minutes;
  const items: Array<[string, string]> = [];
  if (recipe.times.prep_minutes) items.push([t("prep"), time(recipe.times.prep_minutes)]);
  if (recipe.times.cook_minutes) items.push([t("cook"), time(recipe.times.cook_minutes)]);
  if (recipe.times.total_minutes) items.push([t("total"), time(recipe.times.total_minutes)]);
  if (recipe.difficulty) items.push([t("difficultyLabel"), t(`difficulty.${recipe.difficulty}`)]);
  const servings = Number(recipe.servings.amount);
  if (servings > 0) {
    const unit = recipe.servings.unit === "servings" ? t("servings") : recipe.servings.unit;
    items.push([unit, cleanNumber(recipe.servings.amount)]);
  }
  if (!items.length) return null;
  return (
    <dl className="grid auto-cols-fr grid-flow-col border-y border-line py-3">
      {items.map(([label, value]) => (
        <div
          key={label}
          className="flex min-w-0 flex-col items-center gap-0.5 px-1 text-center not-first:border-s not-first:border-line"
        >
          <dt className="order-2 truncate text-xs text-ink-muted">{label}</dt>
          <dd className="order-1 text-[1.0625rem] font-medium leading-tight tabular-nums">
            {value}
          </dd>
        </div>
      ))}
    </dl>
  );
}
