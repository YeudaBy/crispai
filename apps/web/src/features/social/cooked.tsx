"use client";

import { type Schemas, unwrap } from "@crispai/api-client";
import Image from "next/image";
import Link from "next/link";
import { useEffect, useState } from "react";
import { useTranslations } from "next-intl";

import { browserApi } from "@/lib/api/browser";

import { COOKED_EVENT, CookedComposer } from "./cooked-composer";
import { ReportButton } from "./report-dialog";
import { Reactions } from "./reactions";
import { useSignIn } from "./use-sign-in";
import { ChefHatIcon, StarFilledIcon } from "@/components/icons";
import { UserAvatar } from "@/components/user-avatar";
import { imageSrc } from "@/lib/media";
import { cn } from "@/lib/utils";
import { Button } from "@/components/ui/button";

type Post = Schemas["CookedOut"];

/**
 * "I cooked this" posts: photos, stars and a note from people who made the recipe. Anyone who
 * can rate shares from the rate card above (the button jumps there); the author, who can't rate
 * their own recipe, shares here without stars.
 */
export function Cooked({
  recipeId,
  signedIn,
  viewerId,
  canRate = true,
}: {
  recipeId: string;
  signedIn: boolean;
  viewerId: string | null;
  canRate?: boolean;
}) {
  const t = useTranslations("cooked");
  const signIn = useSignIn();
  const [posts, setPosts] = useState<Post[] | null>(null);
  const [open, setOpen] = useState(false);

  useEffect(() => {
    function added(e: Event) {
      const post = (e as CustomEvent<Post>).detail;
      if (post.recipe_id !== recipeId) return;
      setPosts((prev) => [post, ...(prev ?? []).filter((p) => p.id !== post.id)]);
      setOpen(false);
    }
    window.addEventListener(COOKED_EVENT, added);
    return () => window.removeEventListener(COOKED_EVENT, added);
  }, [recipeId]);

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
        {!open &&
          (canRate ? (
            <Button asChild className="bg-fresh text-bg hover:bg-fresh/90">
              <a href="#rate">
                <ChefHatIcon /> {t("cta")}
              </a>
            </Button>
          ) : (
            <Button
              type="button"
              onClick={() => (signedIn ? setOpen(true) : signIn())}
              className="bg-fresh text-bg hover:bg-fresh/90"
            >
              <ChefHatIcon /> {t("cta")}
            </Button>
          ))}
      </div>
      {open && (
        <div className="rounded-card border border-line bg-surface-2 p-4">
          <CookedComposer recipeId={recipeId} stars={null} signedIn={signedIn} />
          <Button
            type="button"
            onClick={() => setOpen(false)}
            variant="ghost"
            className="mt-2 px-4"
          >
            {t("cancel")}
          </Button>
        </div>
      )}
      {posts === null ? null : posts.length === 0 ? (
        <p className="text-ink-muted">{t("empty")}</p>
      ) : (
        <ul className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
          {posts.map((p) => (
            <li
              key={p.id}
              className="flex flex-col overflow-hidden rounded-card border border-line bg-surface"
            >
              <Photos photos={p.photos?.length ? p.photos : p.photo ? [p.photo] : []} />
              <div className="flex flex-col gap-1 p-3">
                <Link
                  href={`/@${p.user.handle}`}
                  className="inline-flex items-center gap-2 font-medium hover:text-accent"
                >
                  <UserAvatar user={p.user} face="small" className="size-7" />
                  {p.user.display_name}
                </Link>
                {p.stars ? (
                  <p
                    className="flex items-center gap-0.5 text-accent"
                    aria-label={t("starsLabel", { count: p.stars })}
                  >
                    {Array.from({ length: p.stars }, (_, i) => (
                      <StarFilledIcon key={i} size={16} aria-hidden />
                    ))}
                  </p>
                ) : null}
                {p.note && (
                  <p className="whitespace-pre-line" dir="auto">
                    {p.note}
                  </p>
                )}
                <Reactions
                  targetType="cooked_post"
                  targetId={p.id}
                  initial={p.reactions}
                  signedIn={signedIn}
                  className="-mx-1"
                />
                {viewerId === p.user.id ? (
                  <Button
                    type="button"
                    onClick={() => remove(p)}
                    variant="ghost"
                    size="sm"
                    className="self-start px-2 font-normal text-danger"
                  >
                    {t("delete")}
                  </Button>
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

type Photo = NonNullable<Post["photo"]>;

/** A post's photos: one fills the frame; two sit side by side; three or four make a grid. */
function Photos({ photos }: { photos: Photo[] }) {
  const shown = photos.filter((p) => p.url);
  if (!shown.length) return null;
  return (
    <div
      className={cn(
        "grid aspect-square gap-0.5",
        shown.length === 1 ? "grid-cols-1" : "grid-cols-2",
        shown.length >= 3 && "grid-rows-2",
      )}
    >
      {shown.map((photo, i) => (
        <div
          key={photo.media_id}
          className={cn("relative", shown.length === 3 && i === 0 && "row-span-2")}
        >
          <Image
            src={imageSrc(photo, shown.length === 1 ? "md" : "thumb")!}
            alt=""
            fill
            sizes={shown.length === 1 ? "33vw" : "16vw"}
            className="object-cover"
          />
        </div>
      ))}
    </div>
  );
}
