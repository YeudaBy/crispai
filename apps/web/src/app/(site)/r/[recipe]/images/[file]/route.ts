import { variantForFile } from "@/features/recipe/share-image";
import { parseRecipeParam } from "@/features/recipe/params";
import { SERVER_API_URL } from "@/lib/env";

/**
 * Link-preview card and photo crops for a recipe, proxied from the API so they live on the
 * site's own domain (`/r/{id}-{slug}/images/card.jpg`). The API renders each image once and
 * keeps it; here we only cache and pass it on.
 */
export const dynamic = "force-dynamic";

const CACHE = "public, max-age=86400, stale-while-revalidate=604800";

export async function GET(
  _request: Request,
  { params }: { params: Promise<{ recipe: string; file: string }> },
): Promise<Response> {
  const { recipe, file } = await params;
  const parsed = parseRecipeParam(recipe);
  const variant = variantForFile(file);
  if (!parsed || !variant) return new Response(null, { status: 404 });

  const target = new URL(
    `/v1/recipes/${encodeURIComponent(parsed.id)}/share-image/${variant}`,
    SERVER_API_URL,
  );
  let upstream: Response;
  try {
    upstream = await fetch(target, { next: { revalidate: 3600 } });
  } catch {
    return new Response(null, { status: 502 });
  }
  if (!upstream.ok) {
    return new Response(null, { status: upstream.status === 404 ? 404 : 502 });
  }
  return new Response(upstream.body, {
    headers: { "content-type": "image/jpeg", "cache-control": CACHE },
  });
}
