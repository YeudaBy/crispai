import { unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { RecipeCard } from "@/features/discover/recipe-card";
import { serverApi } from "@/lib/api/server";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("pantry");
  return { title: t("title"), robots: { index: false } };
}

/** "I have tomatoes, pasta and rice: what can I make?" */
export default async function PantryPage({
  searchParams,
}: {
  searchParams: Promise<{ have?: string }>;
}) {
  const { have: raw = "" } = await searchParams;
  const t = await getTranslations("pantry");
  const have = raw
    .split(/[,،\n]/)
    .map((s) => s.trim())
    .filter(Boolean)
    .slice(0, 12);
  const results = have.length
    ? unwrap(
        await (
          await serverApi()
        ).GET("/v1/recipes/by-ingredients", {
          params: { query: { have, limit: 30 } },
        }),
      )
    : null;

  return (
    <div className="flex flex-col gap-6">
      <div className="flex flex-col gap-2">
        <h1 className="text-2xl font-semibold sm:text-3xl">{t("title")}</h1>
        <p className="text-ink-muted">{t("hint")}</p>
      </div>
      <form action="/pantry" className="flex flex-col gap-3 sm:flex-row">
        <label htmlFor="have" className="sr-only">
          {t("title")}
        </label>
        <input
          id="have"
          name="have"
          defaultValue={have.join(", ")}
          placeholder={t("placeholder")}
          dir="auto"
          className="min-h-11 min-w-0 flex-1 rounded-card border border-line bg-surface px-5 text-base"
        />
        <button
          type="submit"
          className="min-h-11 rounded-card bg-accent px-6 font-medium text-accent-ink"
        >
          {t("submit")}
        </button>
      </form>
      {results &&
        (results.items.length === 0 ? (
          <p className="text-ink-muted">{t("none")}</p>
        ) : (
          <section className="flex flex-col gap-3">
            <h2 className="text-xl font-medium">{t("results")}</h2>
            <ul className="grid gap-3 sm:grid-cols-2 sm:gap-4 lg:grid-cols-3">
              {results.items.map((m) => (
                <li key={m.recipe.id} className="flex flex-col gap-1">
                  <RecipeCard recipe={m.recipe} />
                  <p className="px-1 text-sm">
                    <span className="text-fresh">{t("uses", { items: m.matched.join(", ") })}</span>
                    {" · "}
                    <span className="text-ink-muted">
                      {m.missing_count === 0
                        ? t("missingNone")
                        : t("missing", { count: m.missing_count })}
                    </span>
                  </p>
                </li>
              ))}
            </ul>
          </section>
        ))}
    </div>
  );
}
