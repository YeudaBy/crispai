import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { RecipeList } from "@/features/discover/recipe-list";
import { serializeJsonLd } from "@/features/recipe/jsonld";
import { baseOpenGraph, robotsFor, snippet } from "@/lib/seo";

import { findLanding, landingItems, landingRecipes, type LandingItem } from "./data";
import {
  HUB_PATH,
  type LandingKind,
  landingJsonLd,
  landingPath,
  landingQuery,
  MIN_INDEXABLE_RECIPES,
} from "./landing";

type Params = Promise<{ slug: string }>;

/** Title and intro from the message file, or a plain template for items added later. */
async function copyFor(kind: LandingKind, item: LandingItem) {
  const t = await getTranslations("landing");
  const key = `${kind}.${item.code}`;
  return {
    title: t.has(`${key}.title`)
      ? t(`${key}.title`)
      : t(`fallbackTitle.${kind}`, { name: item.name }),
    intro: t.has(`${key}.intro`)
      ? t(`${key}.intro`)
      : t(`fallbackIntro.${kind}`, { name: item.name }),
  };
}

export function landingMetadata(kind: LandingKind) {
  return async function generateMetadata({ params }: { params: Params }): Promise<Metadata> {
    const item = await findLanding(kind, (await params).slug);
    if (!item) return {};
    const [copy, recipes] = await Promise.all([
      copyFor(kind, item),
      landingRecipes(kind, item.code).catch(() => null),
    ]);
    const path = landingPath(kind, item.code);
    const description = snippet(copy.intro);
    return {
      title: copy.title,
      description,
      alternates: { canonical: path },
      robots: robotsFor((recipes?.items.length ?? 0) >= MIN_INDEXABLE_RECIPES, true),
      openGraph: { ...baseOpenGraph(), url: path, title: copy.title, description },
    };
  };
}

export function LandingPage({ kind }: { kind: LandingKind }) {
  return async function Page({ params }: { params: Params }) {
    const item = await findLanding(kind, (await params).slug);
    if (!item) notFound();
    const [t, tm, copy, recipes, siblings] = await Promise.all([
      getTranslations("landing"),
      getTranslations("meta"),
      copyFor(kind, item),
      landingRecipes(kind, item.code),
      landingItems(kind),
    ]);
    const path = landingPath(kind, item.code);
    const others = siblings.filter((s) => s.code !== item.code);

    return (
      <div className="flex flex-col gap-6 sm:gap-8">
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{
            __html: serializeJsonLd(
              landingJsonLd({
                name: copy.title,
                description: snippet(copy.intro),
                path,
                recipes: recipes.items,
                homeName: tm("siteName"),
                hubName: t("hubShort"),
              }),
            ),
          }}
        />
        <header className="flex flex-col gap-3">
          <nav aria-label={t("breadcrumb")}>
            <Link
              href={HUB_PATH}
              className="inline-flex min-h-11 items-center text-sm text-ink-muted underline-offset-4 hover:text-ink hover:underline"
            >
              {t("hubShort")}
            </Link>
          </nav>
          <h1 className="text-balance text-3xl font-semibold tracking-tight sm:text-5xl">
            {copy.title}
          </h1>
          <p className="max-w-2xl text-pretty text-lg text-ink-soft">{copy.intro}</p>
          {kind === "diet" && <p className="text-sm text-ink-muted">{t("dietNote")}</p>}
        </header>
        <RecipeList
          initial={recipes}
          source={{ kind: "search", query: landingQuery(kind, item.code) }}
          empty={t("empty")}
        />
        {others.length > 0 && (
          <nav
            aria-labelledby="landing-more"
            className="flex flex-col gap-3 border-t border-line pt-6"
          >
            <h2 id="landing-more" className="text-xl font-semibold">
              {t(`more.${kind}`)}
            </h2>
            <LinkChips kind={kind} items={others} />
          </nav>
        )}
      </div>
    );
  };
}

export function LinkChips({ kind, items }: { kind: LandingKind; items: LandingItem[] }) {
  return (
    <ul className="flex flex-wrap gap-2">
      {items.map((item) => (
        <li key={item.code}>
          <Link
            href={landingPath(kind, item.code)}
            className="inline-flex min-h-11 items-center rounded-full border border-line px-4 text-ink-soft transition-colors hover:border-ink hover:text-ink"
          >
            {item.name}
          </Link>
        </li>
      ))}
    </ul>
  );
}
