"use client";

import Link from "next/link";
import { useTranslations } from "next-intl";

import { conflicts, type FoodFacts } from "./model";
import { useConflictLabel } from "./food-mark";
import { useFoodPrefs } from "./food-prefs-context";

/** On a recipe page: what in it may not suit the viewer, and that it's a guide only. */
export function FoodWarning({ food }: { food: FoodFacts | undefined }) {
  const prefs = useFoodPrefs();
  const label = useConflictLabel();
  const t = useTranslations("foodPrefs");
  const found = conflicts(food, prefs);
  if (!found.length) return null;
  return (
    <aside
      lang="he"
      dir="rtl"
      aria-labelledby="food-warning"
      className="flex flex-col gap-1 rounded-card border border-accent/30 bg-accent-soft p-4 text-ink"
    >
      <h2 id="food-warning" className="font-medium text-accent">
        {t("warning.title")}
      </h2>
      <ul className="flex flex-wrap gap-x-3 gap-y-1 text-sm">
        {found.map((conflict) => (
          <li key={`${conflict.kind}-${"code" in conflict ? conflict.code : ""}`}>
            {label(conflict)}
          </li>
        ))}
      </ul>
      <p className="text-xs text-ink-muted">
        {t("warning.disclaimer")}{" "}
        <Link href="/settings/food" className="font-medium text-accent hover:text-ink">
          {t("warning.edit")}
        </Link>
      </p>
    </aside>
  );
}
