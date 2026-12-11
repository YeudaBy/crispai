import { unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import Link from "next/link";
import { getTranslations } from "next-intl/server";

import { RecipeList } from "@/features/discover/recipe-list";
import { SearchBox } from "@/features/discover/search-box";
import { getTaxonomy } from "@/features/discover/taxonomy";
import { landingPath } from "@/features/landing/landing";
import { serverApi } from "@/lib/api/server";
import { serializeJsonLd, siteJsonLd } from "@/features/recipe/jsonld";
import { baseOpenGraph } from "@/lib/seo";
import { getViewer } from "@/lib/session/server";

export const dynamic = "force-dynamic";

export async function generateMetadata(): Promise<Metadata> {
  const tm = await getTranslations("meta");
  const title = `${tm("siteName")} · ${tm("homeTitle")}`;
  return {
    title: { absolute: title },
    description: tm("homeDescription"),
    alternates: { canonical: "/" },
    openGraph: { ...baseOpenGraph(), url: "/", title, description: tm("homeDescription") },
  };
}

export default async function HomePage() {
  const [t, viewer, api, taxonomy] = await Promise.all([
    getTranslations("home"),
    getViewer(),
    serverApi(),
    getTaxonomy().catch(() => null),
  ]);
  const limit = 6;
  const [trending, newest, following] = await Promise.all([
    api.GET("/v1/feed/trending", { params: { query: { limit } } }).then(unwrap),
    api.GET("/v1/feed/discover", { params: { query: { limit } } }).then(unwrap),
    viewer
      ? api.GET("/v1/feed/following", { params: { query: { limit } } }).then(unwrap)
      : Promise.resolve(null),
  ]);

  const tm = await getTranslations("meta");

  return (
    <div className="flex flex-col gap-12 sm:gap-16">
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: serializeJsonLd(siteJsonLd(tm("homeDescription"))) }}
      />
      <section className="flex flex-col gap-5 border-b border-line pb-8 sm:gap-6 sm:pb-12 sm:pt-6">
        <h1 className="max-w-3xl text-balance text-4xl leading-[1.1] tracking-tight sm:text-6xl">
          {t("title")}
        </h1>
        <p className="max-w-xl text-pretty text-lg text-ink-soft">{t("subtitle")}</p>
        <SearchBox placeholder={t("searchPlaceholder")} />
        <Link
          href="/beta"
          className="inline-flex min-h-11 items-center self-start text-accent underline underline-offset-4 hover:text-ink"
        >
          {t("betaLink")}
        </Link>
        {taxonomy && (
          <nav
            aria-label={t("browseCategories")}
            className="-mx-3 w-[calc(100%+1.5rem)] sm:mx-0 sm:w-full"
          >
            <ul className="flex snap-x gap-2 overflow-x-auto px-3 pb-1 [scrollbar-width:none] sm:flex-wrap sm:overflow-visible sm:px-0">
              {taxonomy.categories.map((c) => (
                <li key={c.id}>
                  <Link
                    href={landingPath("category", c.slug)}
                    className="inline-flex min-h-11 snap-start items-center whitespace-nowrap rounded-full border border-line px-4 text-ink-soft transition-colors hover:border-ink hover:text-ink"
                  >
                    {c.name}
                  </Link>
                </li>
              ))}
            </ul>
          </nav>
        )}
      </section>

      {following && (
        <Section title={t("following")}>
          <RecipeList
            initial={following}
            source={{ kind: "feed", feed: "following" }}
            empty={t("followingEmpty")}
          />
        </Section>
      )}
      <Section title={t("trending")} more="/search?sort=trending" moreLabel={t("more")}>
        <RecipeList
          initial={{ items: trending.items, next_cursor: null }}
          source={{ kind: "feed", feed: "trending" }}
          empty={t("empty")}
        />
      </Section>
      <Section title={t("newest")} more="/search?sort=new" moreLabel={t("more")}>
        <RecipeList
          initial={{ items: newest.items, next_cursor: null }}
          source={{ kind: "feed", feed: "discover" }}
          empty={t("empty")}
        />
      </Section>
    </div>
  );
}

function Section({
  title,
  more,
  moreLabel,
  children,
}: {
  title: string;
  more?: string;
  moreLabel?: string;
  children: React.ReactNode;
}) {
  return (
    <section className="flex flex-col gap-2 sm:gap-6">
      <div className="flex items-baseline justify-between gap-4 border-b border-line pb-3">
        <h2 className="text-2xl sm:text-3xl">{title}</h2>
        {more && (
          <Link
            href={more}
            className="inline-flex min-h-11 items-center font-medium text-accent underline-offset-4 hover:underline"
          >
            {moreLabel}
          </Link>
        )}
      </div>
      {children}
    </section>
  );
}
