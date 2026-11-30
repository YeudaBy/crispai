"use client";

import { type Schemas, unwrap } from "@crispai/api-client";
import { useEffect, useState } from "react";
import { useTranslations } from "next-intl";

import { browserApi } from "@/lib/api/browser";

import { Dialog } from "./dialog";

type Collection = Schemas["CollectionOut"];

/** Choose which of my collections contain this recipe; create a new one inline. */
export function CollectionPicker({
  recipeId,
  onClose,
}: {
  recipeId: string;
  onClose: (anySaved?: boolean) => void;
}) {
  const t = useTranslations("collections");
  const [items, setItems] = useState<Collection[] | null>(null);
  const [busy, setBusy] = useState<string | null>(null);

  useEffect(() => {
    let alive = true;
    browserApi
      .GET("/v1/collections", { params: { query: { recipe_id: recipeId } } })
      .then(unwrap)
      .then((rows) => alive && setItems(rows))
      .catch(() => alive && setItems([]));
    return () => {
      alive = false;
    };
  }, [recipeId]);

  async function toggle(collection: Collection) {
    setBusy(collection.id);
    try {
      const params = { params: { path: { collection_id: collection.id, recipe_id: recipeId } } };
      const updated = unwrap(
        collection.contains_recipe
          ? await browserApi.DELETE("/v1/collections/{collection_id}/items/{recipe_id}", params)
          : await browserApi.POST("/v1/collections/{collection_id}/items/{recipe_id}", params),
      );
      setItems((rows) =>
        (rows ?? []).map((c) =>
          c.id === updated.id ? { ...updated, contains_recipe: !collection.contains_recipe } : c,
        ),
      );
    } finally {
      setBusy(null);
    }
  }

  async function create(form: FormData) {
    const name = String(form.get("name") ?? "").trim();
    if (!name) return;
    const created = unwrap(
      await browserApi.POST("/v1/collections", { body: { name, visibility: "private" } }),
    );
    const added = unwrap(
      await browserApi.POST("/v1/collections/{collection_id}/items/{recipe_id}", {
        params: { path: { collection_id: created.id, recipe_id: recipeId } },
      }),
    );
    setItems((rows) => [...(rows ?? []), { ...added, contains_recipe: true }]);
  }

  const close = () => onClose(items ? items.some((c) => c.contains_recipe) : undefined);

  return (
    <Dialog title={t("title")} onClose={close}>
      {items === null ? (
        <p aria-busy="true">…</p>
      ) : (
        <ul className="flex max-h-72 flex-col gap-1 overflow-y-auto">
          {items.map((c) => (
            <li key={c.id}>
              <label className="flex min-h-11 cursor-pointer items-center gap-3 rounded-xl px-2 hover:bg-surface-2">
                <input
                  type="checkbox"
                  checked={Boolean(c.contains_recipe)}
                  disabled={busy === c.id}
                  onChange={() => toggle(c)}
                  className="size-5"
                />
                <span className="flex-1 font-semibold">{c.is_default ? t("default") : c.name}</span>
                <span className="text-sm text-ink-muted">
                  {t("items", { count: c.item_count })}
                </span>
              </label>
            </li>
          ))}
        </ul>
      )}
      <form action={create} className="flex gap-2">
        <label htmlFor="new-collection" className="sr-only">
          {t("name")}
        </label>
        <input
          id="new-collection"
          name="name"
          maxLength={80}
          required
          placeholder={t("new")}
          className="min-h-11 flex-1 rounded-xl border border-line bg-bg px-3"
        />
        <button
          type="submit"
          className="min-h-11 rounded-full border border-line px-4 font-semibold"
        >
          {t("create")}
        </button>
      </form>
      <button
        type="button"
        onClick={close}
        className="min-h-11 self-start rounded-full bg-accent px-5 font-semibold text-accent-ink"
      >
        {t("close")}
      </button>
    </Dialog>
  );
}
