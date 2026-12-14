"use client";

import { type Schemas, unwrap } from "@crispai/api-client";
import Link from "next/link";
import { useTranslations } from "next-intl";
import { type ReactNode, useEffect, useRef, useState } from "react";

import { EmptyState } from "@/components/empty-state";
import { Button } from "@/components/ui/button";
import { browserApi } from "@/lib/api/browser";

import { ChatRows } from "./activity-message";
import { type ActivityItem, chatRows } from "./chat";

type Scope = Schemas["ActivityScope"];
type Page = { items: ActivityItem[]; next_cursor: string | null };

/**
 * "What's cooking" as a group chat: the newest message at the bottom, earlier ones load as you
 * scroll up. The first page comes from the server.
 *
 * The scroll box runs bottom to top (column-reverse), so it opens on the newest message and keeps
 * its place when earlier messages are added above, while the list inside stays in reading order.
 */
export function ActivityFeed({
  scope,
  initial,
  viewerId = null,
  header = null,
}: {
  scope: Scope;
  initial: Page;
  viewerId?: string | null;
  /** The chat's top bar, shown above the messages (and above the empty state). */
  header?: ReactNode;
}) {
  const t = useTranslations("activity");
  const [items, setItems] = useState(initial.items);
  const [cursor, setCursor] = useState(initial.next_cursor);
  const [loading, setLoading] = useState(false);
  const [failed, setFailed] = useState(false);
  const box = useRef<HTMLDivElement>(null);
  const top = useRef<HTMLDivElement>(null);
  const busy = useRef(false);

  async function earlier() {
    if (!cursor || busy.current) return;
    busy.current = true;
    setLoading(true);
    setFailed(false);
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
    } catch {
      setFailed(true);
    } finally {
      busy.current = false;
      setLoading(false);
    }
  }

  // Scrolling near the top loads the messages before the first one shown.
  useEffect(() => {
    const target = top.current;
    if (!target || !cursor || failed || typeof IntersectionObserver === "undefined") return;
    const observer = new IntersectionObserver(
      (entries) => {
        if (entries.some((e) => e.isIntersecting)) void earlier();
      },
      { root: box.current, rootMargin: "240px 0px 0px 0px" },
    );
    observer.observe(target);
    return () => observer.disconnect();
    // eslint-disable-next-line react-hooks/exhaustive-deps -- earlier() reads the latest cursor
  }, [cursor, failed]);

  if (!items.length) {
    const following = scope === "following";
    return (
      <div className="flex flex-col gap-6">
        {header && <div className="overflow-hidden rounded-card border border-line">{header}</div>}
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
      </div>
    );
  }
  return (
    <div className="relative isolate flex flex-col overflow-hidden rounded-card border border-line bg-chat-wall">
      <div aria-hidden="true" className="chat-wallpaper" />
      {header}
      <div
        ref={box}
        className="flex h-[calc(100dvh-15rem)] min-h-[26rem] flex-col-reverse overflow-y-auto overscroll-contain lg:h-[calc(100dvh-12.5rem)]"
      >
        <div className="flex flex-col ps-1 pe-6 pt-2 sm:ps-2 sm:pe-12">
          <div ref={top} className="flex min-h-11 items-center justify-center">
            {cursor ? (
              <Button
                type="button"
                variant="ghost"
                size="sm"
                onClick={earlier}
                disabled={loading}
                aria-busy={loading}
                className="rounded-full bg-chat-bubble/80 px-4 text-ink-muted"
              >
                {loading ? t("loadingEarlier") : failed ? t("retryEarlier") : t("earlier")}
              </Button>
            ) : (
              <p className="rounded-full bg-chat-bubble/80 px-4 py-1 text-xs text-ink-muted">
                {t("chatStart")}
              </p>
            )}
          </div>
          <ol aria-label={t("chatLabel")} className="flex flex-col">
            <ChatRows
              rows={chatRows(items, viewerId)}
              reactions={{ signedIn: viewerId !== null }}
            />
          </ol>
        </div>
      </div>
      <p className="border-t border-line bg-chat-bubble px-4 py-2.5 text-center text-sm text-ink-muted">
        {t("howToPost")}
      </p>
    </div>
  );
}
