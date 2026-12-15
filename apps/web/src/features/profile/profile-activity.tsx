"use client";

import { type Schemas, unwrap } from "@crispai/api-client";
import Link from "next/link";
import { useTranslations } from "next-intl";
import { useState } from "react";

import { EmptyState } from "@/components/empty-state";
import { EyeIcon, LockIcon } from "@/components/icons";
import { Button } from "@/components/ui/button";
import { ChatRows } from "@/features/activity/activity-message";
import { type ActivityItem, chatRows } from "@/features/activity/chat";
import { browserApi } from "@/lib/api/browser";

type Page = { items: ActivityItem[]; next_cursor: string | null };
type Visibility = Schemas["ActivityVisibility"];

/**
 * A member's own corner of "What's cooking": the same bubbles as the group chat, only theirs and
 * newest first. Who may read it follows their activity setting; the page decides that and shows
 * `LockedActivity` instead when the viewer may not.
 */
export function ProfileActivity({
  userId,
  initial,
  isMe,
  visibility,
  signedIn,
}: {
  userId: string;
  initial: Page;
  isMe: boolean;
  /** The member's own setting, shown on their own profile with a way to change it. */
  visibility: Visibility;
  signedIn: boolean;
}) {
  const t = useTranslations("profile");
  const [items, setItems] = useState(initial.items);
  const [cursor, setCursor] = useState(initial.next_cursor);
  const [loading, setLoading] = useState(false);
  const [failed, setFailed] = useState(false);

  async function more() {
    if (!cursor) return;
    setLoading(true);
    setFailed(false);
    try {
      const page = unwrap(
        await browserApi.GET("/v1/users/{user_id}/activity", {
          params: { path: { user_id: userId }, query: { cursor } },
        }),
      );
      setItems((prev) => {
        const seen = new Set(prev.map((i) => i.id));
        return [...prev, ...page.items.filter((i) => !seen.has(i.id))];
      });
      setCursor(page.next_cursor);
    } catch {
      setFailed(true);
    } finally {
      setLoading(false);
    }
  }

  // chatRows lays a chat out oldest first; handing it the list reversed gives newest first.
  const rows = chatRows([...items].reverse(), null);

  return (
    <div className="flex flex-col gap-3">
      {isMe && (
        <p className="flex min-h-11 items-center gap-2 rounded-tile bg-surface-2 px-4 text-sm text-ink-soft">
          <EyeIcon size={18} className="shrink-0" />
          <span className="flex-1">{t("activityWho", { visibility })}</span>
          <Link
            href="/settings#activity"
            className="inline-flex min-h-11 items-center font-semibold text-accent hover:text-ink"
          >
            {t("activityChange")}
          </Link>
        </p>
      )}
      {items.length === 0 ? (
        <EmptyState art="recipes" title={isMe ? t("noActivityMine") : t("noActivity")} />
      ) : (
        <ol className="flex max-w-xl flex-col" aria-label={t("activity")}>
          <ChatRows rows={rows} showAuthor={false} reactions={{ signedIn }} />
        </ol>
      )}
      {cursor && (
        <div className="flex max-w-xl justify-center">
          <Button variant="outline" onClick={() => void more()} disabled={loading}>
            {failed ? t("activityRetry") : t("activityMore")}
          </Button>
        </div>
      )}
    </div>
  );
}

/** What someone who may not read a member's activity sees in its place. */
export function LockedActivity({ name }: { name: string }) {
  const t = useTranslations("profile");
  return (
    <div className="flex max-w-xl flex-col items-center gap-2 rounded-card bg-surface-2 px-6 py-10 text-center">
      <LockIcon size={28} className="text-ink-muted" />
      <p className="text-lg font-semibold">{t("activityLockedTitle", { name })}</p>
      <p className="text-ink-soft">{t("activityLockedBody", { name })}</p>
    </div>
  );
}
