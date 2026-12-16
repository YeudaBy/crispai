import { unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { DIFFICULTIES } from "@/features/discover/filters";
import { SearchFilters } from "@/features/discover/search-filters";
import { getTaxonomy } from "@/features/discover/taxonomy";
import { BATCH } from "@/features/swipe/model";
import { SwipeDeck } from "@/features/swipe/swipe-deck";
import { serverApi } from "@/lib/api/server";
import { getViewer } from "@/lib/session/server";
import { ChevronDownIcon } from "@/components/icons";

type SearchParams = Promise<Record<string, string | string[] | undefined>>;

function one(value: string | string[] | undefined): string {
  return (Array.isArray(value) ? value[0] : value)?.trim() ?? "";
}

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("swipe");
  return { title: t("title"), description: t("metaDescription"), robots: { index: false } };
}

/** "מה בא לי?": the swipe deck, with the search page's filters. */
export default async function SwipePage({ searchParams }: { searchParams: SearchParams }) {
  const params = await searchParams;
  const t = await getTranslations("swipe");
  const ts = await getTranslations("search");
  const category = one(params.category);
  const difficulty = one(params.difficulty);
  const maxMinutes = Number(one(params.max_minutes)) || 0;
  const diet = ([] as string[])
    .concat(params.diet ?? [])
    .filter(Boolean)
    .slice(0, 8);

  const query: Record<string, string | string[]> = {};
  if (category) query.category = category;
  if ((DIFFICULTIES as readonly string[]).includes(difficulty)) query.difficulty = difficulty;
  if (maxMinutes > 0) query.max_minutes = String(Math.min(maxMinutes, 1440));
  if (diet.length) query.diet = diet;

  const [api, taxonomy, viewer] = await Promise.all([serverApi(), getTaxonomy(), getViewer()]);
  const deck = unwrap(
    await api.GET("/v1/swipe/deck", { params: { query: { ...query, limit: BATCH } as never } }),
  );
  const activeFilters =
    (category ? 1 : 0) + (query.difficulty ? 1 : 0) + (maxMinutes > 0 ? 1 : 0) + diet.length;

  return (
    <div className="flex flex-col gap-4 sm:gap-6">
      <header className="flex flex-col gap-1">
        <h1 className="text-2xl font-semibold sm:text-3xl">{t("title")}</h1>
        <p className="text-ink-muted">{t("intro")}</p>
      </header>
      <form
        action="/swipe"
        className="flex flex-col gap-3 rounded-card border border-line bg-surface p-3 sm:p-4"
      >
        <details open={activeFilters > 0} className="group">
          <summary className="flex min-h-11 cursor-pointer list-none items-center gap-2 font-medium [&::-webkit-details-marker]:hidden">
            <ChevronDownIcon size={18} className="transition-transform group-open:rotate-180" />
            {t("filters")}{" "}
            <span className="text-ink-muted">{ts("activeFilters", { count: activeFilters })}</span>
          </summary>
          <SearchFilters
            key={JSON.stringify(query)}
            q=""
            action="/swipe"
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
      <SwipeDeck
        key={JSON.stringify(query)}
        initial={deck.items}
        query={query}
        signedIn={Boolean(viewer)}
        filtered={activeFilters > 0}
        dietNames={Object.fromEntries(taxonomy.diets.map((d) => [d.code, d.name]))}
      />
    </div>
  );
}
