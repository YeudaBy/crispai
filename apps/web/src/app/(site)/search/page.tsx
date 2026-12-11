import { unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import Link from "next/link";
import { getTranslations } from "next-intl/server";

import { RecipeList } from "@/features/discover/recipe-list";
import { getTaxonomy } from "@/features/discover/taxonomy";
import { serverApi } from "@/lib/api/server";
import { ChevronDownIcon } from "@/components/icons";
import { Button } from "@/components/ui/button";
import { Checkbox } from "@/components/ui/checkbox";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { FilterSelect } from "@/features/discover/filter-select";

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

  const activeFilters =
    (category ? 1 : 0) +
    (query.difficulty ? 1 : 0) +
    (maxMinutes > 0 ? 1 : 0) +
    (sort !== "popular" ? 1 : 0) +
    diet.length;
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
        <details open={activeFilters > 0} className="group">
          <summary className="flex min-h-11 cursor-pointer list-none items-center gap-2 font-medium [&::-webkit-details-marker]:hidden">
            <ChevronDownIcon size={18} className="transition-transform group-open:rotate-180" />
            {t("filters")}{" "}
            <span className="text-ink-muted">{t("activeFilters", { count: activeFilters })}</span>
          </summary>
          <div className="flex flex-col gap-4 pt-2">
            <div className="grid grid-cols-2 gap-3 md:grid-cols-4">
              <FilterSelect
                name="category"
                label={t("category")}
                defaultValue={category}
                anyLabel={t("anyCategory")}
                options={taxonomy.categories.map((c) => ({ value: c.slug, label: c.name }))}
              />
              <FilterSelect
                name="difficulty"
                label={t("difficulty")}
                defaultValue={typeof query.difficulty === "string" ? query.difficulty : ""}
                anyLabel={t("anyDifficulty")}
                options={DIFFICULTIES.map((d) => ({ value: d, label: t(d) }))}
              />
              <FilterSelect
                name="max_minutes"
                label={t("maxTime")}
                defaultValue={maxMinutes ? String(maxMinutes) : ""}
                anyLabel={t("anyTime")}
                options={TIMES.map((m) => ({ value: String(m), label: t("upTo", { count: m }) }))}
              />
              <FilterSelect
                name="sort"
                label={t("sort")}
                defaultValue={sort}
                options={SORTS.map((s) => ({ value: s, label: t(s) }))}
              />
            </div>
            <fieldset className="flex flex-wrap gap-2">
              <legend className="mb-1 text-sm font-medium">{t("diet")}</legend>
              {taxonomy.diets.map((d) => (
                <Label
                  key={d.code}
                  className="min-h-11 cursor-pointer rounded-full border border-line px-3 font-normal has-[[data-state=checked]]:border-fresh has-[[data-state=checked]]:bg-fresh-soft"
                >
                  <Checkbox name="diet" value={d.code} defaultChecked={diet.includes(d.code)} />
                  {d.name}
                </Label>
              ))}
            </fieldset>
            <div className="flex gap-3">
              <Button type="submit" className="px-6">
                {t("submit")}
              </Button>
              <Button asChild variant="link" className="px-3 no-underline">
                <Link href="/search">{t("clear")}</Link>
              </Button>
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
