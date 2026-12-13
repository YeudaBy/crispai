"use client";

import { useTranslations } from "next-intl";
import { useState } from "react";

import { MinusIcon, PlusIcon } from "@/components/icons";
import { Button } from "@/components/ui/button";

import {
  clampServings,
  DEMO_BASE_SERVINGS,
  DEMO_INGREDIENTS,
  DEMO_MAX_SERVINGS,
  DEMO_MIN_SERVINGS,
  demoLine,
} from "./demo";

/** The servings scaler from the recipe page, on a short ingredient list a visitor can play with. */
export function ServingsDemo() {
  const t = useTranslations("about.scale");
  const [servings, setServings] = useState(DEMO_BASE_SERVINGS);
  const change = (by: number) => setServings((s) => clampServings(s + by));

  return (
    <section aria-label={t("demoLabel")} className="flex flex-col gap-5">
      <div className="flex items-center gap-3">
        <h3 className="text-lg font-medium">{t("ingredients")}</h3>
        <div className="ms-auto flex items-center gap-1 rounded-full border border-line bg-bg p-1">
          <Button
            variant="ghost"
            size="icon"
            className="rounded-full"
            aria-label={t("less")}
            disabled={servings <= DEMO_MIN_SERVINGS}
            onClick={() => change(-1)}
          >
            <MinusIcon />
          </Button>
          <output
            aria-live="polite"
            className="min-w-[4.5rem] text-center font-medium tabular-nums"
          >
            {t("servings", { count: servings })}
          </output>
          <Button
            variant="ghost"
            size="icon"
            className="rounded-full"
            aria-label={t("more")}
            disabled={servings >= DEMO_MAX_SERVINGS}
            onClick={() => change(1)}
          >
            <PlusIcon />
          </Button>
        </div>
      </div>
      <ul className="flex flex-col divide-y divide-line">
        {DEMO_INGREDIENTS.map((item) => {
          const line = demoLine(item, servings);
          return (
            <li key={item.name} className="flex items-center gap-3 py-2.5">
              <span aria-hidden className="size-1.5 shrink-0 rounded-full bg-leaf" />
              <span key={line} className="animate-fade-in tabular-nums">
                {line}
              </span>
            </li>
          );
        })}
      </ul>
    </section>
  );
}
