import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { GroupInfo } from "@/features/activity/group-info";
import { getViewer } from "@/lib/session/server";

export const dynamic = "force-dynamic";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("activity");
  return { title: t("groupInfo"), robots: { index: false } };
}

/** The details of "What's cooking?", opened from the chat's top bar. */
export default async function FeedInfoPage({
  searchParams,
}: {
  searchParams: Promise<{ tab?: string }>;
}) {
  const [viewer, { tab }] = await Promise.all([getViewer(), searchParams]);
  const scope = viewer && tab !== "everyone" ? "following" : "everyone";
  return <GroupInfo scope={scope} visibility={viewer?.activity_visibility ?? null} />;
}
