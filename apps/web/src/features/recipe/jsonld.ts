import type { RecipeDocument, Schemas } from "@crispai/api-client";

import { landingPath } from "@/features/landing/landing";
import { absoluteUrl, SITE_NAME } from "@/lib/seo";

import { cleanNumber, isoDuration } from "./format";
import { recipePath } from "./params";
import { hasShareImages, PHOTO_CROPS, shareImagePath } from "./share-image";

type Json = Record<string, unknown>;

/** Our dietary flags that have a schema.org RestrictedDiet value. The rest have no match. */
const DIETS: Record<string, string> = {
  vegan: "https://schema.org/VeganDiet",
  vegetarian: "https://schema.org/VegetarianDiet",
  gluten_free: "https://schema.org/GlutenFreeDiet",
  kosher_meat: "https://schema.org/KosherDiet",
  kosher_dairy: "https://schema.org/KosherDiet",
  parve: "https://schema.org/KosherDiet",
};

/** Stable ids that tie the page's JSON-LD nodes together. */
export const organizationId = () => absoluteUrl("/#organization");
export const websiteId = () => absoluteUrl("/#website");
export const profileUrl = (handle: string) => absoluteUrl(`/@${handle}`);

/**
 * Pictures of the finished dish, cover first. Google requires at least one (Recipe `image`)
 * and prefers several; step photos are a last resort for recipes without a cover.
 */
/**
 * Google wants recipe images in 16:9, 4:3 and 1:1, so a published cover is listed as those
 * three crops first (drawn by the API), then the cover itself and the gallery.
 */
export function recipeImages(doc: RecipeDocument): string[] {
  const crops =
    doc.cover?.url && hasShareImages(doc) ? PHOTO_CROPS.map((v) => shareImagePath(doc, v)) : [];
  const main = [
    ...crops,
    ...[doc.cover, ...(doc.gallery ?? [])].flatMap((m) => (m?.url ? [m.url] : [])),
  ];
  const fallback = doc.step_sections
    .flatMap((s) => s.steps)
    .flatMap((step) => (step.media?.url ? [step.media.url] : []))
    .slice(-1);
  return [...new Set((main.length ? main : fallback).map(absoluteUrl))];
}

function step(s: RecipeDocument["step_sections"][number]["steps"][number]): Json {
  return {
    "@type": "HowToStep",
    text: s.text,
    ...(s.media?.url ? { image: absoluteUrl(s.media.url) } : {}),
  };
}

/**
 * Steps as Google asks for them: plain HowToSteps, or HowToSections when the author split
 * the method into named parts ("For the sauce"). Unnamed sections are kept as plain steps.
 */
function instructions(doc: RecipeDocument): Json[] {
  const sections = doc.step_sections.filter((s) => s.steps.length > 0);
  const named = sections.length > 1 && sections.every((s) => s.title?.trim());
  if (!named) return sections.flatMap((s) => s.steps.map(step));
  return sections.map((s) => ({
    "@type": "HowToSection",
    name: s.title,
    itemListElement: s.steps.map(step),
  }));
}

function recipeYield(doc: RecipeDocument): string[] {
  const amount = cleanNumber(doc.servings.amount);
  const unit = doc.servings.unit?.trim();
  // A bare number first: Google reads the servings count from it.
  return unit ? [amount, `${amount} ${unit}`] : [amount];
}

/** schema.org/Recipe for Google rich results and AI answers (product-spec §3). */
export function recipeJsonLd(doc: RecipeDocument, url: string): Json {
  const images = recipeImages(doc);
  const diets = [...new Set(doc.dietary_flags.flatMap((f) => (DIETS[f] ? [DIETS[f]] : [])))];
  const basedOn =
    doc.source.url ?? (doc.forked_from_id ? absoluteUrl(`/r/${doc.forked_from_id}`) : null);
  const prep = isoDuration(doc.times.prep_minutes);
  const cook = isoDuration(doc.times.cook_minutes);
  const total = isoDuration(doc.times.total_minutes);
  return {
    "@context": "https://schema.org",
    "@type": "Recipe",
    "@id": `${url}#recipe`,
    mainEntityOfPage: url,
    url,
    name: doc.title,
    ...(doc.description ? { description: doc.description } : {}),
    ...(images.length ? { image: images } : {}),
    inLanguage: doc.language,
    author: {
      "@type": "Person",
      name: doc.author.display_name,
      url: profileUrl(doc.author.handle),
    },
    publisher: { "@type": "Organization", "@id": organizationId(), name: SITE_NAME },
    ...(doc.published_at ? { datePublished: doc.published_at } : {}),
    ...(doc.updated_at ? { dateModified: doc.updated_at } : {}),
    ...(prep ? { prepTime: prep } : {}),
    ...(cook ? { cookTime: cook } : {}),
    ...(total ? { totalTime: total } : {}),
    recipeYield: recipeYield(doc),
    ...(doc.categories.length ? { recipeCategory: doc.categories.map((c) => c.name) } : {}),
    ...(doc.cuisine ? { recipeCuisine: doc.cuisine.name } : {}),
    ...(doc.tags.length ? { keywords: doc.tags.join(", ") } : {}),
    ...(diets.length ? { suitableForDiet: diets } : {}),
    recipeIngredient: doc.ingredient_sections.flatMap((s) => s.items.map((i) => i.display)),
    recipeInstructions: instructions(doc),
    ...(doc.equipment.length
      ? { tool: doc.equipment.map((e) => ({ "@type": "HowToTool", name: e.name })) }
      : {}),
    ...(basedOn ? { isBasedOn: basedOn } : {}),
    ...(doc.stats.comments > 0 ? { commentCount: doc.stats.comments } : {}),
    // Only real ratings from readers, never a placeholder (Google review snippet policy).
    ...(doc.stats.rating_count > 0 && doc.stats.rating_avg
      ? {
          aggregateRating: {
            "@type": "AggregateRating",
            ratingValue: Number(doc.stats.rating_avg),
            ratingCount: doc.stats.rating_count,
            bestRating: 5,
            worstRating: 1,
          },
        }
      : {}),
  };
}

/**
 * Home > category > recipe, so results show where the page sits. Recipes without a category
 * sit under their author instead.
 */
export function recipeBreadcrumbJsonLd(doc: RecipeDocument, homeName: string): Json {
  const category = doc.categories?.[0];
  const middle = category
    ? { name: category.name, item: absoluteUrl(landingPath("category", category.slug)) }
    : { name: doc.author.display_name, item: profileUrl(doc.author.handle) };
  return {
    "@context": "https://schema.org",
    "@type": "BreadcrumbList",
    itemListElement: [
      { "@type": "ListItem", position: 1, name: homeName, item: absoluteUrl("/") },
      { "@type": "ListItem", position: 2, ...middle },
      { "@type": "ListItem", position: 3, name: doc.title, item: absoluteUrl(recipePath(doc)) },
    ],
  };
}

/**
 * WebSite + Organization for the home page (site name in results, logo, knowledge panel),
 * with a SearchAction that says how to search the site.
 */
export function siteJsonLd(description: string): Json {
  return {
    "@context": "https://schema.org",
    "@graph": [
      {
        "@type": "WebSite",
        "@id": websiteId(),
        url: absoluteUrl("/"),
        name: SITE_NAME,
        description,
        inLanguage: "he",
        publisher: { "@id": organizationId() },
        // Tells assistants and agents how to search the site.
        potentialAction: {
          "@type": "SearchAction",
          target: {
            "@type": "EntryPoint",
            urlTemplate: `${absoluteUrl("/search")}?q={search_term_string}`,
          },
          "query-input": "required name=search_term_string",
        },
      },
      {
        "@type": "Organization",
        "@id": organizationId(),
        name: SITE_NAME,
        url: absoluteUrl("/"),
        logo: absoluteUrl("/logo-512.png"),
      },
    ],
  };
}

/** Safe for a <script type="application/ld+json"> (no "</script>" breakouts). */
export function serializeJsonLd(data: unknown): string {
  return JSON.stringify(data).replace(/</g, "\\u003c");
}

type ProfileForLd = Schemas["UserProfile"];

/** schema.org/ProfilePage for a creator page (Google's profile page guidelines). */
export function profileJsonLd(profile: ProfileForLd): Json {
  const url = profileUrl(profile.handle);
  return {
    "@context": "https://schema.org",
    "@type": "ProfilePage",
    "@id": `${url}#page`,
    url,
    dateCreated: profile.created_at,
    mainEntity: {
      "@type": "Person",
      "@id": `${url}#person`,
      name: profile.display_name,
      alternateName: `@${profile.handle}`,
      identifier: profile.handle,
      url,
      ...(profile.bio ? { description: profile.bio } : {}),
      ...(profile.avatar_url ? { image: absoluteUrl(profile.avatar_url) } : {}),
      ...(profile.links.length ? { sameAs: profile.links.map((l) => l.url) } : {}),
      interactionStatistic: [
        {
          "@type": "InteractionCounter",
          interactionType: "https://schema.org/FollowAction",
          userInteractionCount: profile.follower_count,
        },
        {
          "@type": "InteractionCounter",
          interactionType: "https://schema.org/WriteAction",
          userInteractionCount: profile.recipe_count,
        },
      ],
    },
  };
}
