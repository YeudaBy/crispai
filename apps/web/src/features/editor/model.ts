/**
 * Editor model: the recipe document <-> the simple text form the editor shows.
 *
 * Ingredients and steps are edited as plain text (one per line, "Title:" lines start a
 * section). On save the text is parsed again; lines whose text did not change keep their ids,
 * so timers, step↔ingredient links and cooking sessions survive edits.
 */
import type { RecipeDocument, Schemas } from "@crispai/api-client";

export type RecipeIn = Schemas["RecipeIn"];
type ParsedIngredient = Schemas["ParsedIngredient"];
type DetectedTimer = Schemas["DetectedTimer"];
type IngredientSectionIn = Schemas["IngredientSectionIn"];
type StepSectionIn = Schemas["StepSectionIn"];
type StepIn = Schemas["StepIn"];
export type IngredientRef = Schemas["IngredientRef"];

/** What a step's own time counts towards: hands-on work, cooking or baking, or waiting. */
export type StepTimeKind = "prep" | "cook" | "rest";
export const STEP_TIME_KINDS: readonly StepTimeKind[] = ["prep", "cook", "rest"];
export interface StepTime {
  minutes: number;
  kind: StepTimeKind;
}

/** A step's photo or short video. */
export interface StepMediaValue {
  id: string;
  kind: "image" | "video";
  /** A photo, or a video's poster frame. */
  posterUrl: string | null;
  videoUrl: string | null;
  durationMs: number | null;
}

export interface EditorForm {
  title: string;
  description: string;
  language: "he" | "en";
  cover: { id: string; url: string | null } | null;
  servingsAmount: string;
  servingsUnit: string;
  prep: string;
  cook: string;
  rest: string;
  difficulty: "" | "easy" | "medium" | "hard";
  cuisineId: string;
  categoryIds: string[];
  tags: string;
  diets: string[];
  ingredients: string;
  /**
   * The author's own catalog choice per ingredient line, keyed by the line's text (trimmed): a
   * catalog item, or `null` for "link this line to nothing". Lines not listed here are linked
   * by the server's automatic match. Editing a line's text drops its choice.
   */
  ingredientLinks: Record<string, IngredientRef | null>;
  steps: string;
  /** The author's time per step, keyed by the step's text (see `stepKey`). */
  stepTimes: Record<string, StepTime>;
  /** A photo or short video per step, keyed by the step's text like `stepTimes`. */
  stepMedia: Record<string, StepMediaValue>;
  equipment: string;
  tips: string;
  links: string;
  sourceType: "original" | "url" | "book" | "other";
  sourceName: string;
  sourceUrl: string;
  visibility: "public" | "unlisted" | "private";
}

const SECTION = /^(.{1,60}):\s*$/;
const NUMBERING = /^\s*(?:\d{1,2}[.)]|[-•*])\s+/;

export function isSectionHeader(line: string): string | null {
  const match = SECTION.exec(line.trim());
  return match?.[1] ? match[1].replace(/^#+\s*/, "").trim() : null;
}

function cleanDecimal(value: string | null | undefined): string {
  if (value === null || value === undefined) return "";
  const n = Number(value);
  return Number.isFinite(n) ? String(Math.round(n * 1000) / 1000) : "";
}

export function ingredientsText(doc: RecipeDocument): string {
  const lines: string[] = [];
  doc.ingredient_sections
    .filter((section) => section.items.length)
    .forEach((section, i) => {
      if (section.title) {
        if (i > 0) lines.push("");
        lines.push(`${section.title}:`);
      }
      for (const item of section.items) lines.push(item.raw_text || item.display);
    });
  return lines.join("\n");
}

export function stepsText(doc: RecipeDocument): string {
  const lines: string[] = [];
  doc.step_sections
    .filter((section) => section.steps.length)
    .forEach((section, i) => {
      if (section.title) {
        if (i > 0) lines.push("");
        lines.push(`${section.title}:`);
      }
      for (const step of section.steps) lines.push(step.text.replace(/\s*\n\s*/g, " "));
    });
  return lines.join("\n");
}

export function toForm(doc: RecipeDocument): EditorForm {
  return {
    title: doc.title,
    description: doc.description ?? "",
    language: doc.language === "en" ? "en" : "he",
    cover: doc.cover ? { id: doc.cover.media_id, url: doc.cover.url ?? null } : null,
    servingsAmount: cleanDecimal(doc.servings.amount),
    servingsUnit: doc.servings.unit,
    prep: doc.times.prep_minutes?.toString() ?? "",
    cook: doc.times.cook_minutes?.toString() ?? "",
    rest: doc.times.rest_minutes?.toString() ?? "",
    difficulty: doc.difficulty ?? "",
    cuisineId: doc.cuisine?.id ?? "",
    categoryIds: doc.categories.map((c) => c.id),
    tags: doc.tags.join(", "),
    diets: doc.dietary_flags,
    ingredients: ingredientsText(doc),
    ingredientLinks: Object.fromEntries(
      doc.ingredient_sections.flatMap((section) =>
        section.items.flatMap((item): [string, IngredientRef | null][] => {
          const key = (item.raw_text || item.display).trim();
          if (item.match_source === "author" && item.ingredient) return [[key, item.ingredient]];
          if (item.match_source === "none") return [[key, null]];
          return [];
        }),
      ),
    ),
    steps: stepsText(doc),
    stepTimes: Object.fromEntries(
      doc.step_sections.flatMap((section) =>
        section.steps.flatMap((step) =>
          step.minutes && step.time_kind
            ? [[stepKey(step.text), { minutes: step.minutes, kind: step.time_kind }]]
            : [],
        ),
      ),
    ),
    stepMedia: Object.fromEntries(
      doc.step_sections.flatMap((section) =>
        section.steps.flatMap((step) =>
          step.media ? [[stepKey(step.text), stepMediaValue(step.media)]] : [],
        ),
      ),
    ),
    equipment: doc.equipment.map((e) => e.name).join("\n"),
    tips: doc.tips ?? "",
    links: (doc.links ?? []).map((l) => l.url).join("\n"),
    sourceType: doc.source.type,
    sourceName: doc.source.name ?? "",
    sourceUrl: doc.source.url ?? "",
    visibility: doc.visibility,
  };
}

export function stepMediaValue(media: Schemas["MediaRef"]): StepMediaValue {
  return {
    id: media.media_id,
    kind: media.kind === "video" ? "video" : "image",
    posterUrl: media.urls?.md ?? media.url ?? null,
    videoUrl: media.video_url ?? null,
    durationMs: media.duration_ms ?? null,
  };
}

/** A step row's text as `splitSteps` keeps it: the key for the step's own time and media. */
export function stepKey(text: string): string {
  return text
    .replace(/\s*\n\s*/g, " ")
    .trim()
    .replace(NUMBERING, "")
    .trim()
    .slice(0, 2000);
}

/** Minutes per kind across the steps in `text` that have a time of their own. */
export function stepTimeTotals(
  text: string,
  times: Record<string, StepTime>,
): Record<StepTimeKind, number> {
  const totals: Record<StepTimeKind, number> = { prep: 0, cook: 0, rest: 0 };
  for (const section of splitSteps(text)) {
    for (const step of section.steps) {
      const time = times[step];
      if (time) totals[time.kind] += time.minutes;
    }
  }
  return totals;
}

/**
 * Carries a change from `prev` to `next` over to the recipe's prep, cook and rest times: when the
 * steps' total for a kind changes, a recipe time that was empty or matched the old total follows
 * it. A time the author set by hand, which no longer matches the steps, is left alone.
 */
export function rollUpStepTimes(prev: EditorForm, next: EditorForm): EditorForm {
  const before = stepTimeTotals(prev.steps, prev.stepTimes);
  const after = stepTimeTotals(next.steps, next.stepTimes);
  let out = next;
  for (const kind of STEP_TIME_KINDS) {
    if (after[kind] === before[kind]) continue;
    const current = prev[kind].trim();
    if (current === "" || Number(current) === before[kind]) {
      out = { ...out, [kind]: after[kind] ? String(Math.min(after[kind], 10_080)) : "" };
    }
  }
  return out;
}

/** Sets (or with `null` or 0 minutes, clears) one step's time, rolling it up into the recipe's. */
export function withStepTime(form: EditorForm, step: string, time: StepTime | null): EditorForm {
  const key = stepKey(step);
  const stepTimes = { ...form.stepTimes };
  if (time && time.minutes > 0) stepTimes[key] = time;
  else delete stepTimes[key];
  return rollUpStepTimes(form, { ...form, stepTimes });
}

/** Sets (or with `null`, removes) one step's photo or video. */
export function withStepMedia(
  form: EditorForm,
  step: string,
  media: StepMediaValue | null,
): EditorForm {
  const key = stepKey(step);
  const stepMedia = { ...form.stepMedia };
  if (media) stepMedia[key] = media;
  else delete stepMedia[key];
  return { ...form, stepMedia };
}

/** Keeps a step's time, photo and video with it when its text is edited in place. */
export function renameStepTime(form: EditorForm, from: string, to: string): EditorForm {
  const [a, b] = [stepKey(from), stepKey(to)];
  if (a === b) return form;
  let out = form;
  const time = form.stepTimes[a];
  if (time) {
    const stepTimes = { ...form.stepTimes, [b]: time };
    delete stepTimes[a];
    out = { ...out, stepTimes };
  }
  const media = form.stepMedia[a];
  if (media) {
    const stepMedia = { ...form.stepMedia, [b]: media };
    delete stepMedia[a];
    out = { ...out, stepMedia };
  }
  return out;
}

/** Step lines grouped by section. */
export function splitSteps(text: string): { title: string | null; steps: string[] }[] {
  const sections: { title: string | null; steps: string[] }[] = [{ title: null, steps: [] }];
  for (const raw of text.split("\n")) {
    const line = raw.trim();
    if (!line) continue;
    const header = isSectionHeader(line);
    if (header) {
      sections.push({ title: header, steps: [] });
      continue;
    }
    const step = line.replace(NUMBERING, "").trim();
    if (step) sections.at(-1)?.steps.push(step.slice(0, 2000));
  }
  return sections.filter((s) => s.steps.length || (s.title && s !== sections[0]));
}

function minutes(value: string): number | null {
  const n = Math.round(Number(value));
  return value.trim() && Number.isFinite(n) && n >= 0 && n <= 10_080 ? n : null;
}

function positive(value: string, fallback: number): string {
  const n = Number(value);
  return Number.isFinite(n) && n > 0 ? String(Math.min(n, 100_000)) : String(fallback);
}

export interface BuildInput {
  form: EditorForm;
  previous: RecipeDocument;
  parsed: ParsedIngredient[];
  /** Timers for step text that is new or changed (keyed by the step text). */
  detected: Map<string, DetectedTimer[]>;
}

/** Steps whose text is new or changed and therefore need timer detection. */
export function stepsNeedingTimers(form: EditorForm, previous: RecipeDocument): string[] {
  const known = new Set(previous.step_sections.flatMap((s) => s.steps.map((st) => st.text)));
  return splitSteps(form.steps)
    .flatMap((s) => s.steps)
    .filter((text) => !known.has(text));
}

/** Reuse a previous section's id for a section with the same title (each id once). */
function sectionIds(previous: { id: string; title?: string | null }[]) {
  const pool = new Map<string, string[]>();
  for (const s of previous) pool.set(s.title ?? "", [...(pool.get(s.title ?? "") ?? []), s.id]);
  return (title: string | null) => pool.get(title ?? "")?.shift();
}

let tmpCounter = 0;
const tmpId = () => `tmp_${Date.now().toString(36)}_${(tmpCounter++).toString(36)}`;

/** Build the full-document PUT body, reusing ids for unchanged lines. */
export function buildRecipeIn({ form, previous, parsed, detected }: BuildInput): RecipeIn {
  // Ingredients: reuse the id of an unchanged line (same raw text), each id at most once.
  const pool = new Map<string, string[]>();
  for (const section of previous.ingredient_sections) {
    for (const item of section.items) {
      const key = (item.raw_text || item.display).trim();
      pool.set(key, [...(pool.get(key) ?? []), item.id]);
    }
  }
  const ingredientSectionId = sectionIds(previous.ingredient_sections);
  const ingredientSections: IngredientSectionIn[] = [];
  const keptIngredientIds = new Set<string>();
  for (const line of parsed) {
    const title = line.section ?? null;
    let section = ingredientSections.at(-1);
    if (!section || (section.title ?? null) !== title) {
      const id = ingredientSectionId(title);
      section = { ...(id ? { id } : {}), title, items: [] };
      ingredientSections.push(section);
    }
    const reuse = pool.get(line.raw_text.trim())?.shift();
    if (reuse) keptIngredientIds.add(reuse);
    const link = form.ingredientLinks[line.raw_text.trim()];
    section.items?.push({
      id: reuse ?? tmpId(),
      quantity: line.quantity ? { min: line.quantity.min, max: line.quantity.max ?? null } : null,
      unit_code: line.unit_code ?? null,
      name: line.name.slice(0, 120) || line.raw_text.slice(0, 120),
      note: line.note ? line.note.slice(0, 200) : null,
      optional: line.optional,
      raw_text: line.raw_text.slice(0, 300),
      ...(link ? { ingredient_id: link.id } : {}),
      unlinked: link === null,
      parse_confidence: line.confidence,
    });
  }

  // Steps: an unchanged step keeps its id, timers and (still existing) ingredient links.
  const previousSteps = new Map<string, Schemas["Step"][]>();
  for (const section of previous.step_sections) {
    for (const step of section.steps) {
      previousSteps.set(step.text, [...(previousSteps.get(step.text) ?? []), step]);
    }
  }
  const stepSectionId = sectionIds(previous.step_sections);
  const stepSections: StepSectionIn[] = splitSteps(form.steps).map((section) => ({
    ...((id) => (id ? { id } : {}))(stepSectionId(section.title)),
    title: section.title,
    steps: section.steps.map((text): StepIn => {
      const time = form.stepTimes[text];
      const own = time
        ? { minutes: Math.min(Math.max(Math.round(time.minutes), 1), 2880), time_kind: time.kind }
        : { minutes: null, time_kind: null };
      const mediaId = form.stepMedia[text]?.id ?? null;
      const old = previousSteps.get(text)?.shift();
      if (old) {
        return {
          id: old.id,
          text,
          ...own,
          temperature_c: old.temperature_c ?? null,
          media_id: mediaId,
          timers: old.timers.map((t) => ({
            id: t.id,
            label: t.label ?? null,
            duration_seconds: t.duration_seconds,
          })),
          ingredient_ids: old.ingredient_ids.filter((id) => keptIngredientIds.has(id)),
        };
      }
      const timers = (detected.get(text) ?? []).slice(0, 5).map((t) => ({
        label: null,
        duration_seconds: Math.min(Math.max(t.duration_seconds, 1), 172_800),
      }));
      return { text, ...own, media_id: mediaId, timers, ingredient_ids: [] };
    }),
  }));

  const tags = [
    ...new Set(
      form.tags
        .split(/[,،\n]/)
        .map((t) => t.trim())
        .filter(Boolean),
    ),
  ].slice(0, 10);

  const sourceUrl = form.sourceUrl.trim();
  return {
    title: form.title.trim().slice(0, 120) || previous.title,
    description: form.description.trim() || null,
    language: form.language,
    cover_media_id: form.cover?.id ?? null,
    gallery_media_ids: previous.gallery.map((g) => g.media_id),
    servings: {
      amount: positive(form.servingsAmount, 4),
      unit: form.servingsUnit.trim().slice(0, 40) || "servings",
    },
    times: {
      prep_minutes: minutes(form.prep),
      cook_minutes: minutes(form.cook),
      rest_minutes: minutes(form.rest),
    },
    difficulty: form.difficulty || null,
    cuisine_id: form.cuisineId || null,
    category_ids: form.categoryIds.slice(0, 3),
    tags,
    dietary_flags: form.diets,
    ingredient_sections: ingredientSections,
    step_sections: stepSections,
    equipment: form.equipment
      .split("\n")
      .map((e) => e.trim())
      .filter(Boolean)
      .slice(0, 30)
      .map((name) => ({ name: name.slice(0, 80) })),
    tips: form.tips.trim() || null,
    links: parseLinks(form.links),
    source: {
      type: form.sourceType,
      name: form.sourceName.trim() || null,
      url: /^https?:\/\//i.test(sourceUrl) ? sourceUrl : null,
    },
    visibility: form.visibility,
  };
}

/** Up to 5 distinct http(s) links, one per line; anything else is ignored. */
export function parseLinks(text: string): string[] {
  const urls = text
    .split(/\s+/)
    .map((u) => u.trim())
    .filter((u) => /^https?:\/\/\S+\.\S+/i.test(u));
  return [...new Set(urls)].slice(0, 5);
}

/** Minutes the step timers add up to (the hands-on and waiting time the steps describe). */
export function timerMinutes(doc: RecipeDocument): number {
  const seconds = doc.step_sections.reduce(
    (sum, section) =>
      sum +
      section.steps.reduce(
        (s, step) => s + step.timers.reduce((t, x) => t + x.duration_seconds, 0),
        0,
      ),
    0,
  );
  return Math.round(seconds / 60);
}
