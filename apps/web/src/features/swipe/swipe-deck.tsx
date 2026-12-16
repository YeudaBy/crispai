"use client";

import Image from "next/image";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useTranslations } from "next-intl";
import {
  type PointerEvent as ReactPointerEvent,
  useEffect,
  useEffectEvent,
  useReducer,
  useRef,
  useState,
} from "react";
import { toast } from "sonner";

import { EmptyState } from "@/components/empty-state";
import {
  ClockIcon,
  CloseIcon,
  FlipIcon,
  HeartFilledIcon,
  HeartIcon,
  SoupIcon,
  UndoIcon,
} from "@/components/icons";
import { SteamLoader } from "@/components/steam-loader";
import { hasTaxonomyIcon, TaxonomyIcon } from "@/components/taxonomy-icon";
import { Button, buttonVariants } from "@/components/ui/button";
import { hueStyle } from "@/features/discover/category-hue";
import { recipePath } from "@/features/recipe/params";
import { Dialog } from "@/features/social/dialog";
import { useSignIn } from "@/features/social/use-sign-in";
import { browserApi } from "@/lib/api/browser";
import { haptic } from "@/lib/haptics";
import { useStoredString, writeStored } from "@/lib/local-store";
import { imageSrc } from "@/lib/media";
import { useDuration } from "@/lib/use-duration";
import { cn } from "@/lib/utils";

import {
  BATCH,
  deckReducer,
  dragDecision,
  dragProgress,
  EMPTY_DECK,
  keyAction,
  REFILL_AT,
  type SwipeAction,
  type SwipeCard,
} from "./model";

const HINT_KEY = "crispi.swipe.hint";
/** How long a decided card takes to fly off, in ms (matches duration-(--duration-base)). */
const LEAVE_MS = 220;
/** The API takes at most this many ids to leave out. */
const MAX_EXCLUDE = 200;

type Query = Record<string, string | string[]>;

/**
 * "מה בא לי?": one recipe at a time. Drag right (or the heart, or →) to save it to שמורים, left
 * (or ✕, or ←) to skip it for 30 days. Signed-in decisions go to the API; a guest can browse and
 * is asked to sign in when they save. The first batch comes from the server page.
 */
export function SwipeDeck({
  initial,
  query,
  signedIn,
  filtered,
  dietNames,
}: {
  initial: SwipeCard[];
  /** The filters the deck was asked with, sent again with every refill. */
  query: Query;
  signedIn: boolean;
  /** Whether any filter is on, for the "clear the filters" way out of an empty deck. */
  filtered: boolean;
  dietNames: Record<string, string>;
}) {
  const t = useTranslations("swipe");
  const router = useRouter();
  const signIn = useSignIn();
  const [state, dispatch] = useReducer(deckReducer, EMPTY_DECK, (empty) =>
    deckReducer(empty, { type: "loaded", cards: initial, asked: BATCH }),
  );
  const [failed, setFailed] = useState(false);
  const [drag, setDrag] = useState<{ x: number; y: number } | null>(null);
  /** The top card's width, measured when a drag starts. */
  const [width, setWidth] = useState(320);
  const [leaving, setLeaving] = useState<SwipeAction | null>(null);
  const [flippedId, setFlippedId] = useState<string | null>(null);
  const [asking, setAsking] = useState(false);
  const [summary, setSummary] = useState(false);
  const [announce, setAnnounce] = useState("");
  const hintSeen = useStoredString(HINT_KEY) !== null;
  const start = useRef<{ x: number; y: number; id: number } | null>(null);

  const top = state.cards[0];
  const flipped = top !== undefined && flippedId === top.recipe.id;
  const lastDecision = state.history.at(-1);

  // A ref, not state: it only guards against asking twice and never shows.
  const inFlight = useRef(false);

  /** Asks the API for more cards once `remaining` is down to REFILL_AT. Called from events. */
  async function loadMore(remaining: number) {
    if (state.exhausted || inFlight.current || remaining > REFILL_AT) return;
    inFlight.current = true;
    setFailed(false);
    try {
      const { data, error } = await browserApi.GET("/v1/swipe/deck", {
        params: {
          query: {
            ...query,
            limit: BATCH,
            exclude: state.seen.slice(-MAX_EXCLUDE),
          } as never,
        },
      });
      if (error || !data) throw new Error("deck");
      dispatch({ type: "loaded", cards: data.items, asked: BATCH });
    } catch {
      setFailed(true);
    } finally {
      inFlight.current = false;
    }
  }

  function send(recipeId: string, action: SwipeAction) {
    if (!signedIn) return;
    void browserApi
      .PUT("/v1/swipe/decisions/{recipe_id}", {
        params: { path: { recipe_id: recipeId } },
        body: { action },
      })
      .then(({ error }) => {
        if (error) throw new Error("decide");
      })
      .catch(() => {
        haptic("error");
        toast.error(t("error"));
      });
  }

  function decide(action: SwipeAction) {
    if (!top || leaving) return;
    if (action === "save" && !signedIn) {
      setDrag(null);
      setAsking(true);
      return;
    }
    if (!hintSeen) writeStored(HINT_KEY, "1");
    setLeaving(action);
    haptic(action === "save" ? "success" : "tick");
    setAnnounce(
      t(action === "save" ? "announceSave" : "announceSkip", { title: top.recipe.title }),
    );
    send(top.recipe.id, action);
    void loadMore(state.cards.length - 1);
    window.setTimeout(() => {
      dispatch({ type: "decide", action });
      setLeaving(null);
      setDrag(null);
      setFlippedId(null);
    }, LEAVE_MS);
  }

  function undo() {
    if (!lastDecision || leaving) return;
    dispatch({ type: "undo" });
    setFlippedId(null);
    setAnnounce(t("announceUndo", { title: lastDecision.card.recipe.title }));
    haptic("tick");
    if (signedIn) {
      void browserApi.DELETE("/v1/swipe/decisions/{recipe_id}", {
        params: { path: { recipe_id: lastDecision.card.recipe.id } },
      });
    }
  }

  function open() {
    if (top) router.push(recipePath(top.recipe));
  }

  function flip() {
    if (top) setFlippedId(flipped ? null : top.recipe.id);
  }

  const onKey = useEffectEvent((event: KeyboardEvent) => {
    if (asking || summary || event.altKey || event.ctrlKey || event.metaKey) return;
    const target = event.target instanceof Element ? event.target : null;
    if (target?.closest("input, textarea, select, [contenteditable], [role=dialog]")) return;
    const action = keyAction(event.key);
    if (!action) return;
    // Enter and space already press a focused button or link.
    if ((event.key === "Enter" || event.key === " ") && target?.closest("button, a")) return;
    event.preventDefault();
    if (action === "undo") undo();
    else if (action === "open") open();
    else if (action === "flip") flip();
    else decide(action);
  });
  useEffect(() => {
    const listener = (event: KeyboardEvent) => onKey(event);
    window.addEventListener("keydown", listener);
    return () => window.removeEventListener("keydown", listener);
  }, []);

  function onPointerDown(event: ReactPointerEvent<HTMLDivElement>) {
    if (leaving || event.button !== 0) return;
    if ((event.target as HTMLElement).closest("a, button")) return;
    start.current = { x: event.clientX, y: event.clientY, id: event.pointerId };
    setWidth(event.currentTarget.offsetWidth || 320);
    event.currentTarget.setPointerCapture(event.pointerId);
  }

  function onPointerMove(event: ReactPointerEvent<HTMLDivElement>) {
    const from = start.current;
    if (!from || from.id !== event.pointerId) return;
    setDrag({ x: event.clientX - from.x, y: event.clientY - from.y });
  }

  function onPointerUp(event: ReactPointerEvent<HTMLDivElement>) {
    const from = start.current;
    if (!from || from.id !== event.pointerId) return;
    start.current = null;
    const dx = event.clientX - from.x;
    const dy = event.clientY - from.y;
    const action = dragDecision(dx, event.currentTarget.offsetWidth);
    if (action) decide(action);
    else {
      setDrag(null);
      if (Math.abs(dx) < 6 && Math.abs(dy) < 6) flip();
    }
  }

  function onPointerCancel() {
    start.current = null;
    setDrag(null);
  }

  const dx = leaving ? (leaving === "save" ? 1 : -1) * width * 1.5 : (drag?.x ?? 0);
  const dy = leaving ? (drag?.y ?? 0) : (drag?.y ?? 0) * 0.3;
  const toward = leaving ?? (drag ? (drag.x > 0 ? "save" : "skip") : null);
  const progress = leaving ? 1 : drag ? dragProgress(drag.x, width) : 0;

  const savedList = (
    <section aria-labelledby="swipe-saved" className="flex flex-col gap-3">
      <h2 id="swipe-saved" className="flex items-baseline justify-between gap-2 font-semibold">
        {t("savedNow")}
        <span className="text-sm font-normal text-ink-muted tabular-nums">
          {state.saved.length}
        </span>
      </h2>
      {state.saved.length === 0 ? (
        <p className="text-sm text-ink-muted">{t("savedNowEmpty")}</p>
      ) : (
        <ul className="flex flex-col gap-2">
          {[...state.saved].reverse().map((card) => (
            <li key={card.recipe.id}>
              <SavedRow card={card} />
            </li>
          ))}
        </ul>
      )}
    </section>
  );

  if (summary) {
    return (
      <div className="mx-auto flex w-full max-w-md flex-col gap-5">
        <h2 className="text-xl font-semibold">
          {state.saved.length ? t("savedCount", { count: state.saved.length }) : t("summaryEmpty")}
        </h2>
        {state.saved.length ? (
          <ul className="flex flex-col gap-2">
            {state.saved.map((card) => (
              <li key={card.recipe.id}>
                <SavedRow card={card} cook />
              </li>
            ))}
          </ul>
        ) : (
          <p className="text-ink-muted">{t("summaryEmptyBody")}</p>
        )}
        <div className="flex flex-wrap gap-2">
          <Button onClick={() => setSummary(false)}>{t("keepGoing")}</Button>
          {signedIn && (
            <Link href="/saved" className={buttonVariants({ variant: "outline" })}>
              {t("allSaved")}
            </Link>
          )}
        </div>
      </div>
    );
  }

  return (
    <div className="grid gap-8 lg:grid-cols-[minmax(0,1fr)_17rem] lg:items-start">
      <div className="mx-auto flex w-full max-w-sm flex-col items-center gap-4">
        {!hintSeen && top && (
          <p className="flex w-full items-center justify-between gap-3 rounded-card bg-surface-2 px-4 py-2 text-sm">
            {t("hint")}
            <button
              type="button"
              onClick={() => writeStored(HINT_KEY, "1")}
              className="min-h-11 shrink-0 font-medium text-accent outline-none focus-visible:ring-2 focus-visible:ring-focus"
            >
              {t("hintDismiss")}
            </button>
          </p>
        )}

        <section
          aria-label={t("deck")}
          aria-roledescription={t("deck")}
          className="relative aspect-[3/4] w-full"
        >
          {top ? (
            <>
              {state.cards.slice(1, 3).map((card, i) => (
                <div
                  key={card.recipe.id}
                  aria-hidden
                  className="absolute inset-0 overflow-hidden rounded-card border border-line bg-surface shadow-sm transition-transform duration-(--duration-base) motion-reduce:transition-none"
                  style={{
                    transform: `translateY(${(i + 1) * 10 - progress * 10}px) scale(${1 - (i + 1) * 0.04 + progress * 0.04})`,
                    zIndex: 2 - i,
                  }}
                >
                  <CardFront card={card} />
                </div>
              ))}
              <div
                key={top.recipe.id}
                onPointerDown={onPointerDown}
                onPointerMove={onPointerMove}
                onPointerUp={onPointerUp}
                onPointerCancel={onPointerCancel}
                className={cn(
                  "absolute inset-0 z-10 cursor-grab touch-pan-y overflow-hidden rounded-card border border-line bg-surface shadow-lg select-none active:cursor-grabbing",
                  !drag || leaving
                    ? "transition-transform duration-(--duration-base) ease-out motion-reduce:transition-none"
                    : "",
                )}
                style={{
                  transform: `translate(${dx}px, ${dy}px) rotate(${dx / 18}deg)`,
                  opacity: leaving ? 0 : 1,
                }}
              >
                {flipped ? (
                  <CardBack card={top} dietNames={dietNames} />
                ) : (
                  <CardFront card={top} priority />
                )}
                {toward && progress > 0.05 && (
                  <span
                    aria-hidden
                    className={cn(
                      "absolute top-6 rounded-lg border-2 px-3 py-1 text-lg font-bold",
                      toward === "save"
                        ? "end-6 -rotate-12 border-leaf bg-surface/80 text-leaf"
                        : "start-6 rotate-12 border-ink bg-surface/80 text-ink",
                    )}
                    style={{ opacity: progress }}
                  >
                    {t(toward === "save" ? "stampSave" : "stampSkip")}
                  </span>
                )}
              </div>
            </>
          ) : state.exhausted ? (
            <div className="flex h-full items-center justify-center rounded-card border border-dashed border-line p-4">
              <EmptyState
                art="search"
                title={t("doneTitle")}
                body={t("doneBody")}
                action={
                  filtered ? (
                    <Link href="/swipe" className={buttonVariants({ variant: "outline" })}>
                      {t("clearFilters")}
                    </Link>
                  ) : undefined
                }
              />
            </div>
          ) : failed ? (
            <div className="flex h-full flex-col items-center justify-center gap-3 rounded-card border border-dashed border-line p-4 text-center">
              <p>{t("error")}</p>
              <Button variant="outline" onClick={() => void loadMore(0)}>
                {t("retry")}
              </Button>
            </div>
          ) : (
            <div className="flex h-full items-center justify-center rounded-card bg-surface-2">
              <SteamLoader label={t("loading")} showLabel />
            </div>
          )}
        </section>

        {/* Physical order on purpose: skip sits left and save right, like the drag. */}
        <div dir="ltr" className="flex items-center justify-center gap-4">
          <RoundButton label={t("skip")} onClick={() => decide("skip")} disabled={!top} size="lg">
            <CloseIcon size={28} />
          </RoundButton>
          <RoundButton label={t("undo")} onClick={undo} disabled={!lastDecision}>
            <UndoIcon size={22} />
          </RoundButton>
          <RoundButton label={flipped ? t("flipBack") : t("flip")} onClick={flip} disabled={!top}>
            <FlipIcon size={22} />
          </RoundButton>
          <RoundButton
            label={t("save")}
            onClick={() => decide("save")}
            disabled={!top}
            size="lg"
            accent
          >
            {leaving === "save" ? <HeartFilledIcon size={28} /> : <HeartIcon size={28} />}
          </RoundButton>
        </div>
        {top && (
          <Link
            href={recipePath(top.recipe)}
            className="min-h-11 content-center text-sm font-medium text-accent outline-none hover:text-ink focus-visible:ring-2 focus-visible:ring-focus"
          >
            {t("open")}
          </Link>
        )}

        <dl
          dir="ltr"
          className="hidden flex-wrap justify-center gap-x-4 gap-y-1 text-xs text-ink-muted lg:flex"
          aria-label={t("keys")}
        >
          {(
            [
              ["←", "keySkip"],
              ["→", "keySave"],
              ["↑", "keyOpen"],
              ["Space", "keyFlip"],
              ["Z", "keyUndo"],
            ] as const
          ).map(([key, label]) => (
            <div key={key} className="flex items-center gap-1">
              <dt>
                <kbd className="rounded border border-line px-1.5 py-0.5 font-sans">{key}</kbd>
              </dt>
              <dd dir="rtl">{t(label)}</dd>
            </div>
          ))}
        </dl>
        <p className="sr-only" aria-live="polite">
          {announce}
        </p>
      </div>

      <aside className="flex flex-col gap-4 lg:sticky lg:top-24">
        {savedList}
        {state.history.length > 0 && (
          <Button variant="outline" onClick={() => setSummary(true)}>
            {t("finish")}
          </Button>
        )}
      </aside>

      {asking && (
        <Dialog title={t("signInTitle")} onClose={() => setAsking(false)}>
          <p className="text-ink-muted">{t("signInBody")}</p>
          <div className="flex flex-wrap gap-2">
            <Button onClick={signIn}>{t("signIn")}</Button>
            <Button variant="ghost" onClick={() => setAsking(false)}>
              {t("notNow")}
            </Button>
          </div>
        </Dialog>
      )}
    </div>
  );
}

function RoundButton({
  label,
  onClick,
  disabled,
  size = "md",
  accent = false,
  children,
}: {
  label: string;
  onClick: () => void;
  disabled?: boolean;
  size?: "md" | "lg";
  accent?: boolean;
  children: React.ReactNode;
}) {
  return (
    <button
      type="button"
      aria-label={label}
      title={label}
      onClick={onClick}
      disabled={disabled}
      className={cn(
        "flex items-center justify-center rounded-full border shadow-sm transition-transform duration-(--duration-fast) outline-none focus-visible:ring-2 focus-visible:ring-focus active:scale-95 disabled:opacity-40 motion-reduce:transition-none",
        size === "lg" ? "size-16" : "size-12",
        accent
          ? "border-transparent bg-accent text-accent-ink"
          : "border-line bg-surface text-ink hover:bg-secondary",
      )}
    >
      {children}
    </button>
  );
}

function CardFront({ card, priority = false }: { card: SwipeCard; priority?: boolean }) {
  const t = useTranslations();
  const duration = useDuration();
  const { recipe, category } = card;
  return (
    <div className="relative h-full w-full">
      {recipe.cover?.url ? (
        <Image
          src={imageSrc(recipe.cover, "md")!}
          alt=""
          fill
          priority={priority}
          draggable={false}
          sizes="(min-width: 640px) 24rem, 100vw"
          className="pointer-events-none object-cover"
        />
      ) : (
        <div
          className="hue-tile flex h-full items-center justify-center"
          style={hueStyle(category ?? "")}
        >
          {category && hasTaxonomyIcon(category) ? (
            <TaxonomyIcon name={category} className="size-28" />
          ) : (
            <SoupIcon size={96} stroke={1} />
          )}
        </div>
      )}
      <div className="absolute inset-x-0 bottom-0 flex flex-col gap-1 bg-gradient-to-t from-black/80 via-black/50 to-transparent p-5 pt-16 text-white">
        <h3 className="line-clamp-2 text-2xl leading-tight font-semibold" dir="auto">
          {recipe.title}
        </h3>
        <p className="text-sm opacity-90">{t("swipe.by", { name: recipe.author.display_name })}</p>
        <p className="flex flex-wrap items-center gap-x-3 text-sm opacity-90 tabular-nums">
          {recipe.total_minutes ? (
            <span className="inline-flex items-center gap-1">
              <ClockIcon size={16} /> {duration.minutes(recipe.total_minutes)}
            </span>
          ) : null}
          {recipe.difficulty && <span>{t(`recipe.difficulty.${recipe.difficulty}`)}</span>}
          <span>{t("swipe.ingredientCount", { count: card.ingredient_count })}</span>
        </p>
      </div>
    </div>
  );
}

function CardBack({ card, dietNames }: { card: SwipeCard; dietNames: Record<string, string> }) {
  const t = useTranslations("swipe");
  const more = card.ingredient_count - card.ingredients.length;
  return (
    <div className="flex h-full flex-col gap-4 overflow-y-auto p-5">
      <h3 className="text-xl font-semibold" dir="auto">
        {card.recipe.title}
      </h3>
      <div>
        <h4 className="mb-2 font-medium">{t("ingredients")}</h4>
        <ul className="flex flex-col gap-1 text-sm" dir="auto">
          {card.ingredients.map((line, i) => (
            <li key={i} className="border-b border-line pb-1 last:border-0">
              {line}
            </li>
          ))}
        </ul>
        {more > 0 && (
          <p className="mt-1 text-sm text-ink-muted">{t("moreIngredients", { count: more })}</p>
        )}
      </div>
      <p className="text-sm text-ink-muted">{t("steps", { count: card.step_count })}</p>
      {card.dietary_flags.length > 0 && (
        <ul className="flex flex-wrap gap-2">
          {card.dietary_flags.map((flag) => (
            <li
              key={flag}
              className="inline-flex items-center gap-1.5 rounded-full border border-line px-3 py-1 text-sm"
            >
              {hasTaxonomyIcon(flag) && <TaxonomyIcon name={flag} className="size-4" />}
              {dietNames[flag] ?? flag}
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}

function SavedRow({ card, cook = false }: { card: SwipeCard; cook?: boolean }) {
  const t = useTranslations("swipe");
  const { recipe } = card;
  const thumb = imageSrc(recipe.cover, "thumb");
  return (
    <div className="flex items-center gap-3">
      <div
        className="hue-tile relative size-12 shrink-0 overflow-hidden rounded-lg"
        style={hueStyle(card.category ?? "")}
      >
        {thumb && <Image src={thumb} alt="" fill sizes="48px" className="object-cover" />}
      </div>
      <Link
        href={recipePath(recipe)}
        className="line-clamp-2 min-h-11 flex-1 content-center text-sm font-medium outline-none hover:text-accent focus-visible:ring-2 focus-visible:ring-focus"
        dir="auto"
      >
        {recipe.title}
      </Link>
      {cook && (
        <Link
          href={`${recipePath(recipe)}/cook`}
          className={buttonVariants({ variant: "secondary", size: "sm" })}
        >
          {t("cookNow")}
        </Link>
      )}
    </div>
  );
}
