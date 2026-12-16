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
 *
 * `compact` folds it all into one pill (the top emojis and the total, or the add icon) that
 * opens the six choices with their counts, for a row that has no room for chips.
 */
export function Reactions({
  targetType,
  targetId,
  initial,
  signedIn,
  compact = false,
  className,
}: {
  targetType: Target;
  targetId: string;
  initial: ReactionSummary | undefined;
  signedIn: boolean;
  compact?: boolean;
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

  const total = summary.counts.reduce((n, c) => n + c.count, 0);
  const top = [...summary.counts].sort((a, b) => b.count - a.count).slice(0, 3);
  const countOf = (emoji: Emoji) => summary.counts.find((c) => c.emoji === emoji)?.count ?? 0;

  const picker = (
    <PopoverContent className="flex w-auto gap-0.5 rounded-full p-1">
      {REACTIONS.map(({ emoji, glyph }) => {
        const n = compact ? countOf(emoji) : 0;
        return (
          <button
            key={emoji}
            type="button"
            aria-pressed={summary.mine === emoji}
            aria-label={
              n ? t("chip", { name: t(`names.${emoji}`), count: n }) : t(`names.${emoji}`)
            }
            title={t(`names.${emoji}`)}
            onClick={() => choose(emoji)}
            className={cn(
              "relative inline-flex size-11 items-center justify-center rounded-full text-xl transition-transform hover:scale-110 motion-reduce:hover:scale-100",
              "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-accent",
              summary.mine === emoji && "bg-accent-soft",
            )}
          >
            <span aria-hidden>{glyph}</span>
            {n > 0 && (
              <span
                aria-hidden
                className="absolute -bottom-0.5 end-0 min-w-4 rounded-full bg-surface-2 px-1 text-center text-[10px] leading-4 font-semibold text-ink-soft tabular-nums"
              >
                {n}
              </span>
            )}
          </button>
        );
      })}
    </PopoverContent>
  );

  if (compact) {
    return (
      <Popover open={open} onOpenChange={setOpen}>
        <PopoverTrigger
          type="button"
          aria-label={total ? t("summary", { count: total }) : t("add")}
          title={t("add")}
          disabled={busy}
          className={cn(
            "inline-flex min-h-12 min-w-12 shrink-0 items-center justify-center gap-1.5 rounded-full border px-3 text-sm font-medium tabular-nums transition-colors print:hidden",
            "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-accent",
            summary.mine
              ? "border-accent bg-accent-soft text-ink"
              : "border-line text-ink-soft hover:bg-surface-2 hover:text-ink",
            className,
          )}
        >
          {total ? (
            <>
              <span aria-hidden className="flex -space-x-1 rtl:space-x-reverse">
                {top.map((c) => (
                  <span key={c.emoji} className="text-base leading-none">
                    {GLYPH[c.emoji]}
                  </span>
                ))}
              </span>
              <span aria-hidden>{total}</span>
            </>
          ) : (
            <ReactionAddIcon size={20} />
          )}
        </PopoverTrigger>
        {picker}
      </Popover>
    );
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
        {picker}
      </Popover>
    </div>
  );
}
