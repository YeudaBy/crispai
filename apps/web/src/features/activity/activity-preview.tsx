"use client";

import Link from "next/link";
import { useTranslations } from "next-intl";

import { ChatRows } from "./activity-message";
import { type ActivityItem, chatRows } from "./chat";

/**
 * The last few messages of "what's cooking" on the home page, the way a chat app shows the end of
 * a conversation. The whole chat is one tap away.
 */
export function ActivityPreview({
  items,
  viewerId = null,
}: {
  items: ActivityItem[];
  viewerId?: string | null;
}) {
  const t = useTranslations("activity");
  if (!items.length) return null;
  return (
    <div className="relative isolate overflow-hidden rounded-card border border-line bg-chat-wall">
      <div aria-hidden="true" className="chat-wallpaper" />
      <ol aria-label={t("chatLabel")} className="flex flex-col ps-1 pe-6 pt-1 sm:ps-2 sm:pe-12">
        <ChatRows rows={chatRows(items, viewerId)} compact />
      </ol>
      <Link
        href="/feed?tab=everyone"
        className="flex min-h-11 items-center justify-center border-t border-line bg-chat-bubble px-4 text-sm font-medium text-accent transition-colors hover:text-ink"
      >
        {t("openChat")}
      </Link>
    </div>
  );
}
