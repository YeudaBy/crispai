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

/** A message from the Crispi team (sent from the admin console). */
const isAnnouncement = (n: Notification) => n.type === "system" && n.entity_type === "announcement";

/** Staff decided on the user's verified badge request. */
const isVerification = (n: Notification) => n.type === "system" && n.entity_type === "verification";
const VERIFICATION_EVENTS = new Set([
  "verification_approved",
  "verification_rejected",
  "verification_revoked",
]);

function href(n: Notification): string {
  if (isVerification(n)) return "/settings/verification";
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
  const tv = useTranslations("verification");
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
          const event = str(n.data.event);
          const badge = str(n.data.verification_kind) === "chef" ? "chef" : "creator";
          const verification = isVerification(n) && VERIFICATION_EVENTS.has(event);
          const text = announcement
            ? str(n.data.title) || t("announcement")
            : verification
              ? tv(`notification.${event}`, { kind: tv(badge) })
              : n.type === "system" || n.type === "mention"
                ? t("system")
                : t(n.type, { name, title });
          const detail = announcement
            ? str(n.data.body)
            : verification && str(n.data.note)
              ? tv("staffNote", { note: str(n.data.note) })
              : "";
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
