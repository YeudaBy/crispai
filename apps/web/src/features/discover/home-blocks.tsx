import Image from "next/image";
import Link from "next/link";
import { useTranslations } from "next-intl";

import { ArrowNarrowIcon, ChefHatIcon, SoupIcon } from "@/components/icons";
import { hasTaxonomyIcon, TaxonomyIcon } from "@/components/taxonomy-icon";
import { UserAvatar } from "@/components/user-avatar";
import { landingPath } from "@/features/landing/landing";
import { recipePath } from "@/features/recipe/params";
import { useDuration } from "@/lib/use-duration";

import { hueStyle } from "./category-hue";
import type { RecipeSummary } from "./recipe-card";
import { type ImageSize, imageSrc } from "@/lib/media";

/** "35 דק׳ · קל": the two facts people pick a recipe by at a glance. */
function useQuickFacts() {
  const duration = useDuration();
  const t = useTranslations("recipe");
  return (recipe: RecipeSummary) =>
    [
      recipe.total_minutes ? duration.minutes(recipe.total_minutes) : null,
      recipe.difficulty ? t(`difficulty.${recipe.difficulty}`) : null,
    ]
      .filter(Boolean)
      .join(" · ");
}

/**
 * Section heading with its small icon, and an optional "see all" link at the end of the line:
 * a thin arrow pointing the way the page reads, named for screen readers by `moreLabel`.
 */
export function HomeSection({
  title,
  icon: Icon,
  more,
  moreLabel,
  children,
}: {
  title: string;
  icon?: React.ComponentType<{ size?: number; className?: string }>;
  more?: string;
  moreLabel?: string;
  children: React.ReactNode;
}) {
  return (
    <section className="flex flex-col gap-3 sm:gap-5">
      <div className="flex items-center justify-between gap-4">
        <h2 className="flex items-center gap-2 text-xl sm:gap-3 sm:text-3xl">
          {Icon && <Icon size={24} className="shrink-0 text-accent sm:size-8" />}
          {title}
        </h2>
        {more && (
          <Link
            href={more}
            aria-label={moreLabel}
            title={moreLabel}
            className="-me-2 inline-flex size-11 shrink-0 items-center justify-center rounded-full text-ink-soft transition-colors outline-none hover:bg-surface-2 hover:text-accent focus-visible:ring-2 focus-visible:ring-focus"
          >
            <ArrowNarrowIcon size={28} className="rtl:-scale-x-100" />
          </Link>
        )}
      </div>
      {children}
    </section>
  );
}

export function CategoryCircles({
  label,
  allLabel,
  categories,
}: {
  label: string;
  allLabel: string;
  categories: readonly { id: string; slug: string; name: string }[];
}) {
  const items = [
    { key: "all", href: "/search", name: allLabel, icon: "all" },
    ...categories.map((c) => ({
      key: c.id,
      href: landingPath("category", c.slug),
      name: c.name,
      icon: c.slug,
    })),
  ];
  return (
    <nav aria-label={label} className="-mx-3 sm:mx-0">
      <ul className="flex snap-x scroll-px-3 gap-2 overflow-x-auto px-3 pb-1 [scrollbar-width:none] sm:flex-wrap sm:gap-3 sm:overflow-visible sm:px-0 [&::-webkit-scrollbar]:hidden">
        {items.map(({ key, href, name, icon }) => (
          <li key={key} className="shrink-0 snap-start">
            <Link
              href={href}
              className="group flex w-[4.5rem] flex-col items-center gap-1.5 rounded-tile py-1 outline-none sm:w-20"
            >
              <span
                style={hueStyle(icon)}
                className="hue-tile grid size-[3.75rem] place-items-center rounded-[1.375rem] transition-[background-color,color,transform] duration-200 group-hover:hue-tile-on group-active:scale-95 group-focus-visible:ring-2 group-focus-visible:ring-focus motion-reduce:transition-none sm:size-16"
              >
                {hasTaxonomyIcon(icon) ? (
                  <TaxonomyIcon name={icon} className="size-7" />
                ) : (
                  <ChefHatIcon size={26} />
                )}
              </span>
              <span className="line-clamp-2 text-center text-xs font-medium leading-tight text-ink-soft group-hover:text-ink">
                {name}
              </span>
            </Link>
          </li>
        ))}
      </ul>
    </nav>
  );
}

function Cover({ recipe, sizes, size }: { recipe: RecipeSummary; sizes: string; size: ImageSize }) {
  return recipe.cover?.url ? (
    <Image src={imageSrc(recipe.cover, size)!} alt="" fill sizes={sizes} className="object-cover" />
  ) : (
    <div className="flex h-full items-center justify-center text-ink-muted/60">
      <SoupIcon size={40} stroke={1} />
    </div>
  );
}

/**
 * A carousel of tall recipe cards that scrolls sideways, snapping to each card. The photo fills
 * the card, with the title and time · difficulty over a dark fade at the bottom; the next card
 * peeks in cropped at the edge. Where the browser supports scroll-driven animations, a card
 * narrows as it slides off either edge (globals.css, `.browse-card`), like Android's carousel.
 */
export function RecipeRow({ recipes, label }: { recipes: RecipeSummary[]; label: string }) {
  const facts = useQuickFacts();
  return (
    <ul
      aria-label={label}
      className="-mx-3 flex snap-x scroll-px-3 gap-2 overflow-x-auto px-3 pb-2 [scrollbar-width:none] sm:mx-0 sm:gap-3 sm:px-0 [&::-webkit-scrollbar]:hidden"
    >
      {recipes.map((recipe) => (
        <li key={recipe.id} className="browse-card w-44 shrink-0 snap-start sm:w-60">
          <article className="group relative aspect-[3/4] overflow-hidden rounded-[1.25rem] bg-surface-2 focus-within:ring-2 focus-within:ring-focus focus-within:ring-offset-4 focus-within:ring-offset-bg">
            <div className="absolute inset-0 transition-transform duration-500 group-hover:scale-[1.03]">
              <Cover recipe={recipe} size="md" sizes="(min-width: 640px) 240px, 176px" />
            </div>
            <div className="browse-card-text absolute inset-x-0 bottom-0 flex flex-col gap-0.5 bg-gradient-to-t from-black/80 via-black/45 to-transparent p-3 pt-12">
              <h3
                dir="auto"
                className="line-clamp-2 text-sm font-semibold leading-snug text-white sm:text-base"
              >
                <Link
                  href={recipePath(recipe)}
                  className="outline-none after:absolute after:inset-0"
                >
                  {recipe.title}
                </Link>
              </h3>
              <p className="text-xs text-white/85 tabular-nums sm:text-sm">{facts(recipe)}</p>
            </div>
          </article>
        </li>
      ))}
    </ul>
  );
}

/** One recipe given the whole width: a big photo, then the title and who made it. */
export function FeaturedRecipe({ recipe }: { recipe: RecipeSummary }) {
  const facts = useQuickFacts();
  const line = facts(recipe);
  return (
    <article className="group relative overflow-hidden rounded-tile border border-line bg-surface focus-within:ring-2 focus-within:ring-focus focus-within:ring-offset-4 focus-within:ring-offset-bg sm:grid sm:grid-cols-[3fr_2fr]">
      <div className="relative aspect-[16/9] bg-surface-2 sm:aspect-auto sm:min-h-72">
        <Cover recipe={recipe} size="lg" sizes="(min-width: 640px) 60vw, 100vw" />
      </div>
      <div className="flex flex-col gap-2 p-4 sm:justify-center sm:gap-3 sm:p-8">
        <h3
          dir="auto"
          className="text-balance font-display text-xl font-medium leading-snug text-ink transition-colors group-hover:text-accent sm:text-3xl"
        >
          <Link href={recipePath(recipe)} className="outline-none after:absolute after:inset-0">
            {recipe.title}
          </Link>
        </h3>
        {recipe.description && (
          <p dir="auto" className="line-clamp-2 hidden text-ink-soft sm:block">
            {recipe.description}
          </p>
        )}
        <p className="flex items-center gap-2 text-sm text-ink-muted">
          <UserAvatar user={recipe.author} face="small" className="size-6" />
          <span className="truncate text-ink-soft">{recipe.author.display_name}</span>
          {line && <span className="shrink-0 tabular-nums">· {line}</span>}
        </p>
      </div>
    </article>
  );
}

/** The moods people search by, as plain search links (the app's home has the same row). */
export const MOODS = [
  { key: "quick", query: "max_minutes=30" },
  { key: "easy", query: "difficulty=easy" },
  { key: "vegetarian", query: "diet=vegetarian" },
  { key: "glutenFree", query: "diet=gluten_free" },
] as const;

export function MoodLinks({ label }: { label: string }) {
  const t = useTranslations("home.moods");
  return (
    <nav aria-label={label} className="-mx-3 sm:mx-0">
      <ul className="flex gap-2 overflow-x-auto px-3 pb-1 [scrollbar-width:none] sm:flex-wrap sm:overflow-visible sm:px-0 [&::-webkit-scrollbar]:hidden">
        {MOODS.map(({ key, query }) => (
          <li key={key} className="shrink-0">
            <Link
              href={`/search?${query}`}
              className="inline-flex min-h-11 items-center rounded-full border border-line bg-surface px-4 text-sm text-ink transition-colors duration-(--duration-fast) outline-none hover:border-ink-muted focus-visible:ring-2 focus-visible:ring-focus"
            >
              {t(key)}
            </Link>
          </li>
        ))}
      </ul>
    </nav>
  );
}
