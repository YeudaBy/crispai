"use client";

import { useEffect, useId, useState } from "react";
import { unwrap } from "@crispai/api-client";
import { useTranslations } from "next-intl";

import { CloseIcon, LinkIcon, PlusIcon, SearchIcon } from "@/components/icons";
import { IngredientPicture } from "@/components/ingredient-picture";
import { Input } from "@/components/ui/input";
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover";
import { browserApi } from "@/lib/api/browser";

import type { IngredientRef } from "./model";

const chip =
  "inline-flex min-h-11 items-center gap-2 rounded-full border border-line ps-1 pe-3 text-sm hover:border-accent";

/**
 * Which catalog ingredient a line is about, under the line in the editor. Shows the current link
 * (the author's own choice, or the automatic match from the last save), lets the author pick
 * another one from the catalog, or say the line is not a catalog ingredient at all.
 */
export function IngredientLink({
  line,
  search,
  current,
  chosen,
  onChoose,
}: {
  /** The line's text, used to name it for screen readers and to start the search. */
  line: string;
  /** What to search for first: the ingredient's name as parsed at the last save, or the line. */
  search?: string | undefined;
  /** The link the server made at the last save, if any. */
  current: IngredientRef | null | undefined;
  /** The author's own choice: a catalog item, `null` for none, `undefined` for not chosen. */
  chosen: IngredientRef | null | undefined;
  onChoose: (value: IngredientRef | null | undefined) => void;
}) {
  const t = useTranslations("editor");
  const [open, setOpen] = useState(false);
  const shown = chosen === undefined ? current : chosen;
  if (!line.trim()) return null;

  return (
    <div className="flex flex-wrap items-center gap-2 ps-8">
      <Popover open={open} onOpenChange={setOpen}>
        <PopoverTrigger asChild>
          {shown ? (
            <button
              type="button"
              className={chip}
              aria-label={t("ingredientLinkChange", { line, name: shown.name })}
            >
              <IngredientPicture src={shown.image_url} className="size-8" />
              <span>{shown.name}</span>
              {shown.pending && <PendingBadge />}
            </button>
          ) : (
            <button
              type="button"
              className={`${chip} ps-3 text-ink-muted`}
              aria-label={t("ingredientLinkAdd", { line })}
            >
              <LinkIcon size={16} />
              {chosen === null ? t("ingredientNotLinked") : t("ingredientLinkAddShort")}
            </button>
          )}
        </PopoverTrigger>
        <PopoverContent className="w-80">
          <IngredientSearch
            initial={search || line}
            onPick={(item) => {
              onChoose(item);
              setOpen(false);
            }}
          />
        </PopoverContent>
      </Popover>
      {shown && (
        <button
          type="button"
          onClick={() => onChoose(null)}
          aria-label={t("ingredientLinkRemove", { line })}
          title={t("ingredientLinkRemoveShort")}
          className="inline-flex size-11 items-center justify-center rounded-full text-ink-muted hover:bg-surface-2"
        >
          <CloseIcon size={16} />
        </button>
      )}
    </div>
  );
}

/** An ingredient the author added that the team hasn't approved yet: only they see it. */
function PendingBadge() {
  const t = useTranslations("editor");
  return (
    <span className="rounded-full bg-surface-2 px-2 py-0.5 text-xs text-ink-muted">
      {t("ingredientPending")}
    </span>
  );
}

/** Same name, ignoring case and extra spaces. */
function sameName(a: string, b: string): boolean {
  const clean = (value: string) => value.trim().replace(/\s+/g, " ").toLocaleLowerCase();
  return clean(a) === clean(b);
}

/**
 * A search box over the ingredient catalog. When nothing has this exact name, the author can
 * add it: they see it right away, everyone else once the team approves it.
 */
function IngredientSearch({
  initial,
  onPick,
}: {
  initial: string;
  onPick: (item: IngredientRef) => void;
}) {
  const t = useTranslations("editor");
  const listId = useId();
  const [query, setQuery] = useState(initial.slice(0, 60));
  const [found, setFound] = useState<{ q: string; items: IngredientRef[] } | null>(null);
  const [adding, setAdding] = useState(false);
  const [addFailed, setAddFailed] = useState(false);
  const q = query.trim();
  const results = found && found.q === q ? found.items : null;
  const canAdd = results !== null && !results.some((item) => sameName(item.name, q));

  async function add() {
    setAdding(true);
    setAddFailed(false);
    try {
      const item = unwrap(await browserApi.POST("/v1/ingredients", { body: { name: q } }));
      onPick(item);
    } catch {
      setAddFailed(true);
    } finally {
      setAdding(false);
    }
  }

  useEffect(() => {
    if (!q) return;
    let live = true;
    const timer = setTimeout(async () => {
      try {
        const items = unwrap(
          await browserApi.GET("/v1/ingredients", { params: { query: { q, limit: 8 } } }),
        );
        if (live) setFound({ q, items });
      } catch {
        if (live) setFound({ q, items: [] });
      }
    }, 200);
    return () => {
      live = false;
      clearTimeout(timer);
    };
  }, [q]);

  return (
    <div className="flex flex-col gap-2">
      <label className="relative block">
        <span className="sr-only">{t("ingredientSearch")}</span>
        <SearchIcon
          size={16}
          className="pointer-events-none absolute start-3 top-1/2 -translate-y-1/2 text-ink-muted"
        />
        <Input
          autoFocus
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          placeholder={t("ingredientSearch")}
          aria-controls={listId}
          className="min-h-11 ps-9"
        />
      </label>
      <ul id={listId} className="flex max-h-72 flex-col overflow-y-auto" aria-live="polite">
        {results?.map((item) => (
          <li key={item.id}>
            <button
              type="button"
              onClick={() => onPick(item)}
              className="flex min-h-11 w-full items-center gap-3 rounded-lg px-2 py-1 text-start hover:bg-surface-2"
            >
              <IngredientPicture src={item.image_url} className="size-8" />
              <span>{item.name}</span>
              {item.pending && <PendingBadge />}
            </button>
          </li>
        ))}
        {results?.length === 0 && (
          <li className="px-2 py-2 text-sm text-ink-muted">{t("ingredientNoResults")}</li>
        )}
      </ul>
      {canAdd && (
        <div className="flex flex-col gap-1 border-t border-line pt-2">
          <button
            type="button"
            onClick={add}
            disabled={adding}
            aria-disabled={adding}
            className="flex min-h-11 w-full items-center gap-3 rounded-lg px-2 py-1 text-start hover:bg-surface-2 disabled:opacity-60"
          >
            <PlusIcon size={16} />
            <span>{t("ingredientAdd", { name: q })}</span>
          </button>
          <p className="px-2 text-xs text-ink-muted">{t("ingredientAddHint")}</p>
          {addFailed && (
            <p role="alert" className="px-2 text-sm text-danger">
              {t("ingredientAddFailed")}
            </p>
          )}
        </div>
      )}
    </div>
  );
}
