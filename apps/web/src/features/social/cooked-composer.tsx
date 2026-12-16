"use client";

import { type Schemas, unwrap } from "@crispai/api-client";
import { useEffect, useId, useRef, useState } from "react";
import { useTranslations } from "next-intl";

import { CloseIcon, PhotoIcon } from "@/components/icons";
import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";
import { browserApi } from "@/lib/api/browser";
import { ACCEPTED_IMAGES, uploadImage } from "@/lib/upload";
import { cn } from "@/lib/utils";

import { useSignIn } from "./use-sign-in";

export type CookedPost = Schemas["CookedOut"];

/** How many photos one "I made this" post can carry (the API's limit). */
export const MAX_PHOTOS = 4;

/** The Cooked list listens for this, so a post shared from the rate card shows up at once. */
export const COOKED_EVENT = "crispi:cooked";

const TAGS = ["tagChanged", "tagEasy", "tagAgain"] as const;

/**
 * "How did it turn out?": photos (up to four), a few words and quick tags, shared as an
 * "I made this" post. The stars, when there are any, are the viewer's rating from the card above.
 */
export function CookedComposer({
  recipeId,
  stars,
  signedIn,
  onPosted,
  className,
}: {
  recipeId: string;
  stars: number | null;
  signedIn: boolean;
  onPosted?: (post: CookedPost) => void;
  className?: string;
}) {
  const t = useTranslations("cooked");
  const te = useTranslations("editor");
  const signIn = useSignIn();
  const id = useId();
  const fileRef = useRef<HTMLInputElement>(null);
  const [files, setFiles] = useState<{ file: File; url: string }[]>([]);
  const [note, setNote] = useState("");
  const [busy, setBusy] = useState<string | null>(null);
  const [message, setMessage] = useState<string | null>(null);

  // Previews are blob: URLs; free each one when its photo is removed, and the rest on unmount.
  const urls = useRef<string[]>([]);
  useEffect(() => () => urls.current.forEach((u) => URL.revokeObjectURL(u)), []);

  function drop(url: string) {
    URL.revokeObjectURL(url);
    urls.current = urls.current.filter((u) => u !== url);
    setFiles((prev) => prev.filter((f) => f.url !== url));
  }

  function add(list: FileList | null) {
    if (!list) return;
    const room = MAX_PHOTOS - files.length;
    const picked = [...list]
      .slice(0, room)
      .map((file) => ({ file, url: URL.createObjectURL(file) }));
    urls.current.push(...picked.map((p) => p.url));
    setFiles((prev) => [...prev, ...picked]);
    if (fileRef.current) fileRef.current.value = "";
  }

  function tag(text: string) {
    setNote((prev) =>
      prev.includes(text) ? prev : prev.trim() ? `${prev.trim()}. ${text}` : text,
    );
  }

  async function share() {
    if (!signedIn) return signIn();
    setMessage(null);
    try {
      const mediaIds: string[] = [];
      for (const [i, { file }] of files.entries()) {
        const uploaded = await uploadImage(file, (phase) =>
          setBusy(
            phase === "uploading"
              ? t("uploadingPhoto", { n: i + 1, total: files.length })
              : te("processing"),
          ),
        );
        mediaIds.push(uploaded.id);
      }
      setBusy("…");
      const text = note.trim();
      const post = unwrap(
        await browserApi.POST("/v1/recipes/{recipe_id}/cooked", {
          params: { path: { recipe_id: recipeId } },
          body: {
            ...(text ? { note: text } : {}),
            ...(mediaIds.length ? { media_ids: mediaIds } : {}),
            ...(stars ? { stars } : {}),
          },
        }),
      );
      files.forEach((f) => drop(f.url));
      setNote("");
      setMessage(t("thanks"));
      onPosted?.(post);
      window.dispatchEvent(new CustomEvent(COOKED_EVENT, { detail: post }));
    } catch {
      setMessage(te("uploadFailed"));
    } finally {
      setBusy(null);
    }
  }

  const empty = files.length === 0 && !note.trim();
  return (
    <div className={cn("flex flex-col gap-3 text-start", className)}>
      <div className="flex gap-2 overflow-x-auto pb-1 [scrollbar-width:none]">
        {files.map(({ url }, i) => (
          <div
            key={url}
            className="relative size-20 shrink-0 overflow-hidden rounded-tile bg-surface sm:size-24"
          >
            {/* eslint-disable-next-line @next/next/no-img-element -- a local preview (blob: URL), not a served image */}
            <img src={url} alt={t("photoN", { n: i + 1 })} className="size-full object-cover" />
            <button
              type="button"
              onClick={() => drop(url)}
              aria-label={t("removePhoto", { n: i + 1 })}
              className="absolute end-0 top-0 grid size-11 place-items-center"
            >
              <span className="grid size-7 place-items-center rounded-full bg-black/60 text-white">
                <CloseIcon size={16} />
              </span>
            </button>
          </div>
        ))}
        {files.length < MAX_PHOTOS && (
          <label
            htmlFor={`${id}-photos`}
            className="flex size-20 shrink-0 cursor-pointer flex-col items-center justify-center gap-1 rounded-tile border-2 border-dashed border-line-strong text-xs font-medium text-ink-soft transition-colors hover:border-accent hover:text-accent has-[:focus-visible]:ring-2 has-[:focus-visible]:ring-focus sm:size-24"
          >
            <PhotoIcon size={24} />
            {files.length ? t("morePhoto") : t("addPhoto")}
            <input
              ref={fileRef}
              id={`${id}-photos`}
              type="file"
              multiple
              accept={ACCEPTED_IMAGES}
              onChange={(e) => add(e.currentTarget.files)}
              className="sr-only"
            />
          </label>
        )}
      </div>
      <label htmlFor={`${id}-note`} className="sr-only">
        {t("note")}
      </label>
      <Textarea
        id={`${id}-note`}
        value={note}
        onChange={(e) => setNote(e.target.value)}
        maxLength={1000}
        rows={2}
        dir="auto"
        placeholder={t("notePlaceholder")}
        className="bg-surface p-3 text-base"
      />
      <div className="flex flex-wrap gap-2" role="group" aria-label={t("tags")}>
        {TAGS.map((k) => (
          <button
            key={k}
            type="button"
            onClick={() => tag(t(k))}
            aria-pressed={note.includes(t(k))}
            className="min-h-11 rounded-full border border-line bg-surface px-4 text-sm text-ink-soft transition-colors hover:border-accent hover:text-accent aria-pressed:border-accent aria-pressed:bg-accent-soft aria-pressed:text-accent"
          >
            {t(k)}
          </button>
        ))}
      </div>
      <Button
        type="button"
        onClick={share}
        disabled={busy !== null || (empty && !stars)}
        className="min-h-12 w-full sm:w-auto sm:self-start sm:px-8"
      >
        {busy ?? t("share")}
      </Button>
      <p role="status" aria-live="polite" className="text-sm text-ink-muted empty:hidden">
        {message}
      </p>
    </div>
  );
}
