"use client";

import { useRouter } from "next/navigation";
import { useTranslations } from "next-intl";

import { useDuration } from "@/lib/use-duration";
import { useState } from "react";

import { ChipSelect } from "@/components/chip-select";
import { Button } from "@/components/ui/button";

import { CategoryRow } from "./category-row";
import { DIFFICULTIES, TIMES } from "./filters";
import { DifficultySlider } from "./difficulty-slider";
import { FilterSelect } from "./filter-select";

export interface SearchFilterValues {
  category: string;
  difficulty: string;
  maxMinutes: number;
  diet: string[];
}

/**
 * The filters inside the search page's GET form. "Clear" resets every filter here and reloads
 * the results with only the search words kept. The chosen order is kept. The page keys this component by its query, so
 * going back or forward shows the filters that match the results.
 */
export function SearchFilters({
  q,
  sort = "",
  initial,
  categories,
  diets,
  action = "/search",
}: {
  q: string;
  /** The current order when it isn't the default; "Clear" keeps it. */
  sort?: string;
  initial: SearchFilterValues;
  categories: readonly { value: string; label: string }[];
  diets: readonly { value: string; label: string }[];
  /** The page the form submits to, where "Clear" goes back to. */
  action?: string;
}) {
  const t = useTranslations("search");
  const duration = useDuration();
  const router = useRouter();
  const [resets, setResets] = useState(0);
  const [diet, setDiet] = useState(initial.diet);
  const blank = resets > 0;

  function clear() {
    setResets((n) => n + 1);
    setDiet([]);
    const kept = new URLSearchParams();
    if (q) kept.set("q", q);
    if (sort) kept.set("sort", sort);
    const qs = kept.toString();
    router.push(qs ? `${action}?${qs}` : action);
  }

  return (
    <div className="flex flex-col gap-4 pt-2">
      <div key={resets} className="flex flex-col gap-4">
        <CategoryRow
          name="category"
          label={t("category")}
          anyLabel={t("anyCategory")}
          defaultValue={blank ? "" : initial.category}
          options={categories}
        />
        <div className="grid gap-4 sm:grid-cols-2 sm:gap-6">
          <DifficultySlider
            name="difficulty"
            label={t("difficulty")}
            defaultValue={blank ? "" : initial.difficulty}
            stops={[
              { value: "", label: t("anyDifficulty") },
              ...DIFFICULTIES.map((d) => ({ value: d, label: t(d) })),
            ]}
          />
          <FilterSelect
            name="max_minutes"
            label={t("maxTime")}
            defaultValue={!blank && initial.maxMinutes ? String(initial.maxMinutes) : ""}
            anyLabel={t("anyTime")}
            options={TIMES.map((m) => ({
              value: String(m),
              label: t("upTo", { time: duration.minutes(m) }),
            }))}
          />
        </div>
      </div>
      <ChipSelect
        legend={t("diet")}
        legendClassName="mb-1 text-sm"
        name="diet"
        options={diets}
        withIcons
        value={diet}
        onChange={setDiet}
      />
      <div className="flex gap-3">
        <Button type="submit" className="px-6">
          {t("submit")}
        </Button>
        <Button type="button" variant="ghost" className="px-4" onClick={clear}>
          {t("clear")}
        </Button>
      </div>
    </div>
  );
}
