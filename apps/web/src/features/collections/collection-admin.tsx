"use client";

import { type Schemas, unwrap } from "@crispai/api-client";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { useTranslations } from "next-intl";

import { useConfirm } from "@/components/confirm";
import { browserApi } from "@/lib/api/browser";

const button = "min-h-11 rounded-card border border-line px-4 font-medium";

/** Owner controls: rename, public/private, delete. */
export function CollectionAdmin({ collection }: { collection: Schemas["CollectionOut"] }) {
  const t = useTranslations("collections");
  const tu = useTranslations("ui");
  const confirm = useConfirm();
  const router = useRouter();
  const [busy, setBusy] = useState(false);
  const path = { params: { path: { collection_id: collection.id } } };

  async function patch(body: { name?: string; visibility?: "public" | "private" }) {
    setBusy(true);
    try {
      unwrap(await browserApi.PATCH("/v1/collections/{collection_id}", { ...path, body }));
      router.refresh();
    } finally {
      setBusy(false);
    }
  }

  async function rename() {
    const name = window.prompt(t("rename"), collection.name)?.trim();
    if (name) await patch({ name: name.slice(0, 80) });
  }

  async function remove() {
    if (
      !(await confirm({ title: t("deleteConfirm"), confirmLabel: tu("delete"), destructive: true }))
    )
      return;
    unwrap(await browserApi.DELETE("/v1/collections/{collection_id}", path));
    router.push("/saved");
    router.refresh();
  }

  return (
    <div className="flex flex-wrap gap-2">
      <button
        type="button"
        disabled={busy}
        className={button}
        onClick={() =>
          patch({ visibility: collection.visibility === "public" ? "private" : "public" })
        }
      >
        {collection.visibility === "public" ? t("makePrivate") : t("makePublic")}
      </button>
      {!collection.is_default && (
        <>
          <button type="button" disabled={busy} className={button} onClick={rename}>
            {t("rename")}
          </button>
          <button
            type="button"
            disabled={busy}
            className={`${button} text-danger`}
            onClick={remove}
          >
            {t("delete")}
          </button>
        </>
      )}
    </div>
  );
}
