"use client";

import { ApiError, type RecipeDocument, unwrap } from "@crispai/api-client";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { useTranslations } from "next-intl";

import { toast } from "sonner";

import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import { browserApi } from "@/lib/api/browser";
import { haptic } from "@/lib/haptics";
import { cn } from "@/lib/utils";

import { CollectionPicker } from "./collection-picker";
import { ReportDialog } from "./report-dialog";
import { useSignIn } from "./use-sign-in";
import {
  BookmarkFilledIcon,
  BookmarkIcon,
  DotsIcon,
  EditIcon,
  FlagIcon,
  FolderIcon,
  ForkIcon,
  HeartFilledIcon,
  HeartIcon,
  PrinterIcon,
  ShareIcon,
} from "@/components/icons";

/**
 * The recipe's actions as equal tiles in one row: like and save with their counts, edit for the
 * author, and a menu for the rest (add to a collection, your own version, share, print, report).
 * See docs/motion.md#recipe-actions.
 */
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
  const [reporting, setReporting] = useState(false);
  // The control that just turned on (liked, saved) pops once.
  const [popped, setPopped] = useState<string | null>(null);
  const path = { params: { path: { recipe_id: recipe.id } } };
  const isPublished = recipe.status === "published";

  async function run(key: string, action: () => Promise<void>) {
    if (!signedIn) return signIn();
    setBusy(key);
    try {
      await action();
    } catch {
      haptic("error");
      toast.error(t("error"));
    } finally {
      setBusy(null);
    }
  }

  function celebrate(key: string) {
    haptic("tick");
    setPopped(key);
    setTimeout(() => setPopped((current) => (current === key ? null : current)), 400);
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
      if (state.liked) celebrate("like");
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
      if (state.saved) celebrate("save");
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
    toast.success(t("copied"));
  }

  const owner = recipe.viewer.can_edit;
  // A soft rounded tile, accent-tinted while it is on. "Start cooking" is the page's filled button.
  const tile =
    "inline-flex h-13 min-w-0 flex-1 items-center justify-center gap-1.5 rounded-2xl bg-surface-2 px-2 font-semibold text-ink tabular-nums transition-[color,background-color,transform] duration-(--duration-fast) ease-out outline-none hover:bg-line active:scale-[0.97] focus-visible:ring-2 focus-visible:ring-focus disabled:opacity-60 aria-pressed:bg-accent-soft aria-pressed:text-accent data-pop:animate-pop";

  return (
    <div className="print:hidden" dir="rtl" lang="he">
      <div className="flex gap-2">
        {isPublished && (
          <button
            type="button"
            className={tile}
            aria-pressed={liked}
            aria-label={liked ? t("liked") : t("like")}
            disabled={busy === "like"}
            onClick={toggleLike}
            data-pop={popped === "like" || undefined}
          >
            {liked ? <HeartFilledIcon size={22} /> : <HeartIcon size={22} />}
            <span aria-label={t("likesCount", { count: likes })}>{likes}</span>
          </button>
        )}
        {isPublished && (
          <button
            type="button"
            className={tile}
            aria-pressed={saved}
            aria-label={saved ? t("saved") : t("save")}
            disabled={busy === "save"}
            onClick={toggleSave}
            data-pop={popped === "save" || undefined}
          >
            {saved ? <BookmarkFilledIcon size={22} /> : <BookmarkIcon size={22} />}
            <span aria-label={t("savesCount", { count: saves })}>{saves}</span>
          </button>
        )}
        {owner && (
          <Link href={`/r/${recipe.id}/edit`} className={cn(tile, "font-medium")}>
            <EditIcon size={20} /> {t("edit")}
          </Link>
        )}
        <DropdownMenu>
          <DropdownMenuTrigger asChild>
            <button type="button" className={tile} aria-label={t("moreActions")}>
              <DotsIcon size={22} />
            </button>
          </DropdownMenuTrigger>
          <DropdownMenuContent align="end" className="min-w-52">
            {isPublished && signedIn && (
              <DropdownMenuItem onSelect={() => setPicker(true)}>
                <FolderIcon /> {t("saveTo")}
              </DropdownMenuItem>
            )}
            {isPublished && (
              <DropdownMenuItem disabled={busy === "fork"} onSelect={fork}>
                <ForkIcon />
                <span className="flex flex-col">
                  {busy === "fork" ? t("forking") : t("fork")}
                  <span className="text-xs text-muted-foreground">{t("forkHint")}</span>
                </span>
              </DropdownMenuItem>
            )}
            <DropdownMenuItem onSelect={share}>
              <ShareIcon /> {t("share")}
            </DropdownMenuItem>
            <DropdownMenuItem onSelect={() => window.print()}>
              <PrinterIcon /> {t("print")}
            </DropdownMenuItem>
            {isPublished && !owner && (
              <>
                <DropdownMenuSeparator />
                <DropdownMenuItem
                  variant="destructive"
                  onSelect={() => (signedIn ? setReporting(true) : signIn())}
                >
                  <FlagIcon /> {t("report")}
                </DropdownMenuItem>
              </>
            )}
          </DropdownMenuContent>
        </DropdownMenu>
      </div>
      {picker && (
        <CollectionPicker
          recipeId={recipe.id}
          onClose={(anySaved) => {
            setPicker(false);
            if (anySaved !== undefined) setSaved(anySaved);
          }}
        />
      )}
      {reporting && (
        <ReportDialog
          targetType="recipe"
          targetId={recipe.id}
          onClose={() => setReporting(false)}
        />
      )}
    </div>
  );
}

export function isApiError(error: unknown, status: number): boolean {
  return error instanceof ApiError && error.status === status;
}
