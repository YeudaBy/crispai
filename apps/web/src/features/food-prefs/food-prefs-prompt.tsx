"use client";

import { useQueryClient } from "@tanstack/react-query";
import Link from "next/link";
import { useTranslations } from "next-intl";
import { useState } from "react";

import { browserApi } from "@/lib/api/browser";

import { FOOD_PREFS_QUERY, useFoodPrefs } from "./food-prefs-context";

/**
 * For people who signed up before the food step: one quiet card on the home page, until they
 * set their preferences or say not now. Never shown again after either.
 */
export function FoodPrefsPrompt() {
  const t = useTranslations("foodPrefs.prompt");
  const prefs = useFoodPrefs();
  const queryClient = useQueryClient();
  const [dismissed, setDismissed] = useState(false);
  if (!prefs || prefs.asked_at || dismissed) return null;
  async function notNow() {
    setDismissed(true);
    const { data } = await browserApi.POST("/v1/me/food-preferences/asked");
    if (data) queryClient.setQueryData(FOOD_PREFS_QUERY, data);
  }
  return (
    <aside
      aria-labelledby="food-prompt"
      className="flex flex-col gap-3 rounded-card border border-line bg-surface p-4 sm:flex-row sm:items-center sm:justify-between sm:p-5"
    >
      <div className="flex flex-col gap-1">
        <h2 id="food-prompt" className="font-medium">
          {t("title")}
        </h2>
        <p className="text-sm text-ink-muted">{t("body")}</p>
      </div>
      <div className="flex shrink-0 gap-2">
        <Link
          href="/settings/food"
          className="inline-flex min-h-11 items-center rounded-full bg-primary px-5 text-sm font-medium text-primary-foreground outline-none hover:opacity-90 focus-visible:ring-2 focus-visible:ring-focus"
        >
          {t("set")}
        </Link>
        <button
          type="button"
          onClick={notNow}
          className="inline-flex min-h-11 items-center rounded-full px-4 text-sm font-medium text-accent outline-none hover:text-ink focus-visible:ring-2 focus-visible:ring-focus"
        >
          {t("notNow")}
        </button>
      </div>
    </aside>
  );
}
