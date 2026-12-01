import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { PrivacyPolicy } from "@/features/legal/privacy-policy";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("privacy");
  return {
    title: t("title"),
    description: t("description"),
    alternates: { canonical: "/privacy" },
  };
}

export default function PrivacyPage() {
  return <PrivacyPolicy />;
}
