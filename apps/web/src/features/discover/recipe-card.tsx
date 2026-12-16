import type { Schemas } from "@crispai/api-client";
import Image from "next/image";
import Link from "next/link";
import { useTranslations } from "next-intl";

import { useDuration } from "@/lib/use-duration";

import { recipePath } from "@/features/recipe/params";
import { ClockIcon, HeartIcon, SoupIcon, StarIcon } from "@/components/icons";
import { imageSrc } from "@/lib/media";
import { badgeOf, VerifiedBadge } from "@/features/verification/verified-badge";

export type RecipeSummary = Schemas["RecipeSummary"];

/**
 * A recipe in a list: photo, title, author and a few numbers. No box around it; the grid
 * separates items with space (and hairlines on phones). Works on server and client.
 */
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
  const duration = useDuration();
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
    <article className="group relative flex h-full flex-row items-start gap-4 rounded-tile focus-within:ring-2 focus-within:ring-focus focus-within:ring-offset-4 focus-within:ring-offset-bg sm:flex-col sm:gap-3">
      <div className="relative aspect-square w-24 shrink-0 overflow-hidden rounded-tile bg-surface-2 sm:aspect-[4/3] sm:w-full">
        {recipe.cover?.url ? (
          <Image
            src={imageSrc(recipe.cover, "md")!}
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
          <span className="absolute start-1 top-1 rounded-full bg-surface px-2 py-0.5 text-xs font-medium text-ink sm:start-2 sm:top-2 sm:px-3 sm:py-1 sm:text-sm">
            {status}
          </span>
        )}
      </div>
      <div className="flex min-w-0 flex-1 flex-col gap-1">
        <h3
          className="line-clamp-2 font-display text-lg font-medium leading-snug text-ink transition-colors duration-200 group-hover:text-accent sm:text-xl"
          dir="auto"
        >
          <Link
            href={href ?? recipePath(recipe)}
            className="outline-none after:absolute after:inset-0"
          >
            {recipe.title}
          </Link>
        </h3>
        <p className="flex items-center gap-1 text-sm text-ink-muted">
          <span className="truncate">{t("by", { name: recipe.author.display_name })}</span>
          <VerifiedBadge kind={badgeOf(recipe.author)} size={14} />
        </p>
        <p className="flex flex-wrap gap-x-3 text-sm text-ink-muted tabular-nums">
          {recipe.total_minutes ? (
            <span className="inline-flex items-center gap-1">
              <ClockIcon size={16} /> {duration.minutes(recipe.total_minutes)}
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
  return (
    <ul className="grid divide-y divide-line sm:grid-cols-2 sm:gap-x-6 sm:gap-y-10 sm:divide-y-0 lg:grid-cols-3 [&>li]:py-4 sm:[&>li]:py-0">
      {children}
    </ul>
  );
}
