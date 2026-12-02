"use client";

import { useEffect } from "react";

import { recipePath } from "@/features/recipe/params";
import { browserApi } from "@/lib/api/browser";

import { needsRefresh, type OfflineRecipe, readOfflineIndex } from "./offline-index";

/** At most this many saved recipes are kept on the device. */
const MAX_KEPT = 50;

async function savedRecipes(): Promise<OfflineRecipe[]> {
  const { data: collections } = await browserApi.GET("/v1/collections");
  const saved = collections?.find((c) => c.is_default);
  if (!saved) return [];
  const { data: page } = await browserApi.GET("/v1/collections/{collection_id}/recipes", {
    params: { path: { collection_id: saved.id }, query: { limit: MAX_KEPT } },
  });
  return (page?.items ?? []).map((r) => ({ path: recipePath(r), title: r.title }));
}

/**
 * Registers the service worker (production only) and keeps the signed-in user's saved recipes
 * available offline. Signing out (viewerId null) makes the worker drop them.
 */
export function OfflineSync({ viewerId }: { viewerId: string | null }) {
  useEffect(() => {
    if (process.env.NODE_ENV !== "production" || !("serviceWorker" in navigator)) return;
    let cancelled = false;
    void (async () => {
      const registration = await navigator.serviceWorker.register("/sw.js");
      const worker =
        registration.active ?? (await navigator.serviceWorker.ready.then((r) => r.active));
      if (!worker || cancelled) return;
      worker.postMessage({ type: "session", user: viewerId });
      if (!viewerId) return;
      const recipes = await savedRecipes();
      if (cancelled) return;
      if (needsRefresh(await readOfflineIndex(), viewerId, recipes, Date.now())) {
        worker.postMessage({ type: "keep", user: viewerId, recipes });
      }
    })().catch(() => undefined); // offline or unsupported: nothing to do
    return () => {
      cancelled = true;
    };
  }, [viewerId]);
  return null;
}
