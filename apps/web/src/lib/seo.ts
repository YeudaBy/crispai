import type { Metadata } from "next";

import { SITE_URL } from "@/lib/env";

/** Site name in previews and structured data (the brand is written in Latin letters). */
export const SITE_NAME = "CrispAI";
/** Open Graph locale of the Hebrew UI. */
export const OG_LOCALE = "he_IL";
/** 1200x630 fallback preview image for pages without a picture of their own. */
export const DEFAULT_OG_IMAGE = {
  url: "/og-default.png",
  width: 1200,
  height: 630,
  alt: SITE_NAME,
} as const;

/**
 * Whether search engines may index this deployment. On by default; set `SEARCH_INDEXING=off`
 * on a test server so it never competes with production in search results. Read at request
 * time, so one image works for every environment.
 */
export function searchIndexingEnabled(): boolean {
  const value = (process.env.SEARCH_INDEXING ?? "on").trim().toLowerCase();
  return !["off", "false", "0", "no"].includes(value);
}

/** Absolute URL on this site, for JSON-LD and anything else that needs one. */
export function absoluteUrl(path: string): string {
  if (/^https?:\/\//i.test(path)) return path;
  return new URL(path, SITE_URL).toString();
}

/** Only public, published recipes belong in search results. */
export function isIndexableRecipe(recipe: { visibility: string; status: string }): boolean {
  return recipe.visibility === "public" && recipe.status === "published";
}

/**
 * `robots` metadata for a page: indexable only when both the page and the site allow it.
 * `followWhenHidden` keeps crawlers following the links of a page that is hidden only for
 * being thin (a browse page with few recipes still leads to recipes worth indexing).
 */
export function robotsFor(indexable: boolean, followWhenHidden = false): Metadata["robots"] {
  if (!searchIndexingEnabled()) return { index: false, follow: false };
  if (indexable) {
    return { index: true, follow: true, "max-image-preview": "large", "max-snippet": -1 };
  }
  return { index: false, follow: followWhenHidden };
}

/**
 * Open Graph fields every page shares. Next.js replaces the whole `openGraph` object of a
 * parent layout when a page sets its own, so pages spread this in instead of relying on it.
 */
export function baseOpenGraph(): NonNullable<Metadata["openGraph"]> {
  return { siteName: SITE_NAME, locale: OG_LOCALE, type: "website", images: [DEFAULT_OG_IMAGE] };
}

/** Plain text, one line, at most `max` characters, cut at a word boundary. */
export function snippet(text: string, max = 160): string {
  const flat = text.replace(/\s+/g, " ").trim();
  if (flat.length <= max) return flat;
  const cut = flat.slice(0, max - 1);
  const space = cut.lastIndexOf(" ");
  return `${(space > max * 0.6 ? cut.slice(0, space) : cut).trimEnd()}…`;
}

/**
 * Crawlers that only collect text to train AI models. They are kept out by default, because
 * the recipes belong to the people who wrote them (owner's decision, 2026-12-11); this
 * does not affect search. Answer
 * engines that link back to the page (OAI-SearchBot, ChatGPT-User, PerplexityBot,
 * Perplexity-User, Claude-SearchBot, Claude-User) and Google's AI Overviews, which uses
 * Googlebot, fall under the `*` rule and may crawl. Google-Extended stays allowed: it also
 * decides whether Gemini can ground answers on the site. See docs/seo.md.
 */
export const TRAINING_CRAWLERS = [
  "GPTBot",
  "ClaudeBot",
  "Applebot-Extended",
  "CCBot",
  "meta-externalagent",
] as const;
