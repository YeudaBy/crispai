import { unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import Link from "next/link";
import { getTranslations } from "next-intl/server";

import { ActivityFeed } from "@/features/activity/activity-feed";
import { serverApi } from "@/lib/api/server";
import { getViewer } from "@/lib/session/server";
import { cn } from "@/lib/utils";

export const dynamic = "force-dynamic";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("activity");
  return { title: t("title"), description: t("intro"), alternates: { canonical: "/feed" } };
}

const SCOPES = ["following", "everyone"] as const;

/** "What's cooking": what people made, published and said, newest first. */
export default async function FeedPage({
  searchParams,
}: {
  searchParams: Promise<{ tab?: string }>;
}) {
  const [t, viewer, api, { tab }] = await Promise.all([
    getTranslations("activity"),
    getViewer(),
    serverApi(),
    searchParams,
  ]);
  // Signed in, the people you follow come first; signed out, there is only "everyone".
  const scope = viewer && tab !== "everyone" ? "following" : "everyone";
  const page = unwrap(
    await api.GET("/v1/feed/activity", { params: { query: { scope, limit: 30 } } }),
  );
  return (
    <div className="mx-auto flex w-full max-w-2xl flex-col gap-4">
      <header className="flex flex-col gap-1">
        <h1 className="font-display text-3xl font-semibold tracking-tight sm:text-4xl">
          {t("title")}
        </h1>
        <p className="text-ink-muted">{t("intro")}</p>
      </header>

      {viewer ? (
        <nav aria-label={t("tabs")}>
          <ul className="flex gap-1 rounded-card bg-surface-2 p-1">
            {SCOPES.map((s) => {
              const current = s === scope;
              return (
                <li key={s} className="flex-1">
                  <Link
                    href={s === "following" ? "/feed" : "/feed?tab=everyone"}
                    aria-current={current ? "page" : undefined}
                    className={cn(
                      "flex min-h-11 items-center justify-center rounded-tile px-3 font-medium text-ink-muted transition-colors duration-(--duration-fast) outline-none hover:text-ink focus-visible:ring-2 focus-visible:ring-focus",
                      current && "bg-surface text-ink shadow-sm",
                    )}
                  >
                    {t(s)}
                  </Link>
                </li>
              );
            })}
          </ul>
        </nav>
      ) : (
        <p className="text-sm text-ink-muted">
          {t.rich("signInForFollowing", {
            link: (chunks) => (
              <Link href="/login?next=/feed" className="font-medium text-accent hover:text-ink">
                {chunks}
              </Link>
            ),
          })}
        </p>
      )}

      <ActivityFeed key={scope} scope={scope} initial={page} viewerId={viewer?.id ?? null} />

      {viewer && (
        <p className="border-t border-line pt-4 text-center text-sm text-ink-muted">
          {t.rich("privacy", {
            link: (chunks) => (
              <Link href="/settings#activity" className="font-medium text-accent hover:text-ink">
                {chunks}
              </Link>
            ),
          })}
        </p>
      )}
    </div>
  );
}
