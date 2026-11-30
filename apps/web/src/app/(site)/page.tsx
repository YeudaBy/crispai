import { unwrap } from "@crispai/api-client";
import Link from "next/link";
import { getTranslations } from "next-intl/server";

import { RecipeList } from "@/features/discover/recipe-list";
import { SearchBox } from "@/features/discover/search-box";
import { getTaxonomy } from "@/features/discover/taxonomy";
import { serverApi } from "@/lib/api/server";
import { getViewer } from "@/lib/session/server";

export const dynamic = "force-dynamic";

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

  return (
    <div className="flex flex-col gap-8 sm:gap-12">
      <section className="flex flex-col items-center gap-4 py-2 text-center sm:gap-5 sm:py-10">
        <h1 className="text-balance text-3xl font-extrabold tracking-tight sm:text-5xl">
          {t("title")}
        </h1>
        <p className="mx-auto max-w-xl text-pretty text-ink-muted sm:text-lg">{t("subtitle")}</p>
        <SearchBox placeholder={t("searchPlaceholder")} />
        {taxonomy && (
          <nav
            aria-label={t("browseCategories")}
            className="-mx-3 w-[calc(100%+1.5rem)] sm:mx-0 sm:w-full"
          >
            <ul className="flex snap-x gap-2 overflow-x-auto px-3 pb-1 [scrollbar-width:none] sm:flex-wrap sm:justify-center sm:overflow-visible sm:px-0">
              {taxonomy.categories.map((c) => (
                <li key={c.id}>
                  <Link
                    href={`/search?category=${encodeURIComponent(c.slug)}`}
                    className="inline-flex min-h-11 snap-start items-center whitespace-nowrap rounded-full border border-line bg-surface px-4 hover:border-accent"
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
    <section className="flex flex-col gap-4">
      <div className="flex items-baseline justify-between gap-4">
        <h2 className="text-xl font-bold sm:text-2xl">{title}</h2>
        {more && (
          <Link href={more} className="font-semibold text-accent hover:underline">
            {moreLabel}
          </Link>
        )}
      </div>
      {children}
    </section>
  );
}
