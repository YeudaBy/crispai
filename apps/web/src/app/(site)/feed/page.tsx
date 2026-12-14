import { unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { ActivityFeed } from "@/features/activity/activity-feed";
import { GroupHeader } from "@/features/activity/chat-group";
import { serverApi } from "@/lib/api/server";
import { getViewer } from "@/lib/session/server";

export const dynamic = "force-dynamic";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("activity");
  return { title: t("groupName"), description: t("intro"), alternates: { canonical: "/feed" } };
}

/**
 * "What's cooking?" as a group chat: what people made, published and said. The top bar opens the
 * group's details, where you pick whose messages to see.
 */
export default async function FeedPage({
  searchParams,
}: {
  searchParams: Promise<{ tab?: string }>;
}) {
  const [viewer, api, { tab }] = await Promise.all([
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
      <ActivityFeed
        key={scope}
        scope={scope}
        initial={page}
        viewerId={viewer?.id ?? null}
        header={<GroupHeader scope={scope} />}
      />
    </div>
  );
}
