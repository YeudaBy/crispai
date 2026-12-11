"use client";

import { unwrap } from "@crispai/api-client";
import { type ReactNode, useState } from "react";
import { useTranslations } from "next-intl";

import { browserApi } from "@/lib/api/browser";

import { RecipeCard, RecipeGrid, type RecipeSummary } from "./recipe-card";

type Page = { items: RecipeSummary[]; next_cursor: string | null };

/** Which list to keep loading from the browser. Mirrors the server-rendered first page. */
export type ListSource =
  | { kind: "search"; query: Record<string, string | string[]> }
  | { kind: "feed"; feed: "following" | "discover" | "trending" }
  | { kind: "collection"; id: string }
  | { kind: "mine"; status?: "draft" | "published" | "archived" };

async function fetchPage(source: ListSource, cursor: string): Promise<Page> {
  switch (source.kind) {
    case "search":
      return unwrap(
        await browserApi.GET("/v1/recipes", {
          params: { query: { ...source.query, cursor } as never },
        }),
      );
    case "feed": {
      const path = `/v1/feed/${source.feed}` as "/v1/feed/discover";
      return unwrap(await browserApi.GET(path, { params: { query: { cursor } } }));
    }
    case "collection":
      return unwrap(
        await browserApi.GET("/v1/collections/{collection_id}/recipes", {
          params: { path: { collection_id: source.id }, query: { cursor } },
        }),
      );
    case "mine":
      return unwrap(
        await browserApi.GET("/v1/me/recipes", {
          params: { query: { cursor, ...(source.status ? { status: source.status } : {}) } },
        }),
      );
  }
}

/** A recipe grid with a "load more" button (keyboard and screen-reader friendly). */
export function RecipeList({
  initial,
  source,
  empty,
  showStatus = false,
  editLinks = false,
}: {
  initial: Page;
  source: ListSource;
  /** Text, or a whole empty state, to show when the list has nothing in it. */
  empty: ReactNode;
  showStatus?: boolean;
  editLinks?: boolean;
}) {
  const t = useTranslations("home");
  const [items, setItems] = useState(initial.items);
  const [cursor, setCursor] = useState(initial.next_cursor);
  const [loading, setLoading] = useState(false);
  const [failed, setFailed] = useState(false);

  async function more() {
    if (!cursor) return;
    setLoading(true);
    setFailed(false);
    try {
      const page = await fetchPage(source, cursor);
      setItems((prev) => {
        const seen = new Set(prev.map((r) => r.id));
        return [...prev, ...page.items.filter((r) => !seen.has(r.id))];
      });
      setCursor(page.next_cursor);
    } catch {
      setFailed(true);
    } finally {
      setLoading(false);
    }
  }

  if (!items.length)
    return typeof empty === "string" ? <p className="py-6 text-ink-muted">{empty}</p> : empty;
  return (
    <div className="flex flex-col gap-8">
      <RecipeGrid>
        {items.map((recipe) => (
          <li key={recipe.id}>
            <RecipeCard
              recipe={recipe}
              showStatus={showStatus}
              {...(editLinks ? { href: `/r/${recipe.id}/edit` } : {})}
            />
          </li>
        ))}
      </RecipeGrid>
      {cursor && (
        <button
          type="button"
          onClick={more}
          disabled={loading}
          className="mx-auto min-h-11 rounded-card border border-line-strong px-6 font-medium text-ink transition-colors hover:border-ink disabled:opacity-60"
        >
          {t("loadMore")}
        </button>
      )}
      {failed && (
        <p role="alert" className="text-center text-danger">
          {t("loadFailed")}
        </p>
      )}
    </div>
  );
}
