"use client";

import { useTranslations } from "next-intl";

import { type Conflict, conflicts, type FoodFacts } from "./model";
import { useFoodPrefs } from "./food-prefs-context";

export function useConflictLabel(): (conflict: Conflict) => string {
  const t = useTranslations("foodPrefs");
  return (conflict) => {
    if (conflict.kind === "allergen") {
      return t("mark.contains", { name: t(`allergens.${conflict.code}` as "allergens.gluten") });
    }
    if (conflict.kind === "diet") return t(`mark.diet.${conflict.diet}` as "mark.diet.vegan");
    return t(`mark.${conflict.reason}`);
  };
}

/**
 * A small mark on a recipe card when it may not suit the viewer. Shows nothing for people who
 * chose nothing, so lists stay quiet for most people.
 */
export function FoodMark({ food }: { food: FoodFacts | undefined }) {
  const prefs = useFoodPrefs();
  const label = useConflictLabel();
  const t = useTranslations("foodPrefs");
  const found = conflicts(food, prefs);
  const first = found[0];
  if (!first) return null;
  const text = label(first);
  return (
    <p className="relative z-10 inline-flex w-fit items-center gap-1 rounded-full bg-accent-soft px-2.5 py-0.5 text-xs font-medium text-accent">
      <span aria-hidden="true">!</span>
      {found.length > 1 ? t("mark.more", { first: text, count: found.length - 1 }) : text}
    </p>
  );
}
