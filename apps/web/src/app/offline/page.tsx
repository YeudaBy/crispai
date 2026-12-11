import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { OfflineList } from "@/features/offline/offline-list";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("offline");
  return { title: t("title"), robots: { index: false } };
}

/**
 * Shown by the service worker for pages that are not on the device. Static (no user data), so
 * one cached copy serves everyone.
 */
export default async function OfflinePage() {
  const t = await getTranslations("offline");
  return (
    <main id="content" className="mx-auto flex max-w-md flex-col gap-6 px-4 py-12">
      <h1 className="text-2xl font-medium">{t("title")}</h1>
      <p>{t("body")}</p>
      <OfflineList />
    </main>
  );
}
