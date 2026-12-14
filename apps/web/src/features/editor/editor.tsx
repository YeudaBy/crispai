"use client";

import { ApiError, type RecipeDocument, type Schemas, unwrap } from "@crispai/api-client";
import Image from "next/image";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { type ReactNode, useEffect, useEffectEvent, useRef, useState } from "react";
import { useTranslations } from "next-intl";

import { ChipSelect } from "@/components/chip-select";
import { ImageCropper } from "@/components/image-cropper";
import { MinutesSlider } from "@/components/minutes-slider";
import { ClockIcon } from "@/components/icons";
import { recipePath } from "@/features/recipe/params";
import { ServingsControl } from "@/features/recipe/servings-control";
import { Dialog } from "@/features/social/dialog";
import { useConfirm } from "@/components/confirm";
import { browserApi } from "@/lib/api/browser";
import { useDuration } from "@/lib/use-duration";
import { ACCEPTED_IMAGES, uploadImage } from "@/lib/upload";

import { IngredientLink } from "./ingredient-link";
import { LineList } from "./line-list";
import type { Line } from "./lines";
import {
  buildRecipeIn,
  type EditorForm,
  renameStepTime,
  rollUpStepTimes,
  stepKey,
  stepTimeTotals,
  stepsNeedingTimers,
  timerMinutes,
  toForm,
  withStepMedia,
  withStepTime,
} from "./model";
import { StepMediaControl } from "./step-media";
import { StepTimeControl } from "./step-time";
import { Input } from "@/components/ui/input";
import { NativeSelect } from "@/components/ui/native-select";
import { Textarea } from "@/components/ui/textarea";

type Taxonomy = {
  categories: Schemas["CategoryOut"][];
  cuisines: Schemas["CuisineOut"][];
  diets: Schemas["DietaryFlagOut"][];
};
type SaveState = "saved" | "dirty" | "saving" | "error";

const AUTOSAVE_MS = 2500;
const label = "flex flex-col gap-1 font-medium";
const button =
  "inline-flex min-h-11 items-center justify-center gap-2 rounded-card px-5 font-medium disabled:opacity-60";

export function RecipeEditor({
  initial,
  taxonomy,
  emailVerified,
}: {
  initial: RecipeDocument;
  taxonomy: Taxonomy;
  emailVerified: boolean;
}) {
  const t = useTranslations("editor");
  const td = useTranslations("search");
  const tu = useTranslations("ui");
  const duration = useDuration();
  const confirm = useConfirm();
  const router = useRouter();
  const [form, setForm] = useState<EditorForm>(() => toForm(initial));
  const [doc, setDoc] = useState(initial);
  const [state, setState] = useState<SaveState>("saved");
  const [errors, setErrors] = useState<string[]>([]);
  const [conflict, setConflict] = useState<number | null>(null);
  const [publishing, setPublishing] = useState(false);
  const [notice, setNotice] = useState<string | null>(null);
  // A picked cover photo, open in the cropper until it is saved or dropped.
  const [cropping, setCropping] = useState<string | null>(null);
  const [upload, setUpload] = useState<string | null>(null);
  // The latest form and document, for saves that start after more typing.
  const latest = useRef({ form, doc });
  useEffect(() => {
    latest.current.form = form;
  }, [form]);
  const saving = useRef<Promise<RecipeDocument | null> | null>(null);
  const edits = useRef(0);

  function update<K extends keyof EditorForm>(key: K, value: EditorForm[K]) {
    change((f) => ({ ...f, [key]: value }));
  }

  function change(edit: (form: EditorForm) => EditorForm) {
    edits.current += 1;
    setForm(edit);
    setState("dirty");
  }

  // A step row edited in place reports its old and new text just before the new steps text, so
  // its time can move with it in the same change.
  const renamed = useRef<{ from: string; to: string } | null>(null);
  function changeSteps(steps: string) {
    const rename = renamed.current;
    renamed.current = null;
    change((f) => {
      const moved = rename ? renameStepTime(f, rename.from, rename.to) : f;
      return rollUpStepTimes(f, { ...moved, steps });
    });
  }
  const stepTimesSet = Object.values(stepTimeTotals(form.steps, form.stepTimes)).some(Boolean);

  async function buildBody(current: EditorForm, previous: RecipeDocument) {
    const parsed = current.ingredients.trim()
      ? unwrap(
          await browserApi.POST("/v1/parse/ingredients", {
            body: { text: current.ingredients.slice(0, 20_000) },
          }),
        )
      : [];
    const detected = new Map<string, Schemas["DetectedTimer"][]>();
    for (const text of stepsNeedingTimers(current, previous).slice(0, 60)) {
      detected.set(text, unwrap(await browserApi.POST("/v1/parse/timers", { body: { text } })));
    }
    return buildRecipeIn({ form: current, previous, parsed, detected });
  }

  /** Save the current form. Concurrent calls share one request; returns the saved doc. */
  async function save(force = false): Promise<RecipeDocument | null> {
    if (saving.current) await saving.current;
    const run = (async () => {
      const startEdits = edits.current;
      const { form: current, doc: previous } = latest.current;
      setState("saving");
      setErrors([]);
      try {
        const body = await buildBody(current, previous);
        const version = force && conflict !== null ? conflict : previous.version;
        const saved = unwrap(
          await browserApi.PUT("/v1/recipes/{recipe_id}", {
            params: { path: { recipe_id: previous.id } },
            headers: { "If-Match": `"${version}"` },
            body,
          }),
        );
        setDoc(saved);
        latest.current.doc = saved;
        setConflict(null);
        setState(edits.current === startEdits ? "saved" : "dirty");
        return saved;
      } catch (error) {
        if (error instanceof ApiError && error.status === 412) {
          const current = (error.problem as { current_version?: number } | undefined)
            ?.current_version;
          setConflict(typeof current === "number" ? current : previous.version + 1);
        } else if (error instanceof ApiError && error.status === 422) {
          setErrors(
            (error.problem?.errors ?? []).map((e) => `${e.loc.slice(1).join(" › ")}: ${e.message}`),
          );
        }
        setState("error");
        return null;
      }
    })();
    saving.current = run;
    try {
      return await run;
    } finally {
      if (saving.current === run) saving.current = null;
    }
  }

  const autosave = useEffectEvent(() => {
    if (conflict === null) void save();
  });
  useEffect(() => {
    if (state !== "dirty") return;
    const timer = window.setTimeout(autosave, AUTOSAVE_MS);
    return () => window.clearTimeout(timer);
  }, [state, form]);

  // Warn before leaving with unsaved changes.
  useEffect(() => {
    if (state === "saved") return;
    const warn = (event: BeforeUnloadEvent) => event.preventDefault();
    window.addEventListener("beforeunload", warn);
    return () => window.removeEventListener("beforeunload", warn);
  }, [state]);

  async function publish() {
    setNotice(null);
    setPublishing(true);
    try {
      const saved = state === "saved" ? latest.current.doc : await save();
      if (!saved) return;
      const published = unwrap(
        await browserApi.POST("/v1/recipes/{recipe_id}/publish", {
          params: { path: { recipe_id: saved.id } },
          headers: { "If-Match": `"${saved.version}"` },
        }),
      );
      setDoc(published);
      latest.current.doc = published;
      router.push(recipePath(published));
      router.refresh();
    } catch (error) {
      if (error instanceof ApiError && error.code === "email_not_verified") {
        setNotice(t("verifyToPublish"));
      } else if (error instanceof ApiError && error.status === 422) {
        setNotice(t("notReady"));
      } else {
        setNotice(t("autosaveFailed"));
      }
    } finally {
      setPublishing(false);
    }
  }

  async function archive() {
    const saved = await save();
    if (!saved) return;
    const archived = unwrap(
      await browserApi.POST("/v1/recipes/{recipe_id}/archive", {
        params: { path: { recipe_id: saved.id } },
        headers: { "If-Match": `"${saved.version}"` },
      }),
    );
    setDoc(archived);
    latest.current.doc = archived;
  }

  async function remove() {
    if (
      !(await confirm({ title: t("deleteConfirm"), confirmLabel: tu("delete"), destructive: true }))
    )
      return;
    unwrap(
      await browserApi.DELETE("/v1/recipes/{recipe_id}", {
        params: { path: { recipe_id: doc.id } },
      }),
    );
    setState("saved");
    router.push("/kitchen");
    router.refresh();
  }

  function closeCropper() {
    if (cropping) URL.revokeObjectURL(cropping);
    setCropping(null);
  }

  async function onCover(file: File | undefined) {
    if (!file) return;
    try {
      const media = await uploadImage(file, (phase) =>
        setUpload(phase === "uploading" ? t("uploading") : t("processing")),
      );
      update("cover", media);
      setUpload(null);
    } catch {
      setUpload(t("uploadFailed"));
    }
  }

  const statusLabel =
    doc.status === "published"
      ? t("statusPublished")
      : doc.status === "archived"
        ? t("statusArchived")
        : t("statusDraft");
  const saveLabel = {
    saved: t("saved"),
    dirty: t("unsaved"),
    saving: t("saving"),
    error: t("autosaveFailed"),
  }[state];

  return (
    <div className="flex flex-col gap-8 pb-28">
      <header className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex flex-col gap-1">
          <h1 className="text-2xl font-semibold sm:text-3xl">{t("editTitle")}</h1>
          <p className="text-sm text-ink-muted">
            {t("status")}: <strong>{statusLabel}</strong>
          </p>
        </div>
        <Link href={recipePath(doc)} className={`${button} border border-line`}>
          {t("viewRecipe")}
        </Link>
      </header>

      <Section title={t("details")}>
        <label className={label}>
          {t("titleLabel")}
          <Input
            className="px-3 text-xl"
            value={form.title}
            maxLength={120}
            required
            dir="auto"
            onChange={(e) => update("title", e.target.value)}
          />
        </label>
        <label className={label}>
          {t("description")}
          <Textarea
            className="p-3 text-base leading-relaxed"
            rows={3}
            maxLength={2000}
            dir="auto"
            value={form.description}
            onChange={(e) => update("description", e.target.value)}
          />
        </label>
        <div className="grid gap-4 sm:grid-cols-2">
          <label className={label}>
            {t("language")}
            <NativeSelect
              value={form.language}
              onChange={(e) => update("language", e.target.value as "he" | "en")}
            >
              <option value="he">{t("languageHe")}</option>
              <option value="en">{t("languageEn")}</option>
            </NativeSelect>
          </label>
          <label className={label}>
            {t("visibility")}
            <NativeSelect
              value={form.visibility}
              onChange={(e) => update("visibility", e.target.value as EditorForm["visibility"])}
            >
              <option value="public">{t("public")}</option>
              <option value="unlisted">{t("unlisted")}</option>
              <option value="private">{t("private")}</option>
            </NativeSelect>
          </label>
        </div>
        <div className="flex flex-col gap-2">
          <span className="font-medium">{t("cover")}</span>
          {form.cover?.url && (
            <Image
              src={form.cover.url}
              alt=""
              width={640}
              height={480}
              sizes="(min-width: 480px) 448px, 100vw"
              className="aspect-[4/3] w-full max-w-md rounded-card object-cover"
            />
          )}
          <ImageCropper
            src={cropping}
            shape="photo"
            title={t("cropCover")}
            onCancel={closeCropper}
            onDone={(file) => {
              closeCropper();
              void onCover(file);
            }}
          />
          <div className="flex flex-wrap items-center gap-2">
            <label className={`${button} cursor-pointer border border-line bg-surface`}>
              {form.cover ? t("replaceCover") : t("uploadCover")}
              <input
                type="file"
                accept={ACCEPTED_IMAGES}
                className="sr-only"
                onChange={(e) => {
                  const file = e.target.files?.[0];
                  e.target.value = "";
                  if (file) setCropping(URL.createObjectURL(file));
                }}
              />
            </label>
            {form.cover && (
              <button
                type="button"
                className={`${button} text-danger`}
                onClick={() => update("cover", null)}
              >
                {t("removeCover")}
              </button>
            )}
            <span role="status" aria-live="polite" className="text-sm text-ink-muted">
              {upload}
            </span>
          </div>
        </div>
      </Section>

      <LinesSection
        kind="ingredients"
        value={form.ingredients}
        language={form.language}
        onChange={(v) => update("ingredients", v)}
        annotate={(line) => (
          <>
            <IngredientNote doc={doc} text={line.text} />
            <IngredientLink
              line={line.text}
              search={savedLine(doc, line.text)?.name}
              current={savedLine(doc, line.text)?.ingredient}
              chosen={form.ingredientLinks[line.text.trim()]}
              onChoose={(value) =>
                change((f) => {
                  const links = { ...f.ingredientLinks };
                  if (value === undefined) delete links[line.text.trim()];
                  else links[line.text.trim()] = value;
                  return { ...f, ingredientLinks: links };
                })
              }
            />
          </>
        )}
      >
        <ParsedPreview doc={doc} />
      </LinesSection>

      <LinesSection
        kind="steps"
        value={form.steps}
        language={form.language}
        onChange={changeSteps}
        onRename={(from, to) => {
          renamed.current = { from, to };
        }}
        annotate={(line, name) => (
          <div className="flex flex-wrap items-center gap-2 ps-8">
            <StepTimeControl
              name={name}
              value={form.stepTimes[stepKey(line.text)]}
              onChange={(time) => change((f) => withStepTime(f, line.text, time))}
            />
            <StepMediaControl
              name={name}
              value={form.stepMedia[stepKey(line.text)]}
              onChange={(media) => change((f) => withStepMedia(f, line.text, media))}
            />
            <StepTimers doc={doc} text={line.text} />
          </div>
        )}
      >
        <TimerSummary doc={doc} />
        {!stepTimesSet && timerMinutes(doc) > 0 && (
          <div className="flex flex-wrap items-center gap-3 rounded-xl bg-surface-2 p-3 text-sm">
            <span>{t("estimatedTime", { time: duration.minutes(timerMinutes(doc)) })}</span>
            {String(timerMinutes(doc)) !== form.cook && (
              <button
                type="button"
                onClick={() => update("cook", String(timerMinutes(doc)))}
                className="min-h-11 rounded-card border border-line bg-surface px-4 font-medium hover:border-accent"
              >
                {t("useEstimate")}
              </button>
            )}
          </div>
        )}
      </LinesSection>

      <Section title={t("links")} hint={t("linksHint")}>
        <Textarea
          aria-label={t("links")}
          className="p-3 text-base leading-relaxed"
          rows={3}
          dir="ltr"
          inputMode="url"
          placeholder="https://www.instagram.com/p/…"
          value={form.links}
          onChange={(e) => update("links", e.target.value)}
        />
      </Section>

      <Section title={t("details")}>
        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          <div className={label}>
            {t("servings")}
            <ServingsControl
              value={Math.max(1, Math.round(Number(form.servingsAmount) || 1))}
              unit=""
              onChange={(n) => update("servingsAmount", String(n))}
            />
          </div>
          <label className={label}>
            {t("servingsUnit")}
            <Input
              className="px-3 text-base"
              value={
                form.servingsUnit === "servings" ? t("servingsUnitDefault") : form.servingsUnit
              }
              maxLength={40}
              onChange={(e) => update("servingsUnit", e.target.value)}
            />
          </label>
          {(["prep", "cook", "rest"] as const).map((key) => (
            <MinutesSlider
              key={key}
              label={t(key)}
              noneLabel={t("noTime")}
              value={Number(form[key]) || 0}
              onChange={(minutes) => update(key, minutes ? String(minutes) : "")}
            />
          ))}
          <label className={label}>
            {t("cuisine")}
            <NativeSelect
              value={form.cuisineId}
              onChange={(e) => update("cuisineId", e.target.value)}
            >
              <option value="">{t("noCuisine")}</option>
              {taxonomy.cuisines.map((c) => (
                <option key={c.id} value={c.id}>
                  {c.name}
                </option>
              ))}
            </NativeSelect>
          </label>
          <label className={`${label} sm:col-span-2`}>
            {t("tags")}
            <Input
              className="px-3 text-base"
              value={form.tags}
              dir="auto"
              aria-describedby="tags-hint"
              onChange={(e) => update("tags", e.target.value)}
            />
            <span id="tags-hint" className="text-sm font-normal text-ink-muted">
              {t("tagsHint")}
            </span>
          </label>
        </div>
        <ChipSelect
          legend={t("difficulty")}
          options={(["easy", "medium", "hard"] as const).map((d) => ({ value: d, label: td(d) }))}
          withIcons
          value={form.difficulty ? [form.difficulty] : []}
          // One pick: a new chip replaces the old one, a second tap clears it.
          onChange={(v) => update("difficulty", (v.at(-1) ?? "") as EditorForm["difficulty"])}
        />
        <ChipSelect
          legend={t("categories")}
          options={taxonomy.categories.map((c) => ({ value: c.id, label: c.name }))}
          value={form.categoryIds}
          max={3}
          onChange={(v) => update("categoryIds", v)}
        />
        <ChipSelect
          legend={t("diet")}
          options={taxonomy.diets.map((d) => ({ value: d.code, label: d.name }))}
          withIcons
          value={form.diets}
          onChange={(v) => update("diets", v)}
        />
      </Section>

      <Section title={t("equipment")} hint={t("equipmentHint")}>
        <Textarea
          aria-label={t("equipment")}
          className="p-3 text-base leading-relaxed"
          rows={3}
          dir="auto"
          value={form.equipment}
          onChange={(e) => update("equipment", e.target.value)}
        />
      </Section>

      <Section title={t("tips")}>
        <Textarea
          aria-label={t("tips")}
          className="p-3 text-base leading-relaxed"
          rows={4}
          maxLength={4000}
          dir="auto"
          value={form.tips}
          onChange={(e) => update("tips", e.target.value)}
        />
      </Section>

      <Section title={t("source")}>
        <div className="grid gap-4 sm:grid-cols-3">
          <label className={label}>
            {t("sourceType")}
            <NativeSelect
              value={form.sourceType}
              onChange={(e) => update("sourceType", e.target.value as EditorForm["sourceType"])}
            >
              <option value="original">{t("sourceOriginal")}</option>
              <option value="url">{t("sourceUrl")}</option>
              <option value="book">{t("sourceBook")}</option>
              <option value="other">{t("sourceOther")}</option>
            </NativeSelect>
          </label>
          <label className={label}>
            {t("sourceName")}
            <Input
              className="px-3 text-base"
              value={form.sourceName}
              maxLength={200}
              dir="auto"
              onChange={(e) => update("sourceName", e.target.value)}
            />
          </label>
          <label className={label}>
            {t("sourceLink")}
            <Input
              className="px-3 text-base"
              type="url"
              dir="ltr"
              value={form.sourceUrl}
              onChange={(e) => update("sourceUrl", e.target.value)}
            />
          </label>
        </div>
      </Section>

      <section className="flex flex-wrap gap-2 border-t border-line pt-6">
        {doc.status === "published" && (
          <button type="button" onClick={archive} className={`${button} border border-line`}>
            {t("unpublish")}
          </button>
        )}
        <button type="button" onClick={remove} className={`${button} text-danger`}>
          {t("delete")}
        </button>
      </section>

      {errors.length > 0 && (
        <div role="alert" className="rounded-card border border-danger p-4 text-danger">
          <p className="font-medium">{t("invalid")}</p>
          <ul className="list-disc ps-5">
            {errors.map((e) => (
              <li key={e} dir="auto">
                {e}
              </li>
            ))}
          </ul>
        </div>
      )}

      {/* Sticky action bar */}
      <div className="fixed inset-x-0 bottom-0 z-10 border-t border-line bg-surface/95 backdrop-blur">
        <div className="mx-auto flex max-w-6xl flex-wrap items-center gap-2 px-3 py-2 sm:gap-3 sm:px-4 sm:py-3">
          <span role="status" aria-live="polite" className="me-auto text-sm text-ink-muted">
            {notice ?? saveLabel}
            {!emailVerified && !notice ? ` · ${t("verifyToPublish")}` : ""}
          </span>
          <button
            type="button"
            onClick={() => save()}
            disabled={state === "saving" || state === "saved"}
            className={`${button} border border-line`}
          >
            {state === "saving" ? t("saving") : t("save")}
          </button>
          <button
            type="button"
            onClick={publish}
            disabled={publishing || !emailVerified}
            className={`${button} bg-accent text-accent-ink`}
          >
            {publishing
              ? t("publishing")
              : doc.status === "published"
                ? t("republish")
                : t("publish")}
          </button>
        </div>
      </div>

      {conflict !== null && (
        <Dialog title={t("conflictTitle")} onClose={() => setConflict(null)}>
          <p>{t("conflictBody")}</p>
          <div className="flex flex-wrap gap-2">
            <button
              type="button"
              className={`${button} bg-accent text-accent-ink`}
              onClick={() => void save(true)}
            >
              {t("keepMine")}
            </button>
            <button
              type="button"
              className={`${button} border border-line`}
              onClick={() => {
                setState("saved");
                window.location.reload();
              }}
            >
              {t("loadTheirs")}
            </button>
          </div>
        </Dialog>
      )}
    </div>
  );
}

function Section({
  title,
  hint,
  actions,
  children,
}: {
  title: string;
  hint?: string;
  actions?: ReactNode;
  children: ReactNode;
}) {
  return (
    <section className="flex flex-col gap-4 rounded-card border border-line bg-surface p-4 sm:p-6">
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div className="flex flex-col gap-1">
          <h2 className="text-xl font-medium">{title}</h2>
          {hint && <p className="text-sm text-ink-muted">{hint}</p>}
        </div>
        {actions}
      </div>
      {children}
    </section>
  );
}

/** What the server understood from the ingredient lines at the last save. */
function ParsedPreview({ doc }: { doc: RecipeDocument }) {
  const t = useTranslations("editor");
  const items = doc.ingredient_sections.flatMap((s) => s.items);
  if (!items.length) return null;
  return (
    <details className="rounded-xl bg-surface-2 p-3">
      <summary className="min-h-11 cursor-pointer content-center font-medium">
        {t("parsedPreview")}
      </summary>
      <ul className="mt-2 flex flex-col gap-1" lang={doc.language} dir="auto">
        {items.map((i) => (
          <li key={i.id} className="flex flex-wrap gap-2">
            <span>{i.display}</span>
            {(i.parse_confidence ?? 1) < 0.5 && (
              <span className="text-sm text-danger">({t("lowConfidence")})</span>
            )}
          </li>
        ))}
      </ul>
    </details>
  );
}

function TimerSummary({ doc }: { doc: RecipeDocument }) {
  const t = useTranslations("editor");
  const count = doc.step_sections.reduce(
    (n, s) => n + s.steps.reduce((m, st) => m + st.timers.length, 0),
    0,
  );
  if (!count) return null;
  return (
    <p className="inline-flex items-center gap-1.5 text-sm text-ink-muted">
      <ClockIcon size={16} /> {t("timersFound", { count })}
    </p>
  );
}

/**
 * Ingredients or steps, edited one row at a time (default) or as free text, which is easier
 * for pasting a whole recipe. Both views edit the same text in the form.
 */
function LinesSection({
  kind,
  value,
  language,
  onChange,
  onRename,
  annotate,
  children,
}: {
  kind: "ingredients" | "steps";
  value: string;
  language: "he" | "en";
  onChange: (text: string) => void;
  onRename?: (from: string, to: string) => void;
  annotate: (line: Line, name: string) => ReactNode;
  children: ReactNode;
}) {
  const t = useTranslations("editor");
  const [mode, setMode] = useState<"list" | "text">("list");
  const toggle = (m: "list" | "text", text: string) => (
    <button
      type="button"
      aria-pressed={mode === m}
      onClick={() => setMode(m)}
      className="min-h-11 rounded-card px-4 text-sm font-medium aria-pressed:bg-accent aria-pressed:text-accent-ink"
    >
      {text}
    </button>
  );
  return (
    <Section
      title={t(kind)}
      hint={t(mode === "list" ? `${kind}ListHint` : `${kind}Hint`)}
      actions={
        <div
          role="group"
          aria-label={t("editMode", { name: t(kind) })}
          className="flex rounded-full border border-line p-0.5"
        >
          {toggle("list", t("viewList"))}
          {toggle("text", t("viewText"))}
        </div>
      }
    >
      {mode === "list" ? (
        <LineList
          kind={kind}
          value={value}
          language={language}
          onChange={onChange}
          onRename={onRename}
          annotate={annotate}
        />
      ) : (
        <Textarea
          aria-label={t(kind)}
          className={`p-3 text-base leading-relaxed ${kind === "ingredients" ? "font-medium" : ""}`}
          rows={Math.max(8, value.split("\n").length + 2)}
          dir={language === "en" ? "ltr" : "rtl"}
          lang={language}
          value={value}
          onChange={(e) => onChange(e.target.value)}
        />
      )}
      {children}
    </Section>
  );
}

/** An ingredient line as the server saved it last, found by its text. */
function savedLine(doc: RecipeDocument, text: string) {
  return doc.ingredient_sections
    .flatMap((s) => s.items)
    .find((i) => (i.raw_text || i.display).trim() === text.trim());
}

/** A warning under an ingredient row the server could not parse well at the last save. */
function IngredientNote({ doc, text }: { doc: RecipeDocument; text: string }) {
  const t = useTranslations("editor");
  const item = doc.ingredient_sections
    .flatMap((s) => s.items)
    .find((i) => (i.raw_text || i.display).trim() === text.trim());
  if (!item || (item.parse_confidence ?? 1) >= 0.5) return null;
  return <p className="ps-8 text-sm text-danger">{t("lowConfidence")}</p>;
}

/** Timers detected in a step at the last save. */
function StepTimers({ doc, text }: { doc: RecipeDocument; text: string }) {
  const t = useTranslations("editor");
  const duration = useDuration();
  const step = doc.step_sections.flatMap((s) => s.steps).find((s) => s.text === text.trim());
  if (!step?.timers.length) return null;
  return (
    <ul className="flex flex-wrap gap-2" aria-label={t("stepTimers")}>
      {step.timers.map((timer) => (
        <li
          key={timer.id}
          className="inline-flex items-center gap-1.5 rounded-full bg-fresh-soft px-3 py-1 text-sm font-medium"
        >
          <ClockIcon size={16} />
          {duration.seconds(timer.duration_seconds)}
        </li>
      ))}
    </ul>
  );
}
