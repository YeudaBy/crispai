import { unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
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
        <p className="text-muted-foreground">{t("hint")}</p>
      </div>
      <form action="/pantry" className="flex flex-col gap-3 sm:flex-row">
        <label htmlFor="have" className="sr-only">
          {t("title")}
        </label>
        <Input
          id="have"
          name="have"
          defaultValue={have.join(", ")}
          placeholder={t("placeholder")}
          dir="auto"
          className="min-w-0 flex-1 px-4"
        />
        <Button type="submit" className="px-6">
          {t("submit")}
        </Button>
      </form>
      {results &&
        (results.items.length === 0 ? (
          <p className="text-ink-muted">{t("none")}</p>
        ) : (
          <section className="flex flex-col gap-3">
            <h2 className="text-xl font-medium">{t("results")}</h2>
            <ul className="grid grid-cols-2 gap-x-3 gap-y-6 sm:gap-x-5 sm:gap-y-8 lg:grid-cols-3">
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
