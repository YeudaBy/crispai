"use client";

import { type Schemas, unwrap } from "@crispai/api-client";
import { useState } from "react";
import { useTranslations } from "next-intl";
import { toast } from "sonner";

import { ReactionAddIcon } from "@/components/icons";
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover";
import { browserApi } from "@/lib/api/browser";
import { haptic } from "@/lib/haptics";
import { cn } from "@/lib/utils";

import { useSignIn } from "./use-sign-in";

export type ReactionSummary = Schemas["ReactionSummary"];
type Emoji = Schemas["ReactionEmoji"];
type Target = Schemas["ReactionTarget"];

/** The six reactions, in the order the picker shows them. */
export const REACTIONS: readonly { emoji: Emoji; glyph: string }[] = [
  { emoji: "heart", glyph: "❤️" },
  { emoji: "yum", glyph: "😋" },
  { emoji: "fire", glyph: "🔥" },
  { emoji: "clap", glyph: "👏" },
  { emoji: "laugh", glyph: "😂" },
  { emoji: "wow", glyph: "😮" },
];
const GLYPH = Object.fromEntries(REACTIONS.map((r) => [r.emoji, r.glyph])) as Record<Emoji, string>;

/**
 * Emoji reactions on a recipe, comment, reply or "I cooked this" post: a chip for each emoji
 * someone chose with its count, and a button that opens the six choices. One reaction per
 * person: picking another replaces yours, and pressing yours again takes it back.
 */
export function Reactions({
  targetType,
  targetId,
  initial,
  signedIn,
  className,
}: {
  targetType: Target;
  targetId: string;
  initial: ReactionSummary | undefined;
  signedIn: boolean;
  className?: string;
}) {
  const t = useTranslations("social.reactions");
  const ts = useTranslations("social");
  const signIn = useSignIn();
  const [summary, setSummary] = useState<ReactionSummary>(initial ?? { counts: [], mine: null });
  const [open, setOpen] = useState(false);
  const [busy, setBusy] = useState(false);

  async function choose(emoji: Emoji) {
    setOpen(false);
    if (!signedIn) return signIn();
    if (busy) return;
    setBusy(true);
    const path = { params: { path: { target_type: targetType, target_id: targetId } } };
    try {
      const next = unwrap(
        summary.mine === emoji
          ? await browserApi.DELETE("/v1/reactions/{target_type}/{target_id}", path)
          : await browserApi.PUT("/v1/reactions/{target_type}/{target_id}", {
              ...path,
              body: { emoji },
            }),
      );
      setSummary(next);
      haptic("tick");
    } catch {
      haptic("error");
      toast.error(ts("error"));
    } finally {
      setBusy(false);
    }
  }

  return (
    <div
      role="group"
      aria-label={t("label")}
      className={cn("flex flex-wrap items-center gap-1.5 print:hidden", className)}
    >
      {summary.counts.map(({ emoji, count }) => {
        const mine = summary.mine === emoji;
        return (
          <button
            key={emoji}
            type="button"
            aria-pressed={mine}
            aria-label={t("chip", { name: t(`names.${emoji}`), count })}
            disabled={busy}
            onClick={() => choose(emoji)}
            className={cn(
              "inline-flex min-h-11 min-w-11 items-center justify-center gap-1 rounded-full border px-3 text-sm tabular-nums transition-colors",
              "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-accent",
              mine
                ? "border-accent bg-accent-soft text-ink"
                : "border-line bg-surface text-ink-muted hover:border-ink-muted",
            )}
          >
            <span aria-hidden>{GLYPH[emoji]}</span>
            <span aria-hidden>{count}</span>
          </button>
        );
      })}
      <Popover open={open} onOpenChange={setOpen}>
        <PopoverTrigger
          type="button"
          aria-label={t("add")}
          title={t("add")}
          disabled={busy}
          className="inline-flex size-11 items-center justify-center rounded-full text-ink-muted transition-colors hover:bg-surface hover:text-ink focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-accent"
        >
          <ReactionAddIcon size={20} />
        </PopoverTrigger>
        <PopoverContent className="flex w-auto gap-0.5 rounded-full p-1">
          {REACTIONS.map(({ emoji, glyph }) => (
            <button
              key={emoji}
              type="button"
              aria-pressed={summary.mine === emoji}
              aria-label={t(`names.${emoji}`)}
              title={t(`names.${emoji}`)}
              onClick={() => choose(emoji)}
              className={cn(
                "inline-flex size-11 items-center justify-center rounded-full text-xl transition-transform hover:scale-110 motion-reduce:hover:scale-100",
                "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-accent",
                summary.mine === emoji && "bg-accent-soft",
              )}
            >
              <span aria-hidden>{glyph}</span>
            </button>
          ))}
        </PopoverContent>
      </Popover>
    </div>
  );
}
