"use client";

import { unwrap } from "@crispai/api-client";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { useTranslations } from "next-intl";

import { browserApi } from "@/lib/api/browser";

export function NewCollectionForm() {
  const t = useTranslations("collections");
  const router = useRouter();
  const [busy, setBusy] = useState(false);
  async function create(form: FormData) {
    const name = String(form.get("name") ?? "").trim();
    if (!name) return;
    setBusy(true);
    try {
      const created = unwrap(
        await browserApi.POST("/v1/collections", { body: { name, visibility: "private" } }),
      );
      router.push(`/collections/${created.id}`);
    } finally {
      setBusy(false);
    }
  }
  return (
    <form action={create} className="flex max-w-md gap-2">
      <label htmlFor="collection-name" className="sr-only">
        {t("name")}
      </label>
      <input
        id="collection-name"
        name="name"
        required
        maxLength={80}
        placeholder={t("new")}
        className="min-h-11 flex-1 rounded-xl border border-line bg-surface px-3"
      />
      <button
        type="submit"
        disabled={busy}
        className="min-h-11 rounded-full bg-accent px-5 font-semibold text-accent-ink disabled:opacity-60"
      >
        {t("create")}
      </button>
    </form>
  );
}
