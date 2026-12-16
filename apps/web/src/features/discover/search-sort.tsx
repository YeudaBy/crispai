"use client";

import { useRouter } from "next/navigation";
import { useId } from "react";
import { useTranslations } from "next-intl";

import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";

import { DEFAULT_SORT, SORTS, type Sort } from "./filters";

/**
 * The "sort by" pill above the search results. Picking an order reloads the results with the same
 * words and filters; the default order (popular) leaves `sort` out of the address.
 */
export function SearchSort({
  value,
  query,
}: {
  value: Sort;
  /** The words and filters of the results on screen, kept when the order changes. */
  query: Record<string, string | string[]>;
}) {
  const t = useTranslations("search");
  const id = useId();
  const router = useRouter();

  function pick(next: string) {
    const kept = new URLSearchParams();
    for (const [key, v] of Object.entries(query)) {
      if (key === "sort") continue;
      for (const one of ([] as string[]).concat(v)) kept.append(key, one);
    }
    if (next !== DEFAULT_SORT) kept.set("sort", next);
    const qs = kept.toString();
    router.push(qs ? `/search?${qs}` : "/search");
  }

  return (
    <div className="flex items-center gap-2">
      <label htmlFor={id} className="text-sm text-ink-muted">
        {t("sortBy")}
      </label>
      <Select value={value} onValueChange={pick}>
        <SelectTrigger
          id={id}
          className="min-h-11 w-auto rounded-full bg-surface-2 ps-4 pe-3 text-sm font-medium"
        >
          <SelectValue />
        </SelectTrigger>
        <SelectContent align="end">
          {SORTS.map((s) => (
            <SelectItem key={s} value={s}>
              {t(`sorts.${s}`)}
            </SelectItem>
          ))}
        </SelectContent>
      </Select>
    </div>
  );
}
