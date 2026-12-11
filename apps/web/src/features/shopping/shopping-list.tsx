"use client";

import { type Schemas, unwrap } from "@crispai/api-client";
import Link from "next/link";
import { useState } from "react";
import { useTranslations } from "next-intl";

import { CloseIcon, PlusIcon } from "@/components/icons";
import { useConfirm } from "@/components/confirm";
import { EmptyState } from "@/components/empty-state";
import { Checkbox } from "@/components/ui/checkbox";
import { browserApi } from "@/lib/api/browser";
import { haptic } from "@/lib/haptics";
import { cn } from "@/lib/utils";

import { ItemSource } from "./item-source";

type Item = Schemas["ShoppingItemOut"];

/** The shopping list, grouped by recipe; ticked items sink to the bottom of each group. */
export function ShoppingList({ initial }: { initial: Item[] }) {
  const t = useTranslations("shopping");
  const te = useTranslations("emptyStates.shopping");
  const tu = useTranslations("ui");
  const confirm = useConfirm();
  const [items, setItems] = useState(initial);
  const [text, setText] = useState("");
  // Rows added on this page fade in; the ones already there do not.
  const [fresh, setFresh] = useState<Set<string>>(new Set());

  async function toggle(item: Item) {
    if (!item.checked) haptic("tick");
    setItems((all) => all.map((i) => (i.id === item.id ? { ...i, checked: !i.checked } : i)));
    try {
      unwrap(
        await browserApi.PATCH("/v1/shopping-list/items/{item_id}", {
          params: { path: { item_id: item.id } },
          body: { checked: !item.checked },
        }),
      );
    } catch {
      setItems((all) => all.map((i) => (i.id === item.id ? item : i)));
    }
  }

  async function remove(item: Item) {
    setItems((all) => all.filter((i) => i.id !== item.id));
    await browserApi.DELETE("/v1/shopping-list/items/{item_id}", {
      params: { path: { item_id: item.id } },
    });
  }

  async function add(event: React.FormEvent) {
    event.preventDefault();
    const value = text.trim();
    if (!value) return;
    const added = unwrap(
      await browserApi.POST("/v1/shopping-list/items", { body: { items: [{ text: value }] } }),
    );
    setItems((all) => [...all, ...added]);
    setFresh(new Set(added.map((i) => i.id)));
    setText("");
  }

  async function clear(checkedOnly: boolean) {
    if (
      !checkedOnly &&
      !(await confirm({
        title: t("clearAllConfirm"),
        confirmLabel: tu("delete"),
        destructive: true,
      }))
    )
      return;
    await browserApi.DELETE("/v1/shopping-list", {
      params: { query: { checked_only: checkedOnly } },
    });
    setItems((all) => (checkedOnly ? all.filter((i) => !i.checked) : []));
  }

  const groups = new Map<string, { title: string; recipeId: string | null; items: Item[] }>();
  for (const item of items) {
    const key = item.recipe_id ?? "";
    const group = groups.get(key) ?? {
      title: item.recipe_title ?? t("other"),
      recipeId: item.recipe_id ?? null,
      items: [],
    };
    group.items.push(item);
    groups.set(key, group);
  }

  return (
    <div className="flex flex-col gap-6">
      <form onSubmit={add} className="flex gap-2">
        <label htmlFor="shopping-new" className="sr-only">
          {t("newItem")}
        </label>
        <input
          id="shopping-new"
          value={text}
          onChange={(e) => setText(e.target.value)}
          maxLength={300}
          dir="auto"
          placeholder={t("newItem")}
          className="field min-h-11 min-w-0 flex-1 px-4"
        />
        <button
          type="submit"
          className="inline-flex min-h-11 shrink-0 items-center gap-1 rounded-card bg-accent px-5 font-medium text-accent-ink"
        >
          <PlusIcon /> {t("addItem")}
        </button>
      </form>

      {items.length === 0 ? (
        <EmptyState art="shopping" title={te("title")} body={te("body")} />
      ) : (
        [...groups.values()].map((group) => (
          <section key={group.recipeId ?? "other"} className="flex flex-col gap-1">
            <h2 className="text-lg font-medium">
              {group.recipeId ? (
                <Link href={`/r/${group.recipeId}`} className="hover:underline" dir="auto">
                  {group.title}
                </Link>
              ) : (
                group.title
              )}
            </h2>
            <ul className="divide-y divide-line rounded-card border border-line bg-surface">
              {[...group.items]
                .sort((a, b) => Number(a.checked) - Number(b.checked))
                .map((item) => (
                  <li
                    key={item.id}
                    className={cn(
                      "flex items-center gap-1 pe-1",
                      fresh.has(item.id) && "animate-rise-in",
                    )}
                  >
                    {item.recipe_id ? (
                      <>
                        <label className="flex size-11 shrink-0 cursor-pointer items-center justify-center ms-1">
                          <Checkbox
                            checked={item.checked}
                            onCheckedChange={() => toggle(item)}
                            aria-label={item.text}
                          />
                        </label>
                        <ItemSource item={item}>
                          <ItemText item={item} />
                        </ItemSource>
                      </>
                    ) : (
                      <label className="flex min-h-11 flex-1 cursor-pointer items-center gap-3 ps-4">
                        <Checkbox checked={item.checked} onCheckedChange={() => toggle(item)} />
                        <ItemText item={item} />
                      </label>
                    )}
                    <button
                      type="button"
                      onClick={() => remove(item)}
                      aria-label={`${t("remove")}: ${item.text}`}
                      className="flex size-11 items-center justify-center rounded-full text-ink-muted hover:bg-surface-2"
                    >
                      <CloseIcon size={18} />
                    </button>
                  </li>
                ))}
            </ul>
          </section>
        ))
      )}

      {items.length > 0 && (
        <div className="flex flex-wrap gap-2">
          {items.some((i) => i.checked) && (
            <button
              type="button"
              onClick={() => clear(true)}
              className="min-h-11 rounded-card border border-line px-4 font-medium"
            >
              {t("clearChecked")}
            </button>
          )}
          <button
            type="button"
            onClick={() => clear(false)}
            className="min-h-11 rounded-card px-4 font-medium text-danger"
          >
            {t("clearAll")}
          </button>
        </div>
      )}
    </div>
  );
}

function ItemText({ item }: { item: Item }) {
  return (
    <span
      className={cn(
        "transition-colors duration-(--duration-base)",
        item.checked && "text-ink-muted line-through",
      )}
      dir="auto"
    >
      {item.text}
    </span>
  );
}
