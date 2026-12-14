import { assetLinks } from "@/lib/app-links";

// The same file on every host (app, aliases, landing), built once at build time.
export const dynamic = "force-static";

/**
 * Digital Asset Links for Android App Links (docs/deep-links.md). Android fetches this without
 * following redirects, so it must answer 200 with JSON on each host the app claims.
 */
export function GET(): Response {
  return new Response(`${JSON.stringify(assetLinks(), null, 2)}\n`, {
    headers: {
      "Content-Type": "application/json",
      "Cache-Control": "public, max-age=3600",
    },
  });
}
