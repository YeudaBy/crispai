import { unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import Link from "next/link";
import { getTranslations } from "next-intl/server";

import { RecipeList } from "@/features/discover/recipe-list";
import { DEFAULT_SORT, DIFFICULTIES, parseSort } from "@/features/discover/filters";
import { SearchFilters } from "@/features/discover/search-filters";
import { SearchSort } from "@/features/discover/search-sort";
import { getTaxonomy } from "@/features/discover/taxonomy";
import { serverApi } from "@/lib/api/server";
import { EmptyState } from "@/components/empty-state";
import { ChevronDownIcon, SwipeIcon } from "@/components/icons";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";

type SearchParams = Promise<Record<string, string | string[] | undefined>>;

function one(value: string | string[] | undefined): string {
  return (Array.isArray(value) ? value[0] : value)?.trim() ?? "";
}

/** The filters the swipe deck understands (it has no words or order). */
function swipeQuery(query: Record<string, string | string[]>): string {
  const params = new URLSearchParams();
  for (const key of ["category", "difficulty", "max_minutes"]) {
    const value = query[key];
    if (typeof value === "string") params.set(key, value);
  }
  for (const diet of ([] as string[]).concat(query.diet ?? [])) params.append("diet", diet);
  return params.toString();
}

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("search");
  return { title: t("title"), robots: { index: false } };
}

export default async function SearchPage({ searchParams }: { searchParams: SearchParams }) {
  const params = await searchParams;
  const te = await getTranslations("emptyStates.search");
  const t = await getTranslations("search");
  const q = one(params.q).slice(0, 100);
  const category = one(params.category);
  const difficulty = one(params.difficulty);
  const maxMinutes = Number(one(params.max_minutes)) || 0;
  const sort = parseSort(one(params.sort));
  const diet = ([] as string[])
    .concat(params.diet ?? [])
    .filter(Boolean)
    .slice(0, 10);

  const query: Record<string, string | string[]> = { sort };
  if (q) query.q = q;
  if (category) query.category = category;
  if ((DIFFICULTIES as readonly string[]).includes(difficulty)) query.difficulty = difficulty;
  if (maxMinutes > 0) query.max_minutes = String(maxMinutes);
  if (diet.length) query.diet = diet;

  const [api, taxonomy] = await Promise.all([serverApi(), getTaxonomy()]);
  const results = unwrap(
    await api.GET("/v1/recipes", { params: { query: { ...query, limit: 24 } as never } }),
  );

  const activeFilters =
    (category ? 1 : 0) + (query.difficulty ? 1 : 0) + (maxMinutes > 0 ? 1 : 0) + diet.length;
  return (
    <div className="flex flex-col gap-4 sm:gap-6">
      <h1 className="text-2xl font-semibold sm:text-3xl">{t("title")}</h1>
      <form
        action="/search"
        role="search"
        className="flex flex-col gap-3 rounded-card border border-line bg-surface p-3 sm:gap-4 sm:p-4"
      >
        <div className="flex gap-2">
          <label htmlFor="q" className="sr-only">
            {t("query")}
          </label>
          <Input
            id="q"
            name="q"
            type="search"
            defaultValue={q}
            placeholder={t("placeholder")}
            className="flex-1 text-base sm:px-5"
          />
          <Button type="submit" className="px-4 sm:px-6">
            {t("submit")}
          </Button>
        </div>
        {sort !== DEFAULT_SORT ? <input type="hidden" name="sort" value={sort} /> : null}
        <details open={activeFilters > 0} className="group">
          <summary className="flex min-h-11 cursor-pointer list-none items-center gap-2 font-medium [&::-webkit-details-marker]:hidden">
            <ChevronDownIcon size={18} className="transition-transform group-open:rotate-180" />
            {t("filters")}{" "}
            <span className="text-ink-muted">{t("activeFilters", { count: activeFilters })}</span>
          </summary>
          <SearchFilters
            key={JSON.stringify(query)}
            q={q}
            sort={sort === DEFAULT_SORT ? "" : sort}
            initial={{
              category,
              difficulty: typeof query.difficulty === "string" ? query.difficulty : "",
              maxMinutes,
              diet,
            }}
            categories={taxonomy.categories.map((c) => ({ value: c.slug, label: c.name }))}
            diets={taxonomy.diets.map((d) => ({ value: d.code, label: d.name }))}
          />
        </details>
      </form>
      <div className="flex flex-wrap items-center justify-between gap-2">
        <Link
          href={`/swipe?${swipeQuery(query)}`}
          className="inline-flex min-h-11 items-center gap-2 rounded-full border border-line px-4 text-sm font-medium text-accent hover:bg-secondary hover:text-ink"
        >
          <SwipeIcon size={18} /> {t("swipeResults")}
        </Link>
        <SearchSort value={sort} query={query} />
      </div>
      <RecipeList
        key={JSON.stringify(query)}
        initial={results}
        source={{ kind: "search", query }}
        empty={<EmptyState art="search" title={te("title")} body={te("body")} />}
      />
    </div>
  );
}
