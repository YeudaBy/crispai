import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { landingItems } from "@/features/landing/data";
import { HUB_PATH, landingJsonLd, type LandingKind } from "@/features/landing/landing";
import { LinkChips } from "@/features/landing/landing-page";
import { serializeJsonLd } from "@/features/recipe/jsonld";
import { baseOpenGraph, robotsFor } from "@/lib/seo";

// Built from the API on request (it is not reachable while the image builds).
export const dynamic = "force-dynamic";

const SECTIONS: { kind: LandingKind; key: string }[] = [
  { kind: "category", key: "categories" },
  { kind: "cuisine", key: "cuisines" },
  { kind: "diet", key: "diets" },
];

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("landing");
  return {
    title: t("hubTitle"),
    description: t("hubDescription"),
    alternates: { canonical: HUB_PATH },
    robots: robotsFor(true),
    openGraph: {
      ...baseOpenGraph(),
      url: HUB_PATH,
      title: t("hubTitle"),
      description: t("hubDescription"),
    },
  };
}

/** Every browse page, so people and crawlers can reach them from one place. */
export default async function RecipesHubPage() {
  const [t, tm, lists] = await Promise.all([
    getTranslations("landing"),
    getTranslations("meta"),
    Promise.all(SECTIONS.map((s) => landingItems(s.kind))),
  ]);
  return (
    <div className="flex flex-col gap-8 sm:gap-10">
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{
          __html: serializeJsonLd(
            landingJsonLd({
              name: t("hubTitle"),
              description: t("hubDescription"),
              path: HUB_PATH,
              recipes: [],
              homeName: tm("siteName"),
              hubName: t("hubShort"),
            }),
          ),
        }}
      />
      <header className="flex flex-col gap-3">
        <h1 className="text-balance text-3xl font-semibold tracking-tight sm:text-5xl">
          {t("hubTitle")}
        </h1>
        <p className="max-w-2xl text-pretty text-lg text-ink-soft">{t("hubDescription")}</p>
      </header>
      {SECTIONS.map((section, i) =>
        lists[i]?.length ? (
          <section
            key={section.kind}
            aria-labelledby={`hub-${section.kind}`}
            className="flex flex-col gap-3"
          >
            <h2 id={`hub-${section.kind}`} className="text-2xl font-semibold">
              {t(section.key)}
            </h2>
            <LinkChips kind={section.kind} items={lists[i]} />
          </section>
        ) : null,
      )}
    </div>
  );
}
