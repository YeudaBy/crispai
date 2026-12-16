import type { Schemas } from "@crispai/api-client";
import Image from "next/image";
import Link from "next/link";
import { useTranslations } from "next-intl";

import { useDuration } from "@/lib/use-duration";

import { recipePath } from "@/features/recipe/params";
import { ClockIcon, SoupIcon, StarIcon } from "@/components/icons";
import { imageSrc } from "@/lib/media";
import { badgeOf, VerifiedBadge } from "@/features/verification/verified-badge";

export type RecipeSummary = Schemas["RecipeSummary"];

/**
 * A recipe in a list, in the profile's style: the photo with its time on it, the title, the
 * author, then the rating and how many cooked it. No box around it. Works on server and client.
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
  const rating = recipe.stats.rating_avg ? Number(recipe.stats.rating_avg).toFixed(1) : null;
  return (
    <article className="group relative flex h-full flex-col gap-2 rounded-tile focus-within:ring-2 focus-within:ring-focus focus-within:ring-offset-4 focus-within:ring-offset-bg">
      <div className="relative aspect-square overflow-hidden rounded-tile bg-surface-2 sm:aspect-[4/3]">
        {recipe.cover?.url ? (
          <Image
            src={imageSrc(recipe.cover, "md")!}
            alt=""
            fill
            sizes="(min-width: 1024px) 33vw, 50vw"
            className="object-cover transition-transform duration-(--duration-slow) ease-out group-hover:scale-[1.03] motion-reduce:transition-none"
          />
        ) : (
          <div className="flex h-full items-center justify-center text-ink-muted/60">
            <SoupIcon size={40} stroke={1} />
          </div>
        )}
        {showStatus && status && (
          <span className="absolute start-2 top-2 rounded-full bg-surface px-2.5 py-0.5 text-xs font-medium text-ink sm:text-sm">
            {status}
          </span>
        )}
        {recipe.total_minutes ? (
          <span className="absolute start-2 bottom-2 inline-flex items-center gap-1 rounded-full bg-black/60 px-2 py-0.5 text-xs font-medium text-white tabular-nums">
            <ClockIcon size={14} /> {duration.minutes(recipe.total_minutes)}
          </span>
        ) : null}
      </div>
      <h3
        className="line-clamp-2 font-medium leading-snug text-ink transition-colors duration-200 group-hover:text-accent sm:text-lg"
        dir="auto"
      >
        <Link
          href={href ?? recipePath(recipe)}
          className="outline-none after:absolute after:inset-0"
        >
          {recipe.title}
        </Link>
      </h3>
      <p className="-mt-1 flex items-center gap-1 text-sm text-ink-muted">
        <span className="truncate">{t("by", { name: recipe.author.display_name })}</span>
        <VerifiedBadge kind={badgeOf(recipe.author)} size={14} />
      </p>
      {rating || recipe.stats.cooked > 0 ? (
        <p className="-mt-1 flex flex-wrap items-center gap-x-3 text-sm text-ink-muted tabular-nums">
          {rating && (
            <span className="inline-flex items-center gap-1">
              <StarIcon size={16} /> {rating}
            </span>
          )}
          {recipe.stats.cooked > 0 && <span>{t("cooked", { count: recipe.stats.cooked })}</span>}
        </p>
      ) : null}
    </article>
  );
}

/** Recipes two to a row on phones and three on wide screens, the same grid as a profile. */
export function RecipeGrid({ children }: { children: React.ReactNode }) {
  return (
    <ul className="grid grid-cols-2 gap-x-3 gap-y-6 sm:gap-x-5 sm:gap-y-8 lg:grid-cols-3">
      {children}
    </ul>
  );
}
