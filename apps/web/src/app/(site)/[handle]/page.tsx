import { ApiError, unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { RecipeCard, RecipeGrid } from "@/features/discover/recipe-card";
import { profileJsonLd, serializeJsonLd } from "@/features/recipe/jsonld";
import { FollowButton } from "@/features/social/follow-button";
import { serverApi } from "@/lib/api/server";
import { baseOpenGraph, DEFAULT_OG_IMAGE, robotsFor, snippet } from "@/lib/seo";
import { getViewer } from "@/lib/session/server";
import {
  FacebookIcon,
  InstagramIcon,
  RosetteCheckIcon,
  TiktokIcon,
  WebsiteIcon,
  XBrandIcon,
  YoutubeIcon,
} from "@/components/icons";

type Props = { params: Promise<{ handle: string }> };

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

export default async function ProfilePage({ params }: Props) {
  const [{ profile, recipes, api }, viewer, t, ts, tc] = await Promise.all([
    load(params),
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
  const tHome = await getTranslations("home");

  return (
    <div className="flex flex-col gap-10">
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: serializeJsonLd(profileJsonLd(profile)) }}
      />
      <header className="flex flex-col gap-3">
        <div className="flex flex-wrap items-center gap-4">
          <div
            aria-hidden
            className="flex size-24 rounded-full items-center justify-center overflow-hidden bg-accent-soft text-3xl font-medium text-accent"
          >
            {profile.avatar_url ? (
              // eslint-disable-next-line @next/next/no-img-element -- small avatar, already resized
              <img src={profile.avatar_url} alt="" className="size-full object-cover" />
            ) : (
              profile.display_name.slice(0, 1)
            )}
          </div>
          <div className="flex flex-col gap-1">
            <h1 className="text-2xl font-semibold sm:text-3xl">
              {profile.display_name}
              {profile.is_verified_creator && (
                <RosetteCheckIcon
                  size={24}
                  className="ms-2 inline text-accent"
                  aria-hidden={false}
                  role="img"
                  aria-label={ts("verified")}
                />
              )}
            </h1>
            <p className="text-ink-muted" dir="ltr">
              @{profile.handle}
            </p>
          </div>
        </div>
        {profile.bio && (
          <p className="max-w-2xl whitespace-pre-line" dir="auto">
            {profile.bio}
          </p>
        )}
        {profile.links.length > 0 && (
          <ul className="flex flex-wrap gap-2">
            {profile.links.map((link) => {
              const Icon = SOCIAL_ICONS[link.label] ?? WebsiteIcon;
              return (
                <li key={link.url}>
                  <a
                    href={link.url}
                    target="_blank"
                    rel="noopener noreferrer nofollow me"
                    aria-label={`${link.label}: ${link.url}`}
                    className="flex size-11 items-center justify-center rounded-full border border-line bg-surface text-ink hover:border-accent hover:text-accent"
                  >
                    <Icon />
                  </a>
                </li>
              );
            })}
          </ul>
        )}
        <p className="flex flex-wrap gap-4 text-ink-muted">
          <span>{ts("recipesCount", { count: profile.recipe_count })}</span>
          <span>{ts("followers", { count: profile.follower_count })}</span>
          <span>{ts("followingCount", { count: profile.following_count })}</span>
        </p>
        {isMe ? (
          <Link
            href="/settings"
            className="inline-flex min-h-11 items-center self-start rounded-card border border-line px-5 font-medium"
          >
            {t("editProfile")}
          </Link>
        ) : (
          <FollowButton userId={profile.id} initial={relationship} signedIn={viewer !== null} />
        )}
      </header>

      <section className="flex flex-col gap-4">
        <h2 className="text-2xl font-medium">{t("recipes")}</h2>
        {recipes.items.length === 0 ? (
          <p className="text-ink-muted">{tHome("empty")}</p>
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

      {publicCollections.length > 0 && (
        <section className="flex flex-col gap-4">
          <h2 className="text-2xl font-medium">{t("collections")}</h2>
          <ul className="flex flex-wrap gap-2">
            {publicCollections.map((c) => (
              <li key={c.id}>
                <Link
                  href={`/collections/${c.id}`}
                  className="inline-flex min-h-11 items-center gap-2 rounded-card border border-line bg-surface px-4 hover:border-accent"
                >
                  <span dir="auto">{c.is_default ? tc("default") : c.name}</span>
                  <span className="text-sm text-ink-muted">
                    {tc("items", { count: c.item_count })}
                  </span>
                </Link>
              </li>
            ))}
          </ul>
        </section>
      )}
    </div>
  );
}
