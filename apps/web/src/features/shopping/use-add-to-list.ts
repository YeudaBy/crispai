"use client";

import { unwrap } from "@crispai/api-client";
import { useState } from "react";
import { useTranslations } from "next-intl";

import { browserApi } from "@/lib/api/browser";
import { useSignIn } from "@/features/social/use-sign-in";

/** Add ingredient lines to the signed-in user's shopping list, with a status message. */
export function useAddToShoppingList(recipeId: string, signedIn: boolean) {
  const t = useTranslations("shopping");
  const signIn = useSignIn();
  const [message, setMessage] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  async function add(texts: string[]) {
    if (!signedIn) return signIn();
    if (!texts.length) return;
    setBusy(true);
    try {
      const added = unwrap(
        await browserApi.POST("/v1/shopping-list/items", {
          body: { items: texts.map((text) => ({ text: text.slice(0, 300), recipe_id: recipeId })) },
        }),
      );
      setMessage(
        added.length === 0
          ? t("alreadyThere")
          : added.length === 1
            ? t("added")
            : t("addedMany", { count: added.length }),
      );
    } catch {
      setMessage(null);
    } finally {
      setBusy(false);
    }
  }

  return { add, message, busy };
}
