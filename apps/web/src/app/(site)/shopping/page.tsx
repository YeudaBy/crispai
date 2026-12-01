import { unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { ShoppingList } from "@/features/shopping/shopping-list";
import { serverApi } from "@/lib/api/server";
import { getViewer } from "@/lib/session/server";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("shopping");
  return { title: t("title"), robots: { index: false } };
}

export default async function ShoppingPage() {
  if (!(await getViewer())) redirect("/login?next=/shopping");
  const [t, api] = await Promise.all([getTranslations("shopping"), serverApi()]);
  const items = unwrap(await api.GET("/v1/shopping-list"));
  return (
    <div className="mx-auto flex max-w-2xl flex-col gap-6">
      <h1 className="text-2xl font-extrabold sm:text-3xl">{t("title")}</h1>
      <ShoppingList initial={items} />
    </div>
  );
}
