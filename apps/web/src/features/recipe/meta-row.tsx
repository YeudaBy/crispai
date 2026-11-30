import type { RecipeDocument } from "@crispai/api-client";
import { useTranslations } from "next-intl";

import { splitMinutes } from "./format";

export function MetaRow({ recipe }: { recipe: RecipeDocument }) {
  const t = useTranslations("recipe");
  const time = (minutes: number) => {
    const { h, m } = splitMinutes(minutes);
    return h ? t("hoursMinutes", { h, m }) : t("minutes", { count: m });
  };
  const items: Array<[string, string]> = [];
  if (recipe.times.prep_minutes) items.push([t("prep"), time(recipe.times.prep_minutes)]);
  if (recipe.times.cook_minutes) items.push([t("cook"), time(recipe.times.cook_minutes)]);
  if (recipe.times.total_minutes) items.push([t("total"), time(recipe.times.total_minutes)]);
  if (recipe.difficulty) items.push(["", t(`difficulty.${recipe.difficulty}`)]);
  return (
    <dl className="flex flex-wrap gap-x-6 gap-y-2 text-sm">
      {items.map(([label, value]) => (
        <div key={label + value} className="flex gap-1">
          {label && <dt className="text-ink-muted">{label}</dt>}
          <dd className="font-semibold">{value}</dd>
        </div>
      ))}
    </dl>
  );
}
