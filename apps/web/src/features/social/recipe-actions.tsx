"use client";

import { ApiError, type RecipeDocument, unwrap } from "@crispai/api-client";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { useTranslations } from "next-intl";

import { browserApi } from "@/lib/api/browser";

import { CollectionPicker } from "./collection-picker";
import { ReportButton } from "./report-dialog";
import { StarRating } from "./star-rating";
import { useSignIn } from "./use-sign-in";

const pill =
  "inline-flex min-h-11 items-center gap-2 rounded-full border border-line bg-surface px-4 font-semibold hover:border-accent disabled:opacity-60 aria-pressed:border-accent aria-pressed:bg-accent-soft";

/** Like, save, rate, fork, share, report and edit for one recipe. */
export function RecipeActions({ recipe, signedIn }: { recipe: RecipeDocument; signedIn: boolean }) {
  const t = useTranslations("social");
  const router = useRouter();
  const signIn = useSignIn();
  const [liked, setLiked] = useState(recipe.viewer.liked);
  const [likes, setLikes] = useState(recipe.stats.likes);
  const [saved, setSaved] = useState(recipe.viewer.saved);
  const [saves, setSaves] = useState(recipe.stats.saves);
  const [picker, setPicker] = useState(false);
  const [busy, setBusy] = useState<string | null>(null);
  const [message, setMessage] = useState<string | null>(null);
  const path = { params: { path: { recipe_id: recipe.id } } };
  const isPublished = recipe.status === "published";

  async function run(key: string, action: () => Promise<void>) {
    if (!signedIn) return signIn();
    setBusy(key);
    setMessage(null);
    try {
      await action();
    } catch {
      setMessage(t("error"));
    } finally {
      setBusy(null);
    }
  }

  const toggleLike = () =>
    run("like", async () => {
      const state = unwrap(
        liked
          ? await browserApi.DELETE("/v1/recipes/{recipe_id}/like", path)
          : await browserApi.POST("/v1/recipes/{recipe_id}/like", path),
      );
      setLiked(state.liked);
      setLikes(state.like_count);
    });

  const toggleSave = () =>
    run("save", async () => {
      const state = unwrap(
        saved
          ? await browserApi.DELETE("/v1/recipes/{recipe_id}/save", path)
          : await browserApi.POST("/v1/recipes/{recipe_id}/save", path),
      );
      setSaved(state.saved);
      setSaves(state.save_count);
    });

  const fork = () =>
    run("fork", async () => {
      const copy = unwrap(await browserApi.POST("/v1/recipes/{recipe_id}/fork", path));
      router.push(`/r/${copy.id}/edit`);
    });

  async function share() {
    const url = window.location.href.split("?")[0] ?? window.location.href;
    if (navigator.share) {
      await navigator.share({ title: recipe.title, url }).catch(() => undefined);
      return;
    }
    await navigator.clipboard?.writeText(url).catch(() => undefined);
    setMessage(t("copied"));
  }

  return (
    <div className="flex flex-col gap-3 print:hidden" dir="rtl" lang="he">
      <div className="flex flex-wrap items-center gap-2">
        {recipe.viewer.can_edit && (
          <Link href={`/r/${recipe.id}/edit`} className={`${pill} border-accent`}>
            ✎ {t("edit")}
          </Link>
        )}
        {isPublished && (
          <>
            <button
              type="button"
              className={pill}
              aria-pressed={liked}
              disabled={busy === "like"}
              onClick={toggleLike}
            >
              <span aria-hidden>{liked ? "♥" : "♡"}</span>
              {liked ? t("liked") : t("like")}
              <span className="text-ink-muted">{likes}</span>
            </button>
            <button
              type="button"
              className={pill}
              aria-pressed={saved}
              disabled={busy === "save"}
              onClick={toggleSave}
            >
              <span aria-hidden>🔖</span>
              {saved ? t("saved") : t("save")}
              <span className="text-ink-muted">{saves}</span>
            </button>
            {signedIn && (
              <button type="button" className={pill} onClick={() => setPicker(true)}>
                {t("saveTo")}
              </button>
            )}
            <button
              type="button"
              className={pill}
              disabled={busy === "fork"}
              onClick={fork}
              title={t("forkHint")}
            >
              <span aria-hidden>⑂</span>
              {busy === "fork" ? t("forking") : t("fork")}
            </button>
          </>
        )}
        <button type="button" className={pill} onClick={share}>
          <span aria-hidden>↗</span>
          {t("share")}
        </button>
        {isPublished && !recipe.viewer.can_edit && (
          <ReportButton targetType="recipe" targetId={recipe.id} signedIn={signedIn} />
        )}
      </div>
      {isPublished && (
        <StarRating
          recipeId={recipe.id}
          initial={recipe.viewer.rating ?? null}
          avg={recipe.stats.rating_avg ?? null}
          count={recipe.stats.rating_count}
          signedIn={signedIn}
          canRate={!recipe.viewer.can_edit}
        />
      )}
      <p role="status" aria-live="polite" className="min-h-5 text-sm text-ink-muted">
        {message}
      </p>
      {picker && (
        <CollectionPicker
          recipeId={recipe.id}
          onClose={(anySaved) => {
            setPicker(false);
            if (anySaved !== undefined) setSaved(anySaved);
          }}
        />
      )}
    </div>
  );
}

export function isApiError(error: unknown, status: number): boolean {
  return error instanceof ApiError && error.status === status;
}
