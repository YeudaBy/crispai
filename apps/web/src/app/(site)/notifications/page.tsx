import { unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { NotificationList } from "@/features/notifications/notification-list";
import { serverApi } from "@/lib/api/server";
import { getViewer } from "@/lib/session/server";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("notifications");
  return { title: t("title"), robots: { index: false } };
}

export default async function NotificationsPage() {
  if (!(await getViewer())) redirect("/login?next=/notifications");
  const [t, api] = await Promise.all([getTranslations("notifications"), serverApi()]);
  const page = unwrap(await api.GET("/v1/notifications", { params: { query: { limit: 30 } } }));
  return (
    <div className="flex flex-col gap-6">
      <h1 className="text-2xl font-extrabold sm:text-3xl">{t("title")}</h1>
      <NotificationList initial={page} />
    </div>
  );
}
