"use client";

import { unwrap } from "@crispai/api-client";
import { useState } from "react";
import { useTranslations } from "next-intl";

import { browserApi } from "@/lib/api/browser";

import { CookedComposer } from "./cooked-composer";
import { useSignIn } from "./use-sign-in";
import { StarFilledIcon, StarIcon } from "@/components/icons";

/** Average rating plus the viewer's own 1–5 stars (radio group). */
export function StarRating({
  recipeId,
  initial,
  avg,
  count,
  signedIn,
  canRate,
  centered = false,
  onRated,
}: {
  recipeId: string;
  initial: number | null;
  avg: string | null;
  count: number;
  signedIn: boolean;
  canRate: boolean;
  /** Stars in the middle with the average under them, as in the card at the end of a recipe. */
  centered?: boolean;
  /** Called with the viewer's stars after they're saved (null once removed). */
  onRated?: (stars: number | null) => void;
}) {
  const t = useTranslations("social");
  const signIn = useSignIn();
  const [mine, setMine] = useState(initial);
  const [summary, setSummary] = useState({ avg, count });
  const [busy, setBusy] = useState(false);

  async function rate(stars: number | null) {
    if (!signedIn) return signIn();
    setBusy(true);
    try {
      const path = { params: { path: { recipe_id: recipeId } } };
      const state = unwrap(
        stars === null
          ? await browserApi.DELETE("/v1/recipes/{recipe_id}/rating", path)
          : await browserApi.PUT("/v1/recipes/{recipe_id}/rating", { ...path, body: { stars } }),
      );
      setMine(state.rating ?? null);
      onRated?.(state.rating ?? null);
      setSummary({ avg: state.rating_avg ?? null, count: state.rating_count });
    } finally {
      setBusy(false);
    }
  }

  return (
    <div
      className={
        centered ? "flex flex-col-reverse items-center gap-1" : "flex flex-wrap items-center gap-3"
      }
    >
      <span className={centered ? "text-sm text-ink-muted" : "text-ink-muted"}>
        {summary.avg
          ? t("ratingSummary", { avg: Number(summary.avg).toFixed(1), count: summary.count })
          : t("noRatings")}
      </span>
      {canRate && (
        <fieldset
          className={
            centered
              ? "flex flex-wrap items-center justify-center gap-1"
              : "flex items-center gap-1"
          }
          disabled={busy}
        >
          <legend className="sr-only">{t("yourRating")}</legend>
          {[1, 2, 3, 4, 5].map((n) => (
            <label
              key={n}
              className="flex size-11 cursor-pointer items-center justify-center rounded-full text-2xl hover:bg-surface-2 has-[:focus-visible]:ring-2 has-[:focus-visible]:ring-focus"
            >
              <input
                type="radio"
                name={`rating-${recipeId}`}
                value={n}
                checked={mine === n}
                onChange={() => rate(n)}
                className="sr-only"
              />
              {mine !== null && n <= mine ? (
                <StarFilledIcon size={26} className="text-accent" />
              ) : (
                <StarIcon size={26} className="text-ink-muted" />
              )}
              <span className="sr-only">{t("ratingLabel", { count: n })}</span>
            </label>
          ))}
          {mine !== null && (
            <button
              type="button"
              onClick={() => rate(null)}
              className="min-h-11 rounded-full px-3 text-sm font-medium text-ink-muted hover:bg-secondary hover:text-ink"
            >
              {t("removeRating")}
            </button>
          )}
        </fieldset>
      )}
    </div>
  );
}

/**
 * The end of a published recipe: "made it? how did it turn out?" and the stars to rate it. The
 * rating chip by the author links here.
 */
export function RateCard(props: {
  recipeId: string;
  initial: number | null;
  avg: string | null;
  count: number;
  signedIn: boolean;
}) {
  const t = useTranslations("social");
  const [stars, setStars] = useState(props.initial);
  return (
    <section
      id="rate"
      aria-labelledby="rate-title"
      className="mt-10 flex scroll-mt-24 flex-col gap-4 rounded-[1.25rem] bg-surface-2 px-3 pt-5 pb-4 text-center sm:px-6 print:hidden"
      dir="rtl"
      lang="he"
    >
      <h2 id="rate-title" className="text-lg font-semibold">
        {t("rateTitle")}
      </h2>
      <StarRating {...props} canRate centered onRated={setStars} />
      <CookedComposer recipeId={props.recipeId} stars={stars} signedIn={props.signedIn} />
    </section>
  );
}
