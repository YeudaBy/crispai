import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { AboutPage } from "@/features/about/about-page";
import { getTaxonomy } from "@/features/discover/taxonomy";
import { landingUrl } from "@/lib/hosts";
import { baseOpenGraph } from "@/lib/seo";
import { getViewer } from "@/lib/session/server";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("about");
  // With a landing host (lib/hosts.ts) this page is its root; otherwise it lives at /about.
  const url = landingUrl() ?? "/about";
  return {
    title: t("metaTitle"),
    description: t("metaDescription"),
    alternates: { canonical: url },
    openGraph: {
      ...baseOpenGraph(),
      url,
      title: t("metaTitle"),
      description: t("metaDescription"),
    },
  };
}

/**
 * The page about the project, outside the (site) group: it brings its own header and footer.
 * On the landing host the proxy serves it at "/" and sends /about there.
 * The home page stays the recipe feed for everyone.
 */
export default async function About() {
  const [viewer, taxonomy] = await Promise.all([getViewer(), getTaxonomy().catch(() => null)]);
  return <AboutPage categories={taxonomy?.categories ?? []} signedIn={viewer !== null} />;
}
