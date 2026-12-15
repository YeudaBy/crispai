import Image from "next/image";
import Link from "next/link";
import { useTranslations } from "next-intl";

import { ClockIcon, SoupIcon, StarIcon } from "@/components/icons";
import type { RecipeSummary } from "@/features/discover/recipe-card";
import { recipePath } from "@/features/recipe/params";
import { imageSrc } from "@/lib/media";
import { useDuration } from "@/lib/use-duration";

/**
 * The recipe a profile leads with: the one people liked most, once there are enough recipes for a
 * pick to mean something. Returns the pick and the rest, in their order.
 */
export function pickFeatured(recipes: RecipeSummary[]): {
  featured: RecipeSummary | null;
  rest: RecipeSummary[];
} {
  if (recipes.length < 4) return { featured: null, rest: recipes };
  const best = recipes.reduce((a, b) => (b.stats.likes > a.stats.likes ? b : a));
  if (!best.stats.likes || !best.cover?.url) return { featured: null, rest: recipes };
  return { featured: best, rest: recipes.filter((r) => r.id !== best.id) };
}

function Facts({ recipe, withTime = false }: { recipe: RecipeSummary; withTime?: boolean }) {
  const t = useTranslations("profile");
  const duration = useDuration();
  const rating = recipe.stats.rating_avg ? Number(recipe.stats.rating_avg).toFixed(1) : null;
  return (
    <>
      {rating && (
        <span className="inline-flex items-center gap-1">
          <StarIcon size={16} /> {rating}
        </span>
      )}
      {recipe.stats.cooked > 0 && <span>{t("cookedCount", { count: recipe.stats.cooked })}</span>}
      {withTime && recipe.total_minutes ? (
        <span className="inline-flex items-center gap-1">
          <ClockIcon size={16} /> {duration.minutes(recipe.total_minutes)}
        </span>
      ) : null}
    </>
  );
}

/** The most-liked recipe as a wide photo with its title and numbers over it. */
export function FeaturedRecipe({ recipe }: { recipe: RecipeSummary }) {
  const t = useTranslations("profile");
  return (
    <article className="group relative aspect-[16/10] overflow-hidden rounded-card bg-surface-2 text-white focus-within:ring-2 focus-within:ring-focus focus-within:ring-offset-4 focus-within:ring-offset-bg sm:col-span-2 sm:row-span-2 sm:aspect-auto sm:min-h-80">
      <Image
        src={imageSrc(recipe.cover, "lg")!}
        alt=""
        fill
        sizes="(min-width: 1024px) 560px, 100vw"
        className="object-cover transition-transform duration-(--duration-slow) ease-out group-hover:scale-[1.02]"
      />
      <div className="absolute inset-0 bg-linear-to-b from-transparent from-40% to-black/75" />
      <span className="absolute start-3 top-3 rounded-full bg-primary px-3 py-1 text-sm font-semibold text-primary-foreground sm:start-4 sm:top-4">
        {t("mostLoved")}
      </span>
      <div className="absolute inset-x-4 bottom-4 flex flex-col gap-1 sm:inset-x-6 sm:bottom-6">
        <h3 className="font-display text-2xl leading-tight font-semibold sm:text-3xl" dir="auto">
          <Link href={recipePath(recipe)} className="outline-none after:absolute after:inset-0">
            {recipe.title}
          </Link>
        </h3>
        <p className="flex flex-wrap items-center gap-x-3 text-sm tabular-nums sm:text-base">
          <Facts recipe={recipe} withTime />
        </p>
      </div>
    </article>
  );
}

/** A recipe on a profile: the photo with its time on it, the title, the rating and cooked count. */
export function ProfileRecipeCard({ recipe }: { recipe: RecipeSummary }) {
  const duration = useDuration();
  return (
    <article className="group relative flex flex-col gap-2 rounded-tile focus-within:ring-2 focus-within:ring-focus focus-within:ring-offset-4 focus-within:ring-offset-bg">
      <div className="relative aspect-square overflow-hidden rounded-tile bg-surface-2 sm:aspect-[4/3]">
        {recipe.cover?.url ? (
          <Image
            src={imageSrc(recipe.cover, "md")!}
            alt=""
            fill
            sizes="(min-width: 1024px) 280px, 50vw"
            className="object-cover transition-transform duration-(--duration-slow) ease-out group-hover:scale-[1.03]"
          />
        ) : (
          <div className="flex h-full items-center justify-center text-ink-muted/60">
            <SoupIcon size={40} stroke={1} />
          </div>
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
        <Link href={recipePath(recipe)} className="outline-none after:absolute after:inset-0">
          {recipe.title}
        </Link>
      </h3>
      <p className="-mt-1 flex flex-wrap items-center gap-x-3 text-sm text-ink-muted tabular-nums">
        <Facts recipe={recipe} />
      </p>
    </article>
  );
}

/** The profile's recipes: the featured one large, then a grid. */
export function ProfileRecipes({ recipes }: { recipes: RecipeSummary[] }) {
  const { featured, rest } = pickFeatured(recipes);
  return (
    <ul className="grid grid-cols-2 gap-x-3 gap-y-6 sm:gap-x-5 sm:gap-y-8 lg:grid-cols-3">
      {featured && (
        <li className="col-span-2 sm:row-span-2">
          <FeaturedRecipe recipe={featured} />
        </li>
      )}
      {rest.map((recipe) => (
        <li key={recipe.id}>
          <ProfileRecipeCard recipe={recipe} />
        </li>
      ))}
    </ul>
  );
}
