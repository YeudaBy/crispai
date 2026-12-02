/**
 * The list of recipes the service worker (`public/sw.js`) keeps for offline use. The worker
 * writes it; pages read it straight from the Cache API.
 */
export const OFFLINE_INDEX_URL = "/__offline/index.json";
export const PAGES_CACHE = "crispai-pages-v1";

export interface OfflineRecipe {
  path: string;
  title: string;
}

export interface OfflineIndex {
  user: string | null;
  recipes: OfflineRecipe[];
  updatedAt?: number;
}

export async function readOfflineIndex(): Promise<OfflineIndex | null> {
  if (typeof caches === "undefined") return null;
  const hit = await caches.match(OFFLINE_INDEX_URL, { cacheName: PAGES_CACHE });
  return hit ? ((await hit.json()) as OfflineIndex) : null;
}

/** Re-keep when the saved set changed, or at most hourly to pick up edits. */
export function needsRefresh(
  index: OfflineIndex | null,
  user: string,
  recipes: OfflineRecipe[],
  now: number,
): boolean {
  if (!index || index.user !== user) return true;
  const have = index.recipes.map((r) => r.path).sort();
  const want = recipes.map((r) => r.path).sort();
  if (have.length !== want.length || have.some((p, i) => p !== want[i])) return true;
  return now - (index.updatedAt ?? 0) > 60 * 60 * 1000;
}
