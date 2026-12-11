"use client";

import { useTranslations } from "next-intl";
import { MinusIcon, PlusIcon } from "@/components/icons";
import { Input } from "@/components/ui/input";

const MIN = 1;
const MAX = 100;

export function ServingsControl({
  value,
  unit,
  onChange,
}: {
  value: number;
  unit: string;
  onChange: (value: number) => void;
}) {
  const t = useTranslations("recipe");
  const clamp = (n: number) => Math.min(MAX, Math.max(MIN, n));
  const step =
    "inline-flex size-11 items-center justify-center rounded-full border border-line text-xl font-medium hover:bg-surface-2 disabled:opacity-40";
  return (
    <div className="flex items-center gap-2" role="group" aria-label={t("servings")}>
      <button
        type="button"
        className={step}
        onClick={() => onChange(clamp(value - 1))}
        disabled={value <= MIN}
        aria-label={t("decreaseServings")}
      >
        <MinusIcon />
      </button>
      <label className="flex items-center gap-2">
        <span className="sr-only">{t("servings")}</span>
        <Input
          type="number"
          inputMode="numeric"
          min={MIN}
          max={MAX}
          value={value}
          onChange={(e) => {
            const n = Number(e.target.value);
            if (Number.isFinite(n) && n >= MIN) onChange(clamp(Math.round(n)));
          }}
          className="h-11 w-16 px-1 text-center text-lg font-medium tabular-nums"
        />
        <span className="text-ink-muted">{unit}</span>
      </label>
      <button
        type="button"
        className={step}
        onClick={() => onChange(clamp(value + 1))}
        disabled={value >= MAX}
        aria-label={t("increaseServings")}
      >
        <PlusIcon />
      </button>
    </div>
  );
}
