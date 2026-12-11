"use client";

import Link from "next/link";
import { useTranslations } from "next-intl";
import { useEffect, useState } from "react";

import { type OfflineRecipe, readOfflineIndex } from "./offline-index";

/** The recipes kept on this device, read from the service worker's cache. */
export function OfflineList() {
  const t = useTranslations("offline");
  const [recipes, setRecipes] = useState<OfflineRecipe[] | null>(null);
  useEffect(() => {
    readOfflineIndex()
      .then((index) => setRecipes(index?.recipes ?? []))
      .catch(() => setRecipes([]));
  }, []);
  if (recipes === null) return null;
  if (recipes.length === 0) return <p className="text-ink-muted">{t("none")}</p>;
  return (
    <section aria-labelledby="offline-saved" className="flex flex-col gap-3">
      <h2 id="offline-saved" className="text-lg font-medium">
        {t("saved")}
      </h2>
      <ul className="flex flex-col gap-2">
        {recipes.map((r) => (
          <li key={r.path}>
            {/* A full page load, so the service worker answers from its cache. */}
            <a
              href={r.path}
              dir="auto"
              className="flex min-h-11 items-center rounded-xl border border-line bg-surface px-4 font-medium hover:border-accent"
            >
              {r.title}
            </a>
          </li>
        ))}
      </ul>
      <Link href="/" className="font-medium text-accent hover:text-ink">
        {t("retry")}
      </Link>
    </section>
  );
}
