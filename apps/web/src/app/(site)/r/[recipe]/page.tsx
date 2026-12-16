import type { Metadata } from "next";
import { notFound, permanentRedirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { getRecipe } from "@/features/recipe/data";
import { DietBadges } from "@/features/recipe/diet-badges";
import { landingPath } from "@/features/landing/landing";
import { recipeBreadcrumbJsonLd, recipeJsonLd, serializeJsonLd } from "@/features/recipe/jsonld";
import { FactsCard } from "@/features/recipe/facts-card";
import { parseRecipeParam, recipePath } from "@/features/recipe/params";
import { RecipeBody } from "@/features/recipe/recipe-body";
import { RecipeHero } from "@/features/recipe/recipe-hero";
import { RecipeLinks } from "@/features/recipe/recipe-links";
import { hasShareImages, SHARE_IMAGES, shareImagePath } from "@/features/recipe/share-image";
import { Comments } from "@/features/social/comments";
import { Cooked } from "@/features/social/cooked";
import { Reactions } from "@/features/social/reactions";
import { RecipeActions } from "@/features/social/recipe-actions";
import { RateCard } from "@/features/social/star-rating";
import Link from "next/link";
import { getViewer } from "@/lib/session/server";

import { textDirection } from "@/lib/direction";
import {
  absoluteUrl,
  baseOpenGraph,
  DEFAULT_OG_IMAGE,
  isIndexableRecipe,
  robotsFor,
  snippet,
} from "@/lib/seo";
import { hasTaxonomyIcon, TaxonomyIcon } from "@/components/taxonomy-icon";
import { ChefHatIcon, CommentIcon, ForkIcon, StarFilledIcon } from "@/components/icons";
import { UserAvatar } from "@/components/user-avatar";
import { badgeOf, VerifiedBadge } from "@/features/verification/verified-badge";

type Props = { params: Promise<{ recipe: string }> };

async function load(params: Props["params"]) {
  const { recipe: param } = await params;
  const parsed = parseRecipeParam(param);
  if (!parsed) notFound();
  const recipe = await getRecipe(parsed.id);
  if (!recipe) notFound();
  return { recipe, slug: parsed.slug };
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { recipe } = await load(params);
  const path = recipePath(recipe);
  const description = recipe.description
    ? snippet(recipe.description)
    : snippet(recipe.ingredient_sections.flatMap((s) => s.items.map((i) => i.name)).join(", "));
  // The card is drawn to 1200 × 630 with the title over the cover; private recipes and
  // drafts have none, so they keep the cover (or the site image).
  const cover = hasShareImages(recipe)
    ? {
        url: shareImagePath(recipe, "card"),
        width: SHARE_IMAGES.card.width,
        height: SHARE_IMAGES.card.height,
        alt: recipe.title,
      }
    : recipe.cover?.url
      ? {
          url: recipe.cover.url,
          ...(recipe.cover.width ? { width: recipe.cover.width } : {}),
          ...(recipe.cover.height ? { height: recipe.cover.height } : {}),
          alt: recipe.cover.alt ?? recipe.title,
        }
      : DEFAULT_OG_IMAGE;
  return {
    title: recipe.title,
    ...(description ? { description } : {}),
    alternates: { canonical: path },
    robots: robotsFor(isIndexableRecipe(recipe)),
    openGraph: {
      ...baseOpenGraph(),
      type: "article",
      url: path,
      title: recipe.title,
      ...(description ? { description } : {}),
      images: [cover],
      ...(recipe.published_at ? { publishedTime: recipe.published_at } : {}),
      ...(recipe.updated_at ? { modifiedTime: recipe.updated_at } : {}),
      authors: [absoluteUrl(`/@${recipe.author.handle}`)],
      ...(recipe.tags.length ? { tags: recipe.tags } : {}),
    },
    twitter: {
      card: "summary_large_image",
      title: recipe.title,
      ...(description ? { description } : {}),
      images: [cover.url],
    },
  };
}

export default async function RecipePage({ params }: Props) {
  const { recipe, slug } = await load(params);
  if (slug !== recipe.slug) permanentRedirect(recipePath(recipe));
  const [t, ts, tm, viewer] = await Promise.all([
    getTranslations("recipe"),
    getTranslations("social"),
    getTranslations("meta"),
    getViewer(),
  ]);
  // A fork names the recipe it came from; the original may since be gone or private.
  const original = recipe.forked_from_id
    ? await getRecipe(recipe.forked_from_id).catch(() => null)
    : null;
  const signedIn = viewer !== null;
  const isPublished = recipe.status === "published";
  const url = absoluteUrl(recipePath(recipe));

  const rated = isPublished && recipe.stats.rating_count > 0 && recipe.stats.rating_avg;
  const body = (
    <>
      <header className="flex flex-col gap-4">
        {(recipe.categories.length > 0 || recipe.cuisine) && (
          <nav aria-label={t("browseSimilar")} lang="he" dir="rtl">
            <ul className="-my-2 flex flex-wrap gap-x-1">
              {recipe.categories.map((c) => (
                <li key={c.id}>
                  <TaxonomyLink href={landingPath("category", c.slug)} icon={c.slug}>
                    {c.name}
                  </TaxonomyLink>
                </li>
              ))}
              {recipe.cuisine && (
                <li>
                  <TaxonomyLink
                    href={landingPath("cuisine", recipe.cuisine.slug)}
                    icon={recipe.cuisine.slug}
                  >
                    {recipe.cuisine.name}
                  </TaxonomyLink>
                </li>
              )}
            </ul>
          </nav>
        )}
        <h1 className="text-balance text-3xl font-semibold tracking-tight sm:text-5xl">
          {recipe.title}
        </h1>
        {recipe.description && (
          <p className="max-w-3xl text-pretty text-lg leading-relaxed text-ink-soft">
            {recipe.description}
          </p>
        )}
        <div className="flex items-center gap-3" lang="he" dir="rtl">
          <Link
            href={`/@${recipe.author.handle}`}
            className="group flex min-h-11 min-w-0 items-center gap-3 rounded-full outline-none focus-visible:ring-2 focus-visible:ring-focus"
          >
            <UserAvatar user={recipe.author} face="small" className="size-10 shrink-0" />
            <span className="flex min-w-0 flex-col">
              <span className="flex items-center gap-1 font-semibold transition-colors group-hover:text-accent group-focus-visible:text-accent">
                <span className="truncate">{recipe.author.display_name}</span>
                <VerifiedBadge kind={badgeOf(recipe.author)} size={18} />
              </span>
              {!recipe.forked_from_id && recipe.stats.forks > 0 && (
                <span className="text-sm text-ink-muted">
                  {t("original")} · {ts("forksCount", { count: recipe.stats.forks })}
                </span>
              )}
            </span>
          </Link>
          {rated && (
            <a
              href="#rate"
              aria-label={ts("ratingChip", {
                avg: Number(recipe.stats.rating_avg).toFixed(1),
                count: recipe.stats.rating_count,
              })}
              className="ms-auto inline-flex min-h-11 shrink-0 items-center gap-1.5 rounded-full border border-line px-3 text-sm font-semibold tabular-nums transition-colors outline-none hover:bg-surface-2 focus-visible:ring-2 focus-visible:ring-focus print:hidden"
            >
              <StarFilledIcon size={16} className="text-[#C8891A]" aria-hidden />
              {Number(recipe.stats.rating_avg).toFixed(1)}
              <span className="font-normal text-ink-muted">({recipe.stats.rating_count})</span>
            </a>
          )}
        </div>
        {recipe.forked_from_id && (
          <p className="text-sm text-ink-muted" lang="he" dir="rtl">
            {original ? (
              <Link
                href={recipePath(original)}
                className="inline-flex min-h-11 items-center gap-1.5 transition-colors hover:text-accent"
              >
                <ForkIcon size={16} />
                {ts("forkOf", { title: original.title, name: original.author.display_name })}
              </Link>
            ) : (
              <span className="inline-flex min-h-11 items-center gap-1.5">
                <ForkIcon size={16} /> {ts("forkOfGone")}
              </span>
            )}
          </p>
        )}
        <RecipeActions recipe={recipe} signedIn={signedIn} />
        {isPublished && (
          <Reactions
            targetType="recipe"
            targetId={recipe.id}
            initial={recipe.viewer.reactions}
            signedIn={signedIn}
          />
        )}
        <FactsCard recipe={recipe} />
        <DietBadges flags={recipe.dietary_flags} tags={recipe.tags} />
        {isPublished && (
          <nav aria-label={ts("community")} className="flex gap-2 print:hidden" lang="he" dir="rtl">
            <SocialPill href="#comments-title" icon={<CommentIcon size={18} />}>
              {ts("commentsCount", { count: recipe.stats.comments })}
            </SocialPill>
            <SocialPill href="#cooked-title" icon={<ChefHatIcon size={18} />}>
              {ts("cookedCount", { count: recipe.stats.cooked })}
            </SocialPill>
          </nav>
        )}
      </header>
      <RecipeBody initial={recipe} signedIn={signedIn} />
      <RecipeLinks links={recipe.links ?? []} title={recipe.title} />
      {isPublished && !recipe.viewer.can_edit && (
        <RateCard
          recipeId={recipe.id}
          initial={recipe.viewer.rating ?? null}
          avg={recipe.stats.rating_avg ?? null}
          count={recipe.stats.rating_count}
          signedIn={signedIn}
        />
      )}
      {isPublished && (
        <div className="mt-12 flex flex-col gap-12 print:hidden">
          <Cooked
            recipeId={recipe.id}
            signedIn={signedIn}
            viewerId={viewer?.id ?? null}
            canRate={!recipe.viewer.can_edit}
          />
          <Comments
            recipeId={recipe.id}
            count={recipe.stats.comments}
            signedIn={signedIn}
            isAuthor={recipe.viewer.can_edit}
          />
        </div>
      )}
      {recipe.source.url && (
        <p className="mt-10 text-sm text-ink-muted">
          {t("source")}:{" "}
          <a
            href={recipe.source.url}
            rel="nofollow ugc noopener"
            className="font-medium text-accent transition-colors hover:text-ink"
          >
            {recipe.source.name ?? recipe.source.url}
          </a>
        </p>
      )}
      {/* On paper: where the recipe came from, with its own address. */}
      <p
        className="mt-10 hidden border-t border-line pt-3 text-sm text-ink-muted print:block"
        lang="he"
        dir="rtl"
      >
        {t("printCredit")} <bdi dir="ltr">{url}</bdi>
      </p>
    </>
  );

  // The page UI is Hebrew; the recipe itself keeps its own language and direction.
  return (
    <article lang={recipe.language} dir={textDirection(recipe.language)}>
      <script
        type="application/ld+json"
        // Serialized safely: serializeJsonLd escapes "<" so the data cannot close the tag.
        dangerouslySetInnerHTML={{
          __html: serializeJsonLd([
            recipeJsonLd(recipe, url),
            recipeBreadcrumbJsonLd(recipe, tm("siteName")),
          ]),
        }}
      />
      {recipe.cover?.url ? (
        <RecipeHero
          src={recipe.cover.url}
          alt={recipe.cover.alt ?? recipe.title}
          width={recipe.cover.width ?? 1600}
          height={recipe.cover.height ?? 1067}
        >
          {body}
        </RecipeHero>
      ) : (
        body
      )}
    </article>
  );
}

function TaxonomyLink({
  href,
  icon,
  children,
}: {
  href: string;
  icon: string;
  children: React.ReactNode;
}) {
  return (
    <Link
      href={href}
      className="group inline-flex min-h-11 items-center outline-none print:min-h-0"
    >
      <span className="inline-flex items-center gap-1 rounded-full bg-surface-2 px-3 py-1 text-sm font-medium text-ink-soft transition-colors group-hover:bg-accent-soft group-hover:text-accent group-focus-visible:ring-2 group-focus-visible:ring-focus">
        {hasTaxonomyIcon(icon) ? <TaxonomyIcon name={icon} className="-ms-1 size-5" /> : null}
        {children}
      </span>
    </Link>
  );
}

function SocialPill({
  href,
  icon,
  children,
}: {
  href: string;
  icon: React.ReactNode;
  children: React.ReactNode;
}) {
  return (
    <a
      href={href}
      className="inline-flex min-h-12 flex-1 items-center justify-center gap-2 rounded-full border border-line px-4 text-sm font-medium text-ink-soft transition-colors outline-none hover:bg-surface-2 hover:text-ink focus-visible:ring-2 focus-visible:ring-focus sm:flex-none"
    >
      {icon}
      {children}
    </a>
  );
}
