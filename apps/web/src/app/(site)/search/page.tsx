import { unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import Link from "next/link";
import { getTranslations } from "next-intl/server";

import { RecipeList } from "@/features/discover/recipe-list";
import { getTaxonomy } from "@/features/discover/taxonomy";
import { serverApi } from "@/lib/api/server";

type SearchParams = Promise<Record<string, string | string[] | undefined>>;

const SORTS = ["popular", "new", "trending"] as const;
const DIFFICULTIES = ["easy", "medium", "hard"] as const;
const TIMES = [15, 30, 45, 60, 120];

function one(value: string | string[] | undefined): string {
  return (Array.isArray(value) ? value[0] : value)?.trim() ?? "";
}

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("search");
  return { title: t("title"), robots: { index: false } };
}

export default async function SearchPage({ searchParams }: { searchParams: SearchParams }) {
  const params = await searchParams;
  const t = await getTranslations("search");
  const q = one(params.q).slice(0, 100);
  const category = one(params.category);
  const difficulty = one(params.difficulty);
  const maxMinutes = Number(one(params.max_minutes)) || 0;
  const sortParam = one(params.sort);
  const sort = (SORTS as readonly string[]).includes(sortParam) ? sortParam : "popular";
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

  const select = "min-h-11 w-full rounded-xl border border-line bg-surface px-3";
  const activeFilters =
    (category ? 1 : 0) +
    (query.difficulty ? 1 : 0) +
    (maxMinutes > 0 ? 1 : 0) +
    (sort !== "popular" ? 1 : 0) +
    diet.length;
  return (
    <div className="flex flex-col gap-4 sm:gap-6">
      <h1 className="text-2xl font-extrabold sm:text-3xl">{t("title")}</h1>
      <form
        action="/search"
        role="search"
        className="flex flex-col gap-3 rounded-card border border-line bg-surface p-3 sm:gap-4 sm:p-4"
      >
        <div className="flex gap-2">
          <label htmlFor="q" className="sr-only">
            {t("query")}
          </label>
          <input
            id="q"
            name="q"
            type="search"
            defaultValue={q}
            placeholder={t("placeholder")}
            className="min-h-12 min-w-0 flex-1 rounded-full border border-line bg-bg px-4 text-base sm:px-5 sm:text-lg"
          />
          <button
            type="submit"
            className="min-h-12 shrink-0 rounded-full bg-accent px-4 font-semibold text-accent-ink sm:px-6"
          >
            {t("submit")}
          </button>
        </div>
        <details open={activeFilters > 0} className="group">
          <summary className="flex min-h-11 cursor-pointer list-none items-center gap-2 font-semibold [&::-webkit-details-marker]:hidden">
            <span aria-hidden className="text-lg leading-none group-open:hidden">
              +
            </span>
            <span aria-hidden className="hidden text-lg leading-none group-open:inline">
              −
            </span>
            {t("filters")}{" "}
            <span className="text-ink-muted">{t("activeFilters", { count: activeFilters })}</span>
          </summary>
          <div className="flex flex-col gap-4 pt-2">
            <div className="grid grid-cols-2 gap-3 md:grid-cols-4">
              <label className="flex min-w-0 flex-col gap-1 text-sm font-semibold">
                {t("category")}
                <select name="category" defaultValue={category} className={select}>
                  <option value="">{t("anyCategory")}</option>
                  {taxonomy.categories.map((c) => (
                    <option key={c.id} value={c.slug}>
                      {c.name}
                    </option>
                  ))}
                </select>
              </label>
              <label className="flex min-w-0 flex-col gap-1 text-sm font-semibold">
                {t("difficulty")}
                <select name="difficulty" defaultValue={query.difficulty ?? ""} className={select}>
                  <option value="">{t("anyDifficulty")}</option>
                  {DIFFICULTIES.map((d) => (
                    <option key={d} value={d}>
                      {t(d)}
                    </option>
                  ))}
                </select>
              </label>
              <label className="flex min-w-0 flex-col gap-1 text-sm font-semibold">
                {t("maxTime")}
                <select
                  name="max_minutes"
                  defaultValue={maxMinutes ? String(maxMinutes) : ""}
                  className={select}
                >
                  <option value="">{t("anyTime")}</option>
                  {TIMES.map((m) => (
                    <option key={m} value={m}>
                      {t("upTo", { count: m })}
                    </option>
                  ))}
                </select>
              </label>
              <label className="flex min-w-0 flex-col gap-1 text-sm font-semibold">
                {t("sort")}
                <select name="sort" defaultValue={sort} className={select}>
                  {SORTS.map((s) => (
                    <option key={s} value={s}>
                      {t(s)}
                    </option>
                  ))}
                </select>
              </label>
            </div>
            <fieldset className="flex flex-wrap gap-2">
              <legend className="mb-1 text-sm font-semibold">{t("diet")}</legend>
              {taxonomy.diets.map((d) => (
                <label
                  key={d.code}
                  className="inline-flex min-h-11 cursor-pointer items-center gap-2 rounded-full border border-line px-3 has-[:checked]:border-fresh has-[:checked]:bg-fresh-soft"
                >
                  <input
                    type="checkbox"
                    name="diet"
                    value={d.code}
                    defaultChecked={diet.includes(d.code)}
                  />
                  {d.name}
                </label>
              ))}
            </fieldset>
            <div className="flex gap-3">
              <button
                type="submit"
                className="min-h-11 rounded-full bg-accent px-6 font-semibold text-accent-ink"
              >
                {t("submit")}
              </button>
              <Link
                href="/search"
                className="inline-flex min-h-11 items-center px-3 font-semibold text-accent"
              >
                {t("clear")}
              </Link>
            </div>
          </div>
        </details>
      </form>
      <RecipeList
        key={JSON.stringify(query)}
        initial={results}
        source={{ kind: "search", query }}
        empty={t("noResults")}
      />
    </div>
  );
}
