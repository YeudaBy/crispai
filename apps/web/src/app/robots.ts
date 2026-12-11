import type { MetadataRoute } from "next";

import { absoluteUrl, searchIndexingEnabled, TRAINING_CRAWLERS } from "@/lib/seo";

// SEARCH_INDEXING is read when the request comes in, so one image serves every environment.
export const dynamic = "force-dynamic";

/** Signed-in screens and endpoints with nothing for search; their pages say noindex too. */
const PRIVATE_PATHS = [
  "/api/",
  "/v1/",
  "/r/*/edit",
  "/r/*/cook",
  "/new",
  "/settings",
  "/saved",
  "/shopping",
  "/pantry",
  "/kitchen",
  "/notifications",
  "/staff",
];

export default function robots(): MetadataRoute.Robots {
  if (!searchIndexingEnabled()) {
    return { rules: [{ userAgent: "*", disallow: "/" }] };
  }
  return {
    rules: [
      { userAgent: "*", allow: "/", disallow: PRIVATE_PATHS },
      { userAgent: [...TRAINING_CRAWLERS], disallow: "/" },
    ],
    sitemap: absoluteUrl("/sitemap.xml"),
  };
}
