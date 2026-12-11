import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { BetaGuide } from "@/features/beta/beta-guide";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("beta");
  return {
    title: t("metaTitle"),
    description: t("description"),
    alternates: { canonical: "/beta" },
  };
}

export default function BetaPage() {
  return <BetaGuide />;
}
