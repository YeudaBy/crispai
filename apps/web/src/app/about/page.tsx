import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { AboutPage } from "@/features/about/about-page";
import { getTaxonomy } from "@/features/discover/taxonomy";
import { baseOpenGraph } from "@/lib/seo";
import { getViewer } from "@/lib/session/server";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("about");
  return {
    title: t("metaTitle"),
    description: t("metaDescription"),
    alternates: { canonical: "/about" },
    openGraph: {
      ...baseOpenGraph(),
      url: "/about",
      title: t("metaTitle"),
      description: t("metaDescription"),
    },
  };
}

/**
 * The page about the project, outside the (site) group: it brings its own header and footer.
 * The home page stays the recipe feed for everyone.
 */
export default async function About() {
  const [viewer, taxonomy] = await Promise.all([getViewer(), getTaxonomy().catch(() => null)]);
  return <AboutPage categories={taxonomy?.categories ?? []} signedIn={viewer !== null} />;
}
