import { unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import Link from "next/link";
import { getTranslations } from "next-intl/server";

import {
  CategoryCircles,
  FeaturedRecipe,
  HomeSection,
  MoodLinks,
  RecipeRow,
} from "@/features/discover/home-blocks";
import { ActivityPreview } from "@/features/activity/activity-preview";
import { FoodPrefsPrompt } from "@/features/food-prefs/food-prefs-prompt";
import { RecipeList } from "@/features/discover/recipe-list";
import { SearchBox } from "@/features/discover/search-box";
import {
  ActivityIcon,
  FollowingIcon,
  NewestIcon,
  QuickIcon,
  TrendingIcon,
  WeekPickIcon,
} from "@/components/icons";
import { TypedHeading } from "@/features/discover/typed-heading";
import { getTaxonomy } from "@/features/discover/taxonomy";
import { serverApi } from "@/lib/api/server";
import { serializeJsonLd, siteJsonLd } from "@/features/recipe/jsonld";
import { baseOpenGraph } from "@/lib/seo";
import { getViewer } from "@/lib/session/server";
import { aboutHref } from "@/lib/hosts";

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

const pill =
  "inline-flex min-h-11 items-center rounded-full border border-line px-4 text-sm font-medium text-accent hover:bg-secondary hover:text-ink";

type Part = "morning" | "noon" | "evening" | "night";

/** The part of the day in Israel, where the people using the site are. */
function partOfDay(now: Date): Part {
  const hour = Number(
    new Intl.DateTimeFormat("en-GB", {
      hour: "numeric",
      hourCycle: "h23",
      timeZone: "Asia/Jerusalem",
    }).format(now),
  );
  if (hour >= 5 && hour < 12) return "morning";
  if (hour >= 12 && hour < 17) return "noon";
  if (hour >= 17 && hour < 22) return "evening";
  return "night";
}

export default async function HomePage() {
  const [t, ta, viewer, api, taxonomy] = await Promise.all([
    getTranslations("home"),
    getTranslations("activity"),
    getViewer(),
    serverApi(),
    getTaxonomy().catch(() => null),
  ]);
  const limit = 6;
  const [trending, newest, quick, following, chat] = await Promise.all([
    // One more than a row: the first one is the recipe of the week.
    api.GET("/v1/feed/trending", { params: { query: { limit: limit + 1 } } }).then(unwrap),
    api.GET("/v1/feed/discover", { params: { query: { limit } } }).then(unwrap),
    api
      .GET("/v1/recipes", { params: { query: { max_minutes: 30, sort: "popular", limit: 10 } } })
      .then(unwrap)
      .catch(() => null),
    viewer
      ? api.GET("/v1/feed/following", { params: { query: { limit } } }).then(unwrap)
      : Promise.resolve(null),
    // The end of the "what's cooking" chat; the home page does fine without it.
    api
      .GET("/v1/feed/activity", { params: { query: { scope: "everyone", limit: 4 } } })
      .then(unwrap)
      .catch(() => null),
  ]);
  const [weekPick, ...rest] = trending.items;

  const tm = await getTranslations("meta");
  const greeting = t(`greeting.${partOfDay(new Date())}`);
  // A different question each visit, typed in like a reply.
  const prompts = t.raw("prompts") as string[];
  const prompt = pickOne(prompts) ?? t("title");
  const firstName = viewer?.display_name.trim().split(/\s+/)[0];

  return (
    <div className="flex flex-col gap-10 sm:gap-14">
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: serializeJsonLd(siteJsonLd(tm("homeDescription"))) }}
      />
      <section className="flex flex-col gap-4 sm:gap-6 sm:pt-6">
        <div className="flex flex-col gap-1">
          <p className="text-ink-muted">
            {firstName ? t("greetingNamed", { greeting, name: firstName }) : greeting}
          </p>
          <TypedHeading
            text={prompt}
            className="max-w-3xl text-balance text-3xl leading-[1.15] tracking-tight sm:text-5xl"
          />
        </div>
        {!viewer && <p className="max-w-xl text-pretty text-ink-soft">{t("subtitle")}</p>}
        <SearchBox placeholder={t("searchPlaceholder")} />
        {taxonomy && (
          <CategoryCircles
            label={t("browseCategories")}
            allLabel={t("allCategories")}
            categories={taxonomy.categories}
          />
        )}
        <MoodLinks label={t("moodsLabel")} />
        <div className="flex flex-wrap gap-2">
          {!viewer && (
            <Link href={aboutHref()} className={pill}>
              {t("aboutLink")}
            </Link>
          )}
          <Link href="/beta" className={pill}>
            {t("betaLink")}
          </Link>
        </div>
      </section>

      {viewer && <FoodPrefsPrompt />}

      {quick && quick.items.length > 0 && (
        <HomeSection
          title={t("quick")}
          icon={QuickIcon}
          more="/search?max_minutes=30"
          moreLabel={t("seeAll", { title: t("quick") })}
        >
          <RecipeRow recipes={quick.items} label={t("quick")} />
        </HomeSection>
      )}
      {weekPick && (
        <HomeSection title={t("weekPick")} icon={WeekPickIcon}>
          <FeaturedRecipe recipe={weekPick} />
        </HomeSection>
      )}
      {chat && chat.items.length > 0 && (
        <HomeSection title={ta("title")} icon={ActivityIcon}>
          <ActivityPreview items={chat.items} viewerId={viewer?.id ?? null} />
        </HomeSection>
      )}
      {following && (
        <HomeSection title={t("following")} icon={FollowingIcon}>
          <RecipeList
            initial={following}
            source={{ kind: "feed", feed: "following" }}
            empty={t("followingEmpty")}
          />
        </HomeSection>
      )}
      {(!weekPick || rest.length > 0) && (
        <HomeSection
          title={t("trending")}
          icon={TrendingIcon}
          more="/search?sort=trending"
          moreLabel={t("seeAll", { title: t("trending") })}
        >
          <RecipeList
            initial={{ items: weekPick ? rest : trending.items, next_cursor: null }}
            source={{ kind: "feed", feed: "trending" }}
            empty={t("empty")}
          />
        </HomeSection>
      )}
      <HomeSection
        title={t("newest")}
        icon={NewestIcon}
        more="/search?sort=new"
        moreLabel={t("seeAll", { title: t("newest") })}
      >
        <RecipeList
          initial={{ items: newest.items, next_cursor: null }}
          source={{ kind: "feed", feed: "discover" }}
          empty={t("empty")}
        />
      </HomeSection>
    </div>
  );
}

/** A fresh question on each request, so the home page doesn't feel static. */
function pickOne<T>(list: T[]): T | undefined {
  return list[Math.floor(Math.random() * list.length)];
}
