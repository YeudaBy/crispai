import { loadPublicCatalog } from "@/lib/catalog";
import { llmsText, LLMS_RECIPE_COUNT } from "@/lib/llms";
import { searchIndexingEnabled } from "@/lib/seo";

// Built from the API on request, like the sitemap; each API page is cached for an hour.
export const dynamic = "force-dynamic";

const HEADERS = {
  "Content-Type": "text/plain; charset=utf-8",
  "Cache-Control": "public, max-age=3600",
};

/** /llms.txt (llmstxt.org): a map of the site for AI assistants. See docs/seo.md. */
export async function GET(): Promise<Response> {
  // A server that is not the public site has nothing to point assistants at.
  if (!searchIndexingEnabled()) return new Response("Not found\n", { status: 404 });
  try {
    const { recipes, landing } = await loadPublicCatalog(LLMS_RECIPE_COUNT);
    return new Response(llmsText(recipes, landing), { headers: HEADERS });
  } catch (error) {
    // The description of the site is still useful while the API is unreachable.
    console.error("llms.txt: could not list recipes", error);
    return new Response(llmsText([], []), {
      headers: { ...HEADERS, "Cache-Control": "no-store" },
    });
  }
}
