import type { Schemas } from "@crispai/api-client";
import Image from "next/image";
import Link from "next/link";
import { useTranslations } from "next-intl";

import { recipePath } from "@/features/recipe/params";

export type RecipeSummary = Schemas["RecipeSummary"];

/** A recipe in a grid: cover, title, author and a few numbers. Works on server and client. */
export function RecipeCard({
  recipe,
  showStatus = false,
  href,
}: {
  recipe: RecipeSummary;
  showStatus?: boolean;
  href?: string;
}) {
  const t = useTranslations("card");
  const status =
    recipe.status === "draft"
      ? t("draft")
      : recipe.status === "archived"
        ? t("archived")
        : recipe.visibility === "private"
          ? t("private")
          : recipe.visibility === "unlisted"
            ? t("unlisted")
            : null;
  return (
    <article className="group relative flex h-full flex-col overflow-hidden rounded-card border border-line bg-surface focus-within:ring-2 focus-within:ring-focus hover:border-accent">
      <div className="relative aspect-[4/3] bg-surface-2">
        {recipe.cover?.url ? (
          <Image
            src={recipe.cover.url}
            alt=""
            fill
            sizes="(min-width: 1024px) 33vw, (min-width: 640px) 50vw, 100vw"
            className="object-cover"
          />
        ) : (
          <div aria-hidden className="flex h-full items-center justify-center text-5xl">
            🍲
          </div>
        )}
        {showStatus && status && (
          <span className="absolute start-2 top-2 rounded-full bg-surface px-3 py-1 text-sm font-semibold">
            {status}
          </span>
        )}
      </div>
      <div className="flex flex-1 flex-col gap-1 p-4">
        <h3 className="text-lg font-bold leading-snug" dir="auto">
          <Link
            href={href ?? recipePath(recipe)}
            className="outline-none after:absolute after:inset-0"
          >
            {recipe.title}
          </Link>
        </h3>
        <p className="text-sm text-ink-muted">{t("by", { name: recipe.author.display_name })}</p>
        <p className="mt-auto flex flex-wrap gap-x-3 pt-2 text-sm text-ink-muted">
          {recipe.total_minutes ? (
            <span>⏱ {t("minutes", { count: recipe.total_minutes })}</span>
          ) : null}
          {recipe.stats.likes ? <span>♥ {t("likes", { count: recipe.stats.likes })}</span> : null}
          {recipe.stats.rating_avg ? (
            <span>★ {Number(recipe.stats.rating_avg).toFixed(1)}</span>
          ) : null}
        </p>
      </div>
    </article>
  );
}

export function RecipeGrid({ children }: { children: React.ReactNode }) {
  return <ul className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">{children}</ul>;
}
