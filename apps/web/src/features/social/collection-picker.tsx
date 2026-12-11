"use client";

import { type Schemas, unwrap } from "@crispai/api-client";
import { useEffect, useState } from "react";
import { useTranslations } from "next-intl";

import { browserApi } from "@/lib/api/browser";

import { Button } from "@/components/ui/button";
import { Checkbox } from "@/components/ui/checkbox";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";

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
              <Label className="min-h-11 cursor-pointer gap-3 rounded-card px-2 hover:bg-secondary">
                <Checkbox
                  checked={Boolean(c.contains_recipe)}
                  disabled={busy === c.id}
                  onCheckedChange={() => toggle(c)}
                />
                <span className="flex-1">{c.is_default ? t("default") : c.name}</span>
                <span className="text-sm font-normal text-muted-foreground">
                  {t("items", { count: c.item_count })}
                </span>
              </Label>
            </li>
          ))}
        </ul>
      )}
      <form action={create} className="flex gap-2">
        <label htmlFor="new-collection" className="sr-only">
          {t("name")}
        </label>
        <Input
          id="new-collection"
          name="name"
          maxLength={80}
          required
          placeholder={t("new")}
          className="flex-1 px-3"
        />
        <Button type="submit" variant="outline">
          {t("create")}
        </Button>
      </form>
      <Button type="button" onClick={close} className="justify-self-start">
        {t("close")}
      </Button>
    </Dialog>
  );
}
