"use client";

import { type Schemas, unwrap } from "@crispai/api-client";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { useTranslations } from "next-intl";

import { useConfirm } from "@/components/confirm";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { browserApi } from "@/lib/api/browser";

/** Owner controls: rename, public/private, delete. */
export function CollectionAdmin({ collection }: { collection: Schemas["CollectionOut"] }) {
  const t = useTranslations("collections");
  const tu = useTranslations("ui");
  const confirm = useConfirm();
  const router = useRouter();
  const [busy, setBusy] = useState(false);
  const [renaming, setRenaming] = useState(false);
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

  async function rename(form: FormData) {
    const name = String(form.get("name") ?? "").trim();
    if (name && name !== collection.name) await patch({ name });
    setRenaming(false);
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
      <Button
        variant="outline"
        disabled={busy}
        onClick={() =>
          patch({ visibility: collection.visibility === "public" ? "private" : "public" })
        }
      >
        {collection.visibility === "public" ? t("makePrivate") : t("makePublic")}
      </Button>
      {!collection.is_default && (
        <>
          <Button variant="outline" disabled={busy} onClick={() => setRenaming(true)}>
            {t("rename")}
          </Button>
          <Button variant="outline" disabled={busy} className="text-danger" onClick={remove}>
            {t("delete")}
          </Button>
          <Dialog open={renaming} onOpenChange={setRenaming}>
            <DialogContent>
              <form action={rename} className="flex flex-col gap-4">
                <DialogHeader>
                  <DialogTitle>{t("rename")}</DialogTitle>
                </DialogHeader>
                <div className="flex flex-col gap-1">
                  <Label htmlFor="collection-name">{t("name")}</Label>
                  <Input
                    id="collection-name"
                    name="name"
                    required
                    maxLength={80}
                    defaultValue={collection.name}
                    dir="auto"
                  />
                </div>
                <DialogFooter>
                  <DialogClose asChild>
                    <Button type="button" variant="ghost">
                      {tu("cancel")}
                    </Button>
                  </DialogClose>
                  <Button type="submit" disabled={busy}>
                    {t("save")}
                  </Button>
                </DialogFooter>
              </form>
            </DialogContent>
          </Dialog>
        </>
      )}
    </div>
  );
}
