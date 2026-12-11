"use client";

import { unwrap } from "@crispai/api-client";
import { useRouter } from "next/navigation";
import { useEffect, useRef, useState } from "react";
import { useTranslations } from "next-intl";
import { toast } from "sonner";

import { browserApi } from "@/lib/api/browser";
import { haptic } from "@/lib/haptics";
import { useSignIn } from "@/features/social/use-sign-in";

/** How long a button shows its "added" state before it goes back to normal. */
export const ADDED_MS = 1600;

/**
 * Add ingredient lines to the signed-in user's shopping list. The outcome shows as a toast (with
 * a link to the list), a short vibration, and `added`: the key of the button that was pressed, for
 * ADDED_MS, so that button can show a tick.
 */
export function useAddToShoppingList(recipeId: string, signedIn: boolean) {
  const t = useTranslations("shopping");
  const router = useRouter();
  const signIn = useSignIn();
  const [busy, setBusy] = useState(false);
  const [added, setAdded] = useState<string | null>(null);
  const timer = useRef<ReturnType<typeof setTimeout> | undefined>(undefined);

  useEffect(() => () => clearTimeout(timer.current), []);

  async function add(texts: string[], key = "all") {
    if (!signedIn) return signIn();
    if (!texts.length) {
      toast(t("nothingMissing"));
      return;
    }
    setBusy(true);
    try {
      const rows = unwrap(
        await browserApi.POST("/v1/shopping-list/items", {
          body: { items: texts.map((text) => ({ text: text.slice(0, 300), recipe_id: recipeId })) },
        }),
      );
      const message =
        rows.length === 0
          ? t("alreadyThere")
          : rows.length === 1
            ? t("added")
            : t("addedMany", { count: rows.length });
      toast.success(message, {
        action: { label: t("view"), onClick: () => router.push("/shopping") },
      });
      haptic("tick");
      clearTimeout(timer.current);
      setAdded(key);
      timer.current = setTimeout(() => setAdded(null), ADDED_MS);
    } catch {
      haptic("error");
      toast.error(t("addFailed"));
    } finally {
      setBusy(false);
    }
  }

  return { add, busy, added };
}
