import { unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import Link from "next/link";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { EmptyState } from "@/components/empty-state";
import { RecipeList } from "@/features/discover/recipe-list";
import { serverApi } from "@/lib/api/server";
import { getViewer } from "@/lib/session/server";

const FILTERS = ["all", "draft", "published", "archived"] as const;
type Filter = (typeof FILTERS)[number];

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("kitchen");
  return { title: t("title"), robots: { index: false } };
}

/** The author's own recipes, drafts included. Cards open the editor. */
export default async function KitchenPage({
  searchParams,
}: {
  searchParams: Promise<{ status?: string }>;
}) {
  if (!(await getViewer())) redirect("/login?next=/kitchen");
  const { status: raw } = await searchParams;
  const status: Filter = (FILTERS as readonly string[]).includes(raw ?? "")
    ? (raw as Filter)
    : "all";
  const [t, te, api] = await Promise.all([
    getTranslations("kitchen"),
    getTranslations("emptyStates.kitchen"),
    serverApi(),
  ]);
  const query = status === "all" ? {} : { status };
  const page = unwrap(
    await api.GET("/v1/me/recipes", { params: { query: { ...query, limit: 24 } } }),
  );
  const labels: Record<Filter, string> = {
    all: t("all"),
    draft: t("drafts"),
    published: t("published"),
    archived: t("archived"),
  };
  return (
    <div className="flex flex-col gap-6">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h1 className="text-2xl font-semibold sm:text-3xl">{t("title")}</h1>
        <Link
          href="/new"
          className="inline-flex min-h-11 items-center rounded-card bg-accent px-5 font-medium text-accent-ink"
        >
          + {t("new")}
        </Link>
      </div>
      <nav aria-label={t("title")}>
        <ul className="flex flex-wrap gap-2">
          {FILTERS.map((f) => (
            <li key={f}>
              <Link
                href={f === "all" ? "/kitchen" : `/kitchen?status=${f}`}
                aria-current={f === status ? "page" : undefined}
                className="inline-flex min-h-11 items-center rounded-card border border-line px-4 font-medium aria-[current=page]:border-accent aria-[current=page]:bg-accent-soft"
              >
                {labels[f]}
              </Link>
            </li>
          ))}
        </ul>
      </nav>
      <RecipeList
        key={status}
        initial={page}
        source={status === "all" ? { kind: "mine" } : { kind: "mine", status }}
        empty={<EmptyState art="recipes" title={te("title")} body={te("body")} />}
        showStatus
        editLinks
      />
    </div>
  );
}
