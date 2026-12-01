import type { Schemas } from "@crispai/api-client";
import Image from "next/image";
import Link from "next/link";
import { useTranslations } from "next-intl";

import { recipePath } from "@/features/recipe/params";
import { ClockIcon, HeartIcon, SoupIcon, StarIcon } from "@/components/icons";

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
    <article className="group relative flex h-full flex-row items-center gap-1 overflow-hidden rounded-card border border-line bg-surface p-2 transition-[border-radius,border-color] duration-200 focus-within:ring-2 focus-within:ring-focus hover:rounded-[2.25rem] hover:border-accent sm:flex-col sm:items-stretch sm:gap-0 sm:p-0">
      <div className="shape-cookie relative aspect-square w-24 shrink-0 bg-surface-2 sm:aspect-[4/3] sm:w-auto sm:mask-none">
        {recipe.cover?.url ? (
          <Image
            src={recipe.cover.url}
            alt=""
            fill
            sizes="(min-width: 1024px) 33vw, (min-width: 640px) 50vw, 112px"
            className="object-cover"
          />
        ) : (
          <div className="flex h-full items-center justify-center text-ink-muted/60">
            <SoupIcon size={40} stroke={1} />
          </div>
        )}
        {showStatus && status && (
          <span className="absolute start-1 top-1 rounded-full bg-surface px-2 py-0.5 text-xs font-semibold sm:start-2 sm:top-2 sm:px-3 sm:py-1 sm:text-sm">
            {status}
          </span>
        )}
      </div>
      <div className="flex min-w-0 flex-1 flex-col gap-1 p-3 sm:p-4">
        <h3 className="line-clamp-2 text-base font-bold leading-snug sm:text-lg" dir="auto">
          <Link
            href={href ?? recipePath(recipe)}
            className="outline-none after:absolute after:inset-0"
          >
            {recipe.title}
          </Link>
        </h3>
        <p className="truncate text-sm text-ink-muted">
          {t("by", { name: recipe.author.display_name })}
        </p>
        <p className="mt-auto flex flex-wrap gap-x-3 pt-1 text-sm text-ink-muted sm:pt-2">
          {recipe.total_minutes ? (
            <span className="inline-flex items-center gap-1">
              <ClockIcon size={16} /> {t("minutes", { count: recipe.total_minutes })}
            </span>
          ) : null}
          {recipe.stats.likes ? (
            <span className="inline-flex items-center gap-1">
              <HeartIcon size={16} /> {t("likes", { count: recipe.stats.likes })}
            </span>
          ) : null}
          {recipe.stats.rating_avg ? (
            <span className="inline-flex items-center gap-1">
              <StarIcon size={16} /> {Number(recipe.stats.rating_avg).toFixed(1)}
            </span>
          ) : null}
        </p>
      </div>
    </article>
  );
}

export function RecipeGrid({ children }: { children: React.ReactNode }) {
  return <ul className="grid gap-3 sm:grid-cols-2 sm:gap-4 lg:grid-cols-3">{children}</ul>;
}
