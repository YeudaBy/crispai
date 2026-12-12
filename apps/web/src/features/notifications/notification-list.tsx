"use client";

import { type Schemas, unwrap } from "@crispai/api-client";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { useFormatter, useNow, useTranslations } from "next-intl";

import { EmptyState } from "@/components/empty-state";
import { browserApi } from "@/lib/api/browser";
import { Button } from "@/components/ui/button";

type Notification = Schemas["NotificationOut"];
type Page = { items: Notification[]; next_cursor: string | null };

const str = (value: unknown) => (typeof value === "string" ? value : "");

/** A message from the CrispAI team (sent from the admin console). */
const isAnnouncement = (n: Notification) => n.type === "system" && n.entity_type === "announcement";

function href(n: Notification): string {
  if (isAnnouncement(n)) {
    const url = str(n.data.url);
    return url.startsWith("/") && !url.startsWith("//") ? url : "/notifications";
  }
  const recipeId = typeof n.data.recipe_id === "string" ? n.data.recipe_id : null;
  if (n.type === "fork" && n.entity_id) return `/r/${n.entity_id}`;
  if (recipeId) return `/r/${recipeId}`;
  if (n.actor) return `/@${n.actor.handle}`;
  return "/notifications";
}

export function NotificationList({ initial }: { initial: Page }) {
  const t = useTranslations("notifications");
  const te = useTranslations("emptyStates.notifications");
  const th = useTranslations("home");
  const format = useFormatter();
  const now = useNow({ updateInterval: 60_000 });
  const router = useRouter();
  const [items, setItems] = useState(initial.items);
  const [cursor, setCursor] = useState(initial.next_cursor);

  async function markAll() {
    unwrap(await browserApi.POST("/v1/notifications/read", { body: {} }));
    setItems((prev) => prev.map((n) => ({ ...n, read: true })));
    router.refresh();
  }

  async function more() {
    if (!cursor) return;
    const page = unwrap(
      await browserApi.GET("/v1/notifications", { params: { query: { cursor } } }),
    );
    setItems((prev) => [...prev, ...page.items]);
    setCursor(page.next_cursor);
  }

  if (!items.length)
    return <EmptyState art="notifications" title={te("title")} body={te("body")} />;
  const anyUnread = items.some((n) => !n.read);
  return (
    <div className="flex flex-col gap-4">
      {anyUnread && (
        <Button type="button" onClick={markAll} variant="outline" className="self-start">
          {t("markAll")}
        </Button>
      )}
      <ul className="flex flex-col divide-y divide-line rounded-card border border-line bg-surface">
        {items.map((n) => {
          const name = n.actor?.display_name ?? t("someone");
          const title = typeof n.data.recipe_title === "string" ? n.data.recipe_title : "";
          const announcement = isAnnouncement(n);
          const text = announcement
            ? str(n.data.title) || t("announcement")
            : n.type === "system" || n.type === "mention"
              ? t("system")
              : t(n.type, { name, title });
          const detail = announcement ? str(n.data.body) : "";
          return (
            <li key={n.id}>
              <Link
                href={href(n)}
                className="flex min-h-14 items-center gap-3 px-4 py-3 hover:bg-surface-2"
              >
                {!n.read && (
                  <span aria-hidden className="size-2.5 shrink-0 rounded-full bg-accent" />
                )}
                <span className={`flex-1 ${n.read ? "" : "font-medium"}`} dir="auto">
                  {text}
                  {typeof n.data.comment_excerpt === "string" && (
                    <span className="block text-sm font-normal text-ink-muted">
                      “{n.data.comment_excerpt}”
                    </span>
                  )}
                  {detail && (
                    <span className="block text-sm font-normal text-ink-muted">{detail}</span>
                  )}
                </span>
                <time dateTime={n.created_at} className="shrink-0 text-sm text-ink-muted">
                  {format.relativeTime(new Date(n.created_at), now)}
                </time>
              </Link>
            </li>
          );
        })}
      </ul>
      {cursor && (
        <Button type="button" onClick={more} variant="outline" className="self-center px-6">
          {th("loadMore")}
        </Button>
      )}
    </div>
  );
}
