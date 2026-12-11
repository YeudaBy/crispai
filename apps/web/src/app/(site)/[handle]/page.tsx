import { ApiError, unwrap } from "@crispai/api-client";
import { EmptyState } from "@/components/empty-state";
import { UserAvatar } from "@/components/user-avatar";
import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { RecipeCard, RecipeGrid } from "@/features/discover/recipe-card";
import { profileJsonLd, serializeJsonLd } from "@/features/recipe/jsonld";
import { ProfileActions } from "@/features/social/profile-actions";
import { serverApi } from "@/lib/api/server";
import { baseOpenGraph, DEFAULT_OG_IMAGE, robotsFor, snippet } from "@/lib/seo";
import { getViewer } from "@/lib/session/server";
import {
  AllCategoriesIcon,
  FacebookIcon,
  FolderIcon,
  InstagramIcon,
  NewRecipeIcon,
  RosetteCheckIcon,
  TiktokIcon,
  WebsiteIcon,
  XBrandIcon,
  YoutubeIcon,
} from "@/components/icons";
import { imageSrc } from "@/lib/media";

type Props = {
  params: Promise<{ handle: string }>;
  searchParams: Promise<{ tab?: string }>;
};

const SOCIAL_ICONS: Record<string, typeof WebsiteIcon> = {
  instagram: InstagramIcon,
  tiktok: TiktokIcon,
  youtube: YoutubeIcon,
  facebook: FacebookIcon,
  x: XBrandIcon,
  website: WebsiteIcon,
};

/** Public profile at `/@handle` (product-spec §1). */
async function load(params: Props["params"]) {
  const { handle: raw } = await params;
  const decoded = decodeURIComponent(raw);
  if (!decoded.startsWith("@")) notFound();
  const handle = decoded.slice(1);
  const api = await serverApi();
  try {
    const [profile, recipes] = await Promise.all([
      api.GET("/v1/users/{handle}", { params: { path: { handle } } }).then(unwrap),
      api
        .GET("/v1/users/{handle}/recipes", { params: { path: { handle }, query: { limit: 60 } } })
        .then(unwrap),
    ]);
    return { profile, recipes, api };
  } catch (error) {
    if (error instanceof ApiError && error.status === 404) notFound();
    throw error;
  }
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const [{ profile }, t] = await Promise.all([load(params), getTranslations("meta")]);
  const path = `/@${profile.handle}`;
  const title = `${profile.display_name} (@${profile.handle})`;
  const description = profile.bio
    ? snippet(profile.bio)
    : t("profileDescription", { name: profile.display_name });
  const image = profile.avatar_url
    ? { url: profile.avatar_url, alt: profile.display_name }
    : DEFAULT_OG_IMAGE;
  return {
    title,
    description,
    alternates: { canonical: path },
    // A profile without public recipes has nothing worth finding in search yet.
    robots: robotsFor(profile.recipe_count > 0),
    openGraph: {
      ...baseOpenGraph(),
      type: "profile",
      url: path,
      title,
      description,
      username: profile.handle,
      images: [image],
    },
    twitter: { card: profile.avatar_url ? "summary" : "summary_large_image", title, description },
  };
}

const compact = new Intl.NumberFormat("he", { notation: "compact" });

export default async function ProfilePage({ params, searchParams }: Props) {
  const [{ profile, recipes, api }, { tab }, viewer, t, ts, tc] = await Promise.all([
    load(params),
    searchParams,
    getViewer(),
    getTranslations("profile"),
    getTranslations("social"),
    getTranslations("collections"),
  ]);
  const isMe = viewer?.id === profile.id;
  const [relationship, collections] = await Promise.all([
    viewer && !isMe
      ? api
          .GET("/v1/users/{user_id}/relationship", { params: { path: { user_id: profile.id } } })
          .then(unwrap)
          .catch(() => null)
      : Promise.resolve(null),
    api
      .GET("/v1/users/{user_id}/collections", { params: { path: { user_id: profile.id } } })
      .then(unwrap)
      .catch(() => []),
  ]);
  const publicCollections = collections.filter((c) => c.visibility === "public");
  const showCollections = tab === "collections" && publicCollections.length > 0;
  const base = `/@${profile.handle}`;
  const joined = new Intl.DateTimeFormat("he", { month: "long", year: "numeric" }).format(
    new Date(profile.created_at),
  );
  const stats = [
    {
      label: t("statRecipes"),
      value: profile.recipe_count,
      aria: ts("recipesCount", { count: profile.recipe_count }),
    },
    {
      label: t("statFollowers"),
      value: profile.follower_count,
      aria: ts("followers", { count: profile.follower_count }),
    },
    {
      label: t("statFollowing"),
      value: profile.following_count,
      aria: ts("followingCount", { count: profile.following_count }),
    },
  ];
  const tabClass =
    "inline-flex min-h-12 flex-1 items-center justify-center gap-2 border-b-2 border-transparent px-4 font-medium text-ink-muted transition-colors duration-(--duration-fast) hover:text-ink aria-[current=page]:border-primary aria-[current=page]:text-ink sm:flex-none";

  return (
    <div className="flex flex-col gap-8">
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: serializeJsonLd(profileJsonLd(profile)) }}
      />
      <header className="flex flex-col gap-4">
        {profile.banner_url && (
          <div className="aspect-[3/1] overflow-hidden rounded-card bg-surface-2">
            {/* eslint-disable-next-line @next/next/no-img-element -- already resized by the API */}
            <img src={profile.banner_url} alt="" className="size-full object-cover" />
          </div>
        )}
        <div className="flex items-center gap-5 sm:gap-8">
          <UserAvatar
            user={profile}
            className={
              profile.banner_url
                ? "-mt-12 size-24 self-start ring-4 ring-background sm:-mt-20 sm:size-36"
                : "size-20 sm:size-36"
            }
          />
          <div className="flex min-w-0 flex-1 flex-col gap-3">
            <div className="flex flex-col">
              <h1 className="flex items-center gap-1.5 text-xl font-semibold sm:text-3xl">
                <span className="truncate">{profile.display_name}</span>
                {profile.is_verified_creator && (
                  <RosetteCheckIcon
                    size={22}
                    className="shrink-0 text-accent"
                    aria-hidden={false}
                    role="img"
                    aria-label={ts("verified")}
                  />
                )}
              </h1>
              <p className="flex flex-wrap items-center gap-2 text-ink-muted">
                <span dir="ltr">@{profile.handle}</span>
                {relationship?.followed_by && (
                  <span className="rounded-full bg-surface-2 px-2 py-0.5 text-xs">
                    {t("followsYou")}
                  </span>
                )}
              </p>
            </div>
            <dl className="flex gap-6 sm:gap-10">
              {stats.map((s) => (
                <div key={s.label} className="flex flex-col" aria-label={s.aria}>
                  <dt className="order-2 text-sm text-ink-muted" aria-hidden>
                    {s.label}
                  </dt>
                  <dd className="order-1 text-lg font-semibold tabular-nums sm:text-xl" aria-hidden>
                    {compact.format(s.value)}
                  </dd>
                </div>
              ))}
            </dl>
          </div>
        </div>
        {profile.bio && (
          <p className="max-w-2xl whitespace-pre-line" dir="auto">
            {profile.bio}
          </p>
        )}
        <div className="flex flex-wrap items-center gap-x-4 gap-y-2 text-sm text-ink-muted">
          {profile.links.length > 0 && (
            <ul className="flex flex-wrap gap-1">
              {profile.links.map((link) => {
                const Icon = SOCIAL_ICONS[link.label] ?? WebsiteIcon;
                return (
                  <li key={link.url}>
                    <a
                      href={link.url}
                      target="_blank"
                      rel="noopener noreferrer nofollow me"
                      aria-label={`${link.label}: ${link.url}`}
                      className="flex size-11 items-center justify-center rounded-full text-ink-soft transition-colors hover:bg-surface-2 hover:text-accent"
                    >
                      <Icon />
                    </a>
                  </li>
                );
              })}
            </ul>
          )}
          <span>{t("joined", { date: joined })}</span>
        </div>
        <ProfileActions
          userId={profile.id}
          name={profile.display_name}
          isMe={isMe}
          initial={relationship}
          signedIn={viewer !== null}
        />
      </header>

      <section className="flex flex-col gap-6">
        <nav aria-label={t("tabs")} className="flex border-b border-line">
          <Link
            href={base}
            aria-current={showCollections ? undefined : "page"}
            className={tabClass}
            scroll={false}
          >
            <AllCategoriesIcon /> {t("recipes")}
          </Link>
          {publicCollections.length > 0 && (
            <Link
              href={`${base}?tab=collections`}
              aria-current={showCollections ? "page" : undefined}
              className={tabClass}
              scroll={false}
            >
              <FolderIcon /> {t("collections")}
            </Link>
          )}
        </nav>

        {showCollections ? (
          <ul className="grid grid-cols-2 gap-4 sm:grid-cols-3 lg:grid-cols-4">
            {publicCollections.map((c) => (
              <li key={c.id}>
                <Link href={`/collections/${c.id}`} className="group flex flex-col gap-2">
                  <div className="aspect-square overflow-hidden rounded-card bg-surface-2">
                    {c.cover?.url ? (
                      // eslint-disable-next-line @next/next/no-img-element -- already-resized cover
                      <img
                        src={imageSrc(c.cover, "md")}
                        alt=""
                        className="size-full object-cover transition-transform duration-(--duration-slow) ease-out group-hover:scale-[1.03]"
                      />
                    ) : (
                      <div className="flex size-full items-center justify-center text-ink-muted">
                        <FolderIcon size={40} />
                      </div>
                    )}
                  </div>
                  <span className="font-medium" dir="auto">
                    {c.is_default ? tc("default") : c.name}
                  </span>
                  <span className="-mt-2 text-sm text-ink-muted">
                    {tc("items", { count: c.item_count })}
                  </span>
                </Link>
              </li>
            ))}
          </ul>
        ) : recipes.items.length === 0 ? (
          <EmptyState
            art="recipes"
            title={isMe ? t("noRecipesMine") : t("noRecipes")}
            action={
              isMe ? (
                <Link
                  href="/new"
                  className="inline-flex min-h-11 items-center gap-2 rounded-full bg-primary px-5 font-medium text-primary-foreground"
                >
                  <NewRecipeIcon /> {t("newRecipe")}
                </Link>
              ) : undefined
            }
          />
        ) : (
          <RecipeGrid>
            {recipes.items.map((recipe) => (
              <li key={recipe.id}>
                <RecipeCard recipe={recipe} />
              </li>
            ))}
          </RecipeGrid>
        )}
      </section>
    </div>
  );
}
