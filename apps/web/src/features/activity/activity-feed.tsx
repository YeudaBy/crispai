"use client";

import { type Schemas, unwrap } from "@crispai/api-client";
import Link from "next/link";
import { useTranslations } from "next-intl";
import { useState } from "react";

import { EmptyState } from "@/components/empty-state";
import { Button } from "@/components/ui/button";
import { browserApi } from "@/lib/api/browser";

import { ActivityCard, type ActivityItem } from "./activity-card";

type Scope = Schemas["ActivityScope"];
type Page = { items: ActivityItem[]; next_cursor: string | null };

/** The activity list with "load more". The first page comes from the server. */
export function ActivityFeed({ scope, initial }: { scope: Scope; initial: Page }) {
  const t = useTranslations("activity");
  const th = useTranslations("home");
  const [items, setItems] = useState(initial.items);
  const [cursor, setCursor] = useState(initial.next_cursor);
  const [loading, setLoading] = useState(false);

  async function more() {
    if (!cursor || loading) return;
    setLoading(true);
    try {
      const page = unwrap(
        await browserApi.GET("/v1/feed/activity", { params: { query: { scope, cursor } } }),
      );
      // A post can move between pages while reading; keep each one once.
      setItems((prev) => {
        const seen = new Set(prev.map((i) => i.id));
        return [...prev, ...page.items.filter((i) => !seen.has(i.id))];
      });
      setCursor(page.next_cursor);
    } finally {
      setLoading(false);
    }
  }

  if (!items.length) {
    const following = scope === "following";
    return (
      <EmptyState
        art="recipes"
        title={following ? t("emptyFollowing") : t("emptyEveryone")}
        body={following ? t("emptyFollowingBody") : t("emptyEveryoneBody")}
        action={
          following ? (
            <Link href="/search?sort=trending" className="font-medium text-accent hover:text-ink">
              {t("findPeople")}
            </Link>
          ) : undefined
        }
      />
    );
  }
  return (
    <div className="flex flex-col gap-4">
      <ul className="flex flex-col divide-y divide-line">
        {items.map((item) => (
          <li key={item.id}>
            <ActivityCard item={item} />
          </li>
        ))}
      </ul>
      {cursor && (
        <Button
          type="button"
          onClick={more}
          disabled={loading}
          variant="outline"
          className="self-center px-6"
        >
          {th("loadMore")}
        </Button>
      )}
    </div>
  );
}
