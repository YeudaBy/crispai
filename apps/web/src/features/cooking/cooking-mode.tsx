"use client";

import type { IngredientLine, RecipeDocument } from "@crispai/api-client";
import { useRouter } from "next/navigation";
import { useTranslations } from "next-intl";
import { type PointerEvent, useCallback, useEffect, useMemo, useRef, useState } from "react";

import { useConfirm } from "@/components/confirm";
import { IngredientPicture } from "@/components/ingredient-picture";
import { checksKey, timersKey } from "@/features/recipe/recipe-body";
import { cleanNumber } from "@/features/recipe/format";
import { StepMedia } from "@/features/recipe/step-media";
import { TimerTray } from "@/features/timers/timer-tray";
import { useTimers } from "@/features/timers/use-timers";
import { primeAudio } from "@/features/timers/alarm";
import { textDirection } from "@/lib/direction";
import { useDuration } from "@/lib/use-duration";
import { useStoredJson, writeStored } from "@/lib/local-store";
import { useStoredSet } from "@/lib/use-stored-set";

import { keyAction, swipeAction, tapAction, type NavAction } from "./input";
import { DEFAULT_PREFS, parsePrefs, pinchFont, PREFS_KEY, stepFont, type CookTheme } from "./prefs";
import { clampStep, FRESH, parseSession, sessionKey, shouldOfferResume } from "./session";
import { cookingSteps } from "./steps";
import { useFullscreen } from "./use-fullscreen";
import { useWakeLock, useWakeLockSupported } from "./use-wake-lock";
import {
  ClockIcon,
  CloseIcon,
  ExitFullscreenIcon,
  FullscreenIcon,
  MenuIcon,
  SettingsIcon,
  TemperatureIcon,
  TextLargerIcon,
  TextSmallerIcon,
} from "@/components/icons";

const DEBOUNCE_MS = 300;
// Taps here never turn the page. A step's photo or video counts, so its controls work.
const INTERACTIVE =
  "button, a, input, label, select, textarea, video, [role='dialog'], [data-step-media]";

export function CookingMode({ recipe, backHref }: { recipe: RecipeDocument; backHref: string }) {
  const t = useTranslations("cook");
  const tr = useTranslations("recipe");
  const tu = useTranslations("ui");
  const duration = useDuration();
  const confirm = useConfirm();
  const router = useRouter();
  // The chrome follows the (Hebrew) UI; the step content, and therefore "forward" for taps,
  // swipes, arrow keys and the Next button, follows the recipe's own language.
  const dir = textDirection(recipe.language);
  const steps = useMemo(() => cookingSteps(recipe), [recipe]);
  const total = steps.length;

  const session = useStoredJson(sessionKey(recipe.id), parseSession, FRESH);
  const step = clampStep(session.step, total);
  const [resumeDecided, setResumeDecided] = useState(false);
  const [openedAt] = useState(() => Date.now());
  const offerResume = !resumeDecided && shouldOfferResume(session, total, openedAt);

  const prefs = useStoredJson(PREFS_KEY, parsePrefs, DEFAULT_PREFS);
  const setPrefs = (patch: Partial<typeof prefs>) =>
    writeStored(PREFS_KEY, JSON.stringify({ ...prefs, ...patch }));

  const checks = useStoredSet(checksKey(recipe.id));
  const timers = useTimers(timersKey(recipe.id), (label) => t("timerDone", { label }));
  const fullscreen = useFullscreen();
  const wakeLockSupported = useWakeLockSupported();
  const [hintDismissed, setHintDismissed] = useState(false);
  const [panel, setPanel] = useState<"none" | "overview" | "settings">("none");
  useWakeLock(true);

  const lastNav = useRef(0);
  const goTo = useCallback(
    (target: number) => {
      setResumeDecided(true);
      writeStored(
        sessionKey(recipe.id),
        JSON.stringify({ step: clampStep(target, total), updatedAt: Date.now() }),
      );
    },
    [recipe.id, total],
  );
  const navigate = useCallback(
    (action: NavAction, { gesture = false } = {}) => {
      if (!action) return;
      if (gesture) {
        // Taps and swipes on the reading area are easy to trigger by accident (a floury
        // knuckle, a double tap): ignore repeats within 300 ms. Buttons and keys are deliberate.
        const at = Date.now();
        if (at - lastNav.current < DEBOUNCE_MS) return;
        lastNav.current = at;
      }
      goTo(step + (action === "next" ? 1 : -1));
    },
    [goTo, step],
  );

  useEffect(() => {
    const onKey = (event: KeyboardEvent) => {
      if (event.defaultPrevented || event.altKey || event.ctrlKey || event.metaKey) return;
      // The target is not always an element (e.g. the document when nothing has focus).
      const target = event.target instanceof Element ? event.target : null;
      // A focused video keeps its own keys (space plays, arrows seek).
      if (target?.closest("input, textarea, select, video")) return;
      // Enter/Space on a focused button must activate the button, not turn the page.
      if ((event.key === " " || event.key === "Enter") && target?.closest("button, a")) return;
      if (event.key === "Escape") {
        setPanel("none");
        return;
      }
      if (panel !== "none") return;
      const action = keyAction(event.key, dir);
      if (action) {
        event.preventDefault();
        navigate(action);
      }
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [dir, navigate, panel]);

  // Two fingers on the reading area pinch the text bigger or smaller. While they move, the size
  // lives here; it is saved when they lift. A pinch never turns the page.
  const [liveFont, setLiveFont] = useState<number | null>(null);
  const fontSize = liveFont ?? prefs.fontSize;
  const fingers = useRef(new Map<number, { x: number; y: number }>());
  const pinch = useRef<{ spread: number; size: number } | null>(null);
  const pinched = useRef(false);
  const spread = () => {
    const [a, b] = [...fingers.current.values()];
    return a && b ? Math.hypot(a.x - b.x, a.y - b.y) : 0;
  };

  const pointerStart = useRef<{ x: number; y: number } | null>(null);
  const onPointerDown = (e: PointerEvent) => {
    if (fingers.current.size === 0) pinched.current = false;
    fingers.current.set(e.pointerId, { x: e.clientX, y: e.clientY });
    if (fingers.current.size === 2) {
      pinch.current = { spread: spread(), size: fontSize };
      pinched.current = true;
      pointerStart.current = null;
      return;
    }
    pointerStart.current = { x: e.clientX, y: e.clientY };
  };
  const onPointerMove = (e: PointerEvent) => {
    if (!fingers.current.has(e.pointerId)) return;
    fingers.current.set(e.pointerId, { x: e.clientX, y: e.clientY });
    const start = pinch.current;
    if (start && fingers.current.size >= 2) {
      setLiveFont(pinchFont(start.size, start.spread, spread()));
    }
  };
  const endPinch = (e: PointerEvent) => {
    fingers.current.delete(e.pointerId);
    if (pinch.current && fingers.current.size < 2) {
      if (liveFont !== null && liveFont !== prefs.fontSize) setPrefs({ fontSize: liveFont });
      setLiveFont(null);
      pinch.current = null;
    }
  };
  const onPointerUp = (e: PointerEvent<HTMLElement>) => {
    endPinch(e);
    if (pinched.current) return;
    const start = pointerStart.current;
    pointerStart.current = null;
    if (!start || panel !== "none" || offerResume) return;
    if (e.target instanceof Element && e.target.closest(INTERACTIVE)) return;
    const dx = e.clientX - start.x;
    const dy = e.clientY - start.y;
    const swipe = swipeAction(dx, dy, dir);
    if (swipe) return navigate(swipe, { gesture: true });
    if (Math.abs(dx) < 10 && Math.abs(dy) < 10) {
      const box = e.currentTarget.getBoundingClientRect();
      navigate(tapAction(e.clientX - box.left, box.width, dir), { gesture: true });
    }
  };

  const exit = async () => {
    if (
      timers.anyActive &&
      !(await confirm({ title: t("exitConfirm"), confirmLabel: tu("confirm") }))
    )
      return;
    void fullscreen.exit();
    router.push(backHref);
  };

  const begin = () => {
    primeAudio(); // this tap is the user gesture browsers require for audio and fullscreen
    void fullscreen.enter();
    goTo(0);
  };

  const current = step >= 0 && step < total ? steps[step] : undefined;
  const themeAttr: Exclude<CookTheme, "auto"> | undefined =
    prefs.theme === "auto" ? undefined : prefs.theme;
  const big = "min-h-16 min-w-16 rounded-2xl px-6 text-xl font-medium";
  const icon =
    "inline-flex min-h-14 min-w-14 items-center justify-center rounded-full border border-line bg-surface text-lg font-medium hover:bg-surface-2";

  const ingredientList = (items: IngredientLine[]) => (
    <ul className="flex flex-col gap-1">
      {items.map((item) => (
        <li key={item.id}>
          <label className="flex min-h-16 cursor-pointer items-center gap-4 rounded-xl px-3 hover:bg-surface-2">
            <input
              type="checkbox"
              className="size-7 shrink-0"
              checked={checks.values.has(item.id)}
              onChange={() => checks.toggle(item.id)}
            />
            {item.ingredient && (
              <IngredientPicture src={item.ingredient.image_url} className="size-11" />
            )}
            <span
              className={checks.values.has(item.id) ? "text-ink-muted line-through" : ""}
              style={{ fontSize: Math.round(fontSize * 0.8) }}
            >
              <bdi>{item.display}</bdi>
              {item.optional && <span className="text-ink-muted"> ({tr("optional")})</span>}
            </span>
          </label>
        </li>
      ))}
    </ul>
  );

  return (
    <div data-cook-theme={themeAttr} className="flex min-h-dvh flex-col bg-bg text-ink select-none">
      {/* ── Top bar ── */}
      <header className="flex items-center gap-2 border-b border-line px-3 py-2">
        <button type="button" onClick={() => void exit()} className={icon} aria-label={t("exit")}>
          <CloseIcon size={24} />
        </button>
        <div className="min-w-0 flex-1 px-2">
          <h1 className="truncate text-lg font-medium" dir="auto" lang={recipe.language}>
            {recipe.title}
          </h1>
          {current && (
            <p className="text-sm text-ink-muted" aria-live="polite">
              {t("progress", { current: current.number, total })}
            </p>
          )}
        </div>
        <button
          type="button"
          className={icon}
          onClick={() => setPanel("overview")}
          aria-label={t("overview")}
          aria-expanded={panel === "overview"}
        >
          <MenuIcon size={24} />
        </button>
        <button
          type="button"
          className={icon}
          onClick={() => setPanel(panel === "settings" ? "none" : "settings")}
          aria-label={t("settings")}
          aria-expanded={panel === "settings"}
        >
          <SettingsIcon size={24} />
        </button>
        {fullscreen.supported && (
          <button
            type="button"
            className={icon}
            onClick={() => void (fullscreen.active ? fullscreen.exit() : fullscreen.enter())}
            aria-label={fullscreen.active ? t("exitFullscreen") : t("fullscreen")}
          >
            {fullscreen.active ? <ExitFullscreenIcon size={24} /> : <FullscreenIcon size={24} />}
          </button>
        )}
      </header>

      {/* progress bar */}
      <div className="h-1.5 bg-surface-2" aria-hidden>
        <div
          className="h-full bg-accent transition-[width]"
          style={{ width: `${total ? (Math.max(step, 0) / total) * 100 : 0}%` }}
        />
      </div>

      {!wakeLockSupported && !hintDismissed && (
        <div role="status" className="flex items-center gap-3 bg-accent-soft px-4 py-2 text-sm">
          <span className="flex-1">{t("wakeLockOff")}</span>
          <button
            type="button"
            className="min-h-11 rounded-full px-3 font-medium text-accent hover:bg-secondary hover:text-ink"
            onClick={() => setHintDismissed(true)}
          >
            {t("dismiss")}
          </button>
        </div>
      )}

      {panel === "settings" && (
        <div className="flex flex-wrap items-center gap-4 border-b border-line bg-surface px-4 py-3">
          <div role="group" aria-label={t("fontSize")} className="flex items-center gap-2">
            <button
              type="button"
              className={icon}
              onClick={() => setPrefs({ fontSize: stepFont(fontSize, -1) })}
              aria-label={t("smaller")}
            >
              <TextSmallerIcon size={24} />
            </button>
            <span className="w-12 text-center tabular-nums">{fontSize}</span>
            <button
              type="button"
              className={icon}
              onClick={() => setPrefs({ fontSize: stepFont(fontSize, 1) })}
              aria-label={t("larger")}
            >
              <TextLargerIcon size={24} />
            </button>
          </div>
          <div role="group" aria-label={t("theme")} className="flex flex-wrap gap-2">
            {(
              [
                ["light", t("themeLight")],
                ["dark", t("themeDark")],
                ["contrast", t("themeContrast")],
              ] as const
            ).map(([value, label]) => (
              <button
                key={value}
                type="button"
                aria-pressed={prefs.theme === value}
                onClick={() => setPrefs({ theme: prefs.theme === value ? "auto" : value })}
                className={`min-h-14 rounded-full px-5 font-medium ${
                  prefs.theme === value ? "bg-accent text-accent-ink" : "border border-line"
                }`}
              >
                {label}
              </button>
            ))}
          </div>
        </div>
      )}

      {/* ── Main reading area: outer thirds are tap zones ── */}
      <main
        id="content"
        dir={dir}
        lang={recipe.language}
        className="relative flex flex-1 touch-pan-y flex-col overflow-y-auto px-5 py-6 sm:px-10"
        onPointerDown={onPointerDown}
        onPointerMove={onPointerMove}
        onPointerUp={onPointerUp}
        onPointerCancel={endPinch}
      >
        {offerResume ? (
          <section
            role="dialog"
            aria-labelledby="resume-title"
            className="m-auto flex max-w-md flex-col items-center gap-6 text-center"
          >
            <h2 id="resume-title" className="text-3xl font-medium">
              {t("resumeTitle")}
            </h2>
            <p className="text-xl">{t("resumeBody", { step: session.step + 1 })}</p>
            <div className="flex flex-wrap justify-center gap-3">
              <button
                type="button"
                className={`${big} bg-accent text-accent-ink`}
                onClick={() => {
                  primeAudio();
                  setResumeDecided(true);
                }}
              >
                {t("resume")}
              </button>
              <button
                type="button"
                className={`${big} border border-line`}
                onClick={() => goTo(-1)}
              >
                {t("restart")}
              </button>
            </div>
          </section>
        ) : step < 0 ? (
          <section className="mx-auto flex w-full max-w-3xl flex-col gap-6">
            <div>
              <h2 className="text-3xl font-medium">{t("miseEnPlace")}</h2>
              <p className="mt-1 text-ink-muted">{t("miseHint")}</p>
            </div>
            {recipe.ingredient_sections.map((section) => (
              <div key={section.id}>
                {section.title && <h3 className="mb-2 text-xl font-medium">{section.title}</h3>}
                {ingredientList(section.items)}
              </div>
            ))}
            {recipe.equipment.length > 0 && (
              <div>
                <h3 className="mb-2 text-xl font-medium">{tr("equipment")}</h3>
                <ul className="list-disc ps-6 text-lg">
                  {recipe.equipment.map((e) => (
                    <li key={e.name}>{e.name}</li>
                  ))}
                </ul>
              </div>
            )}
            <button
              type="button"
              onClick={begin}
              className={`${big} self-center bg-accent text-accent-ink`}
            >
              {t("start")}
            </button>
          </section>
        ) : current ? (
          <section
            className="mx-auto flex w-full max-w-5xl flex-1 flex-col gap-8 lg:flex-row"
            aria-live="polite"
          >
            <div className="flex flex-col gap-5 lg:flex-[3]">
              {current.sectionTitle && (
                <p className="text-lg font-medium uppercase tracking-wide text-accent">
                  {current.sectionTitle}
                </p>
              )}
              <p className="max-w-[60ch] text-pretty leading-snug font-medium" style={{ fontSize }}>
                {current.text}
              </p>
              {current.media && (
                <StepMedia
                  key={current.id}
                  media={current.media}
                  stepName={tr("stepNumber", { n: current.number })}
                  className="max-w-2xl"
                />
              )}
              {current.temperatureC && current.temperatureF && (
                <p className="inline-flex items-center gap-2 text-xl font-medium text-ink-muted">
                  <TemperatureIcon size={24} />
                  {t("temperature", {
                    c: cleanNumber(current.temperatureC),
                    f: cleanNumber(current.temperatureF),
                  })}
                </p>
              )}
              {current.time && (
                <p className="inline-flex items-center gap-2 text-xl font-medium text-ink-muted">
                  <ClockIcon size={24} />
                  {t("stepTime", {
                    kind: t(`timeKind_${current.time.kind}`),
                    time: duration.minutes(current.time.minutes),
                  })}
                </p>
              )}
              {current.timers.length > 0 && (
                <div className="flex flex-wrap gap-3">
                  {current.timers.map((timer) => {
                    const label = duration.seconds(timer.duration_seconds);
                    const running = timers.timers.some(
                      (x) => x.sourceId === timer.id && !x.dismissed,
                    );
                    return (
                      <button
                        key={timer.id}
                        type="button"
                        disabled={running}
                        onClick={() =>
                          timers.start({
                            sourceId: timer.id,
                            label:
                              timer.label ??
                              `${tr("stepNumber", { n: current.number })} · ${label}`,
                            durationMs: timer.duration_seconds * 1000,
                          })
                        }
                        aria-label={tr("startTimer", { duration: label })}
                        className="inline-flex min-h-16 items-center gap-3 rounded-2xl border-2 border-fresh px-6 text-xl font-medium text-fresh hover:bg-fresh-soft disabled:opacity-50"
                      >
                        <ClockIcon size={24} />
                        {timer.label ? `${timer.label} · ` : ""}
                        {label}
                      </button>
                    );
                  })}
                </div>
              )}
            </div>
            {current.ingredients.length > 0 && (
              <aside className="lg:flex-[2]" aria-labelledby="you-need">
                <h2 id="you-need" className="mb-2 text-xl font-medium">
                  {t("youNeed")}
                </h2>
                {ingredientList(current.ingredients)}
              </aside>
            )}
          </section>
        ) : (
          <section className="m-auto flex max-w-md flex-col items-center gap-6 text-center">
            <h2 className="text-4xl font-semibold">{t("done")}</h2>
            <p className="text-xl text-ink-muted">{t("doneBody")}</p>
            <button
              type="button"
              onClick={() => void exit()}
              className={`${big} bg-accent text-accent-ink`}
            >
              {t("backToRecipe")}
            </button>
          </section>
        )}
      </main>

      {/* ── Bottom: timers + large prev/next ── */}
      <footer className="flex flex-col gap-3 border-t border-line bg-surface px-3 py-3">
        <TimerTray timers={timers} large />
        {step >= 0 && !offerResume && (
          <nav
            dir={dir}
            className="flex gap-3"
            aria-label={t("progress", { current: Math.min(step + 1, total), total })}
          >
            <button
              type="button"
              onClick={() => navigate("prev")}
              className={`${big} flex-1 border border-line`}
            >
              {t("previous")}
            </button>
            {step < total && (
              <button
                type="button"
                onClick={() => navigate("next")}
                className={`${big} flex-[2] bg-accent text-accent-ink`}
              >
                {t("next")}
              </button>
            )}
          </nav>
        )}
      </footer>

      {panel === "overview" && (
        <div
          role="dialog"
          aria-modal="true"
          aria-labelledby="overview-title"
          className="fixed inset-0 z-20 flex flex-col bg-bg"
        >
          <div className="flex items-center justify-between border-b border-line px-4 py-3">
            <h2 id="overview-title" className="text-xl font-medium">
              {t("overview")}
            </h2>
            <button
              type="button"
              className={icon}
              onClick={() => setPanel("none")}
              aria-label={t("closeOverview")}
              autoFocus
            >
              <CloseIcon size={24} />
            </button>
          </div>
          <ol className="flex-1 overflow-y-auto p-4">
            {steps.map((s, i) => (
              <li key={s.id}>
                <button
                  type="button"
                  aria-current={i === step ? "step" : undefined}
                  onClick={() => {
                    goTo(i);
                    setPanel("none");
                  }}
                  className={`flex w-full gap-4 rounded-xl p-4 text-start text-lg hover:bg-surface-2 ${i === step ? "bg-accent-soft font-medium" : ""}`}
                >
                  <span className="font-medium text-accent">{s.number}</span>
                  <span className="line-clamp-2">{s.text}</span>
                </button>
              </li>
            ))}
          </ol>
        </div>
      )}
    </div>
  );
}
