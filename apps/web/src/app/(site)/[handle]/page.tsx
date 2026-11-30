import { ApiError, unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import Link from "next/link";
import { getTranslations } from "next-intl/server";

import { recipePath } from "@/features/recipe/params";
import { serverApi } from "@/lib/api/server";

type Props = { params: Promise<{ handle: string }> };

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
        .GET("/v1/users/{handle}/recipes", { params: { path: { handle }, query: { limit: 50 } } })
        .then(unwrap),
    ]);
    return { profile, recipes };
  } catch (error) {
    if (error instanceof ApiError && error.status === 404) notFound();
    throw error;
  }
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { profile } = await load(params);
  return {
    title: `${profile.display_name} (@${profile.handle})`,
    description: profile.bio ?? undefined,
  };
}

export default async function ProfilePage({ params }: Props) {
  const { profile, recipes } = await load(params);
  const t = await getTranslations("home");
  return (
    <div className="flex flex-col gap-8">
      <header className="flex flex-col gap-2">
        <h1 className="text-3xl font-extrabold">{profile.display_name}</h1>
        <p className="text-ink-muted" dir="ltr">
          @{profile.handle}
        </p>
        {profile.bio && <p className="max-w-2xl">{profile.bio}</p>}
      </header>
      {recipes.items.length === 0 ? (
        <p className="text-ink-muted">{t("empty")}</p>
      ) : (
        <ul className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {recipes.items.map((recipe) => (
            <li key={recipe.id}>
              <Link
                href={recipePath(recipe)}
                className="flex h-full flex-col gap-2 rounded-card border border-line bg-surface p-5 hover:border-accent"
              >
                <span className="text-xl font-bold" dir="auto">
                  {recipe.title}
                </span>
                {recipe.description && (
                  <span className="line-clamp-2 text-ink-muted" dir="auto">
                    {recipe.description}
                  </span>
                )}
              </Link>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
