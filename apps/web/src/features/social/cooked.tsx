"use client";

import { type Schemas, unwrap } from "@crispai/api-client";
import Image from "next/image";
import Link from "next/link";
import { useEffect, useState } from "react";
import { useTranslations } from "next-intl";

import { browserApi } from "@/lib/api/browser";
import { ACCEPTED_IMAGES, uploadImage } from "@/lib/upload";

import { ReportButton } from "./report-dialog";
import { useSignIn } from "./use-sign-in";
import { ChefHatIcon } from "@/components/icons";
import { UserAvatar } from "@/components/user-avatar";
import { imageSrc } from "@/lib/media";
import { Textarea } from "@/components/ui/textarea";

type Post = Schemas["CookedOut"];

/** "I cooked this" posts: a photo and a note from people who made the recipe. */
export function Cooked({
  recipeId,
  signedIn,
  viewerId,
}: {
  recipeId: string;
  signedIn: boolean;
  viewerId: string | null;
}) {
  const t = useTranslations("cooked");
  const te = useTranslations("editor");
  const signIn = useSignIn();
  const [posts, setPosts] = useState<Post[] | null>(null);
  const [open, setOpen] = useState(false);
  const [busy, setBusy] = useState<string | null>(null);
  const [message, setMessage] = useState<string | null>(null);

  useEffect(() => {
    let alive = true;
    browserApi
      .GET("/v1/recipes/{recipe_id}/cooked", { params: { path: { recipe_id: recipeId } } })
      .then(unwrap)
      .then((page) => alive && setPosts(page.items))
      .catch(() => alive && setPosts([]));
    return () => {
      alive = false;
    };
  }, [recipeId]);

  async function submit(form: FormData) {
    const note = String(form.get("note") ?? "").trim();
    const file = form.get("photo");
    setMessage(null);
    try {
      let mediaId: string | undefined;
      if (file instanceof File && file.size > 0) {
        mediaId = (
          await uploadImage(file, (phase) =>
            setBusy(phase === "uploading" ? te("uploading") : te("processing")),
          )
        ).id;
      }
      setBusy("…");
      const post = unwrap(
        await browserApi.POST("/v1/recipes/{recipe_id}/cooked", {
          params: { path: { recipe_id: recipeId } },
          body: { ...(note ? { note } : {}), ...(mediaId ? { media_id: mediaId } : {}) },
        }),
      );
      setPosts((prev) => [post, ...(prev ?? [])]);
      setOpen(false);
      setMessage(t("thanks"));
    } catch {
      setMessage(te("uploadFailed"));
    } finally {
      setBusy(null);
    }
  }

  async function remove(post: Post) {
    unwrap(
      await browserApi.DELETE("/v1/cooked/{post_id}", { params: { path: { post_id: post.id } } }),
    );
    setPosts((prev) => (prev ?? []).filter((p) => p.id !== post.id));
  }

  return (
    <section aria-labelledby="cooked-title" className="flex flex-col gap-4" dir="rtl" lang="he">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h2 id="cooked-title" className="text-2xl font-medium">
          {t("title")}
        </h2>
        {!open && (
          <button
            type="button"
            onClick={() => (signedIn ? setOpen(true) : signIn())}
            className="inline-flex min-h-11 items-center gap-2 rounded-card bg-fresh px-5 font-medium text-white"
          >
            <ChefHatIcon /> {t("cta")}
          </button>
        )}
      </div>
      {open && (
        <form
          action={submit}
          className="flex flex-col gap-3 rounded-card border border-line bg-surface p-4"
        >
          <label className="flex flex-col gap-1 font-medium">
            {t("note")}
            <Textarea
              name="note"
              maxLength={1000}
              rows={3}
              dir="auto"
              className="p-3 text-base font-normal"
            />
          </label>
          <label className="flex flex-col gap-1 font-medium">
            {t("photo")}
            <input name="photo" type="file" accept={ACCEPTED_IMAGES} className="font-normal" />
          </label>
          <div className="flex gap-2">
            <button
              type="submit"
              disabled={busy !== null}
              className="min-h-11 rounded-card bg-accent px-5 font-medium text-accent-ink disabled:opacity-60"
            >
              {busy ?? t("submit")}
            </button>
            <button
              type="button"
              onClick={() => setOpen(false)}
              className="min-h-11 rounded-card px-4 font-medium"
            >
              {t("cancel")}
            </button>
          </div>
        </form>
      )}
      <p role="status" aria-live="polite" className="text-sm text-ink-muted">
        {message}
      </p>
      {posts === null ? null : posts.length === 0 ? (
        <p className="text-ink-muted">{t("empty")}</p>
      ) : (
        <ul className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
          {posts.map((p) => (
            <li
              key={p.id}
              className="flex flex-col overflow-hidden rounded-card border border-line bg-surface"
            >
              {p.photo?.url && (
                <div className="relative aspect-square">
                  <Image
                    src={imageSrc(p.photo, "md")!}
                    alt=""
                    fill
                    sizes="33vw"
                    className="object-cover"
                  />
                </div>
              )}
              <div className="flex flex-col gap-1 p-3">
                <Link
                  href={`/@${p.user.handle}`}
                  className="inline-flex items-center gap-2 font-medium hover:text-accent"
                >
                  <UserAvatar user={p.user} face="small" className="size-7" />
                  {p.user.display_name}
                </Link>
                {p.note && (
                  <p className="whitespace-pre-line" dir="auto">
                    {p.note}
                  </p>
                )}
                {viewerId === p.user.id ? (
                  <button
                    type="button"
                    onClick={() => remove(p)}
                    className="min-h-11 self-start text-sm text-danger"
                  >
                    {t("delete")}
                  </button>
                ) : (
                  <ReportButton
                    targetType="cooked_post"
                    targetId={p.id}
                    signedIn={signedIn}
                    className="self-start px-2 font-normal text-muted-foreground"
                  />
                )}
              </div>
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}
