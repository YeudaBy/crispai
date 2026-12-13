"use client";

import { useState } from "react";
import { useTranslations } from "next-intl";

import { ChipSelect } from "@/components/chip-select";
import { ClockIcon } from "@/components/icons";
import { MinutesSlider } from "@/components/minutes-slider";
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover";
import { useDuration } from "@/lib/use-duration";

import { STEP_TIME_KINDS, type StepTime, type StepTimeKind } from "./model";

/**
 * The author's own time for one step: a pill that opens a slider for the minutes and a choice of
 * what they count towards (hands-on work, cooking or baking, or waiting). Moving the slider to
 * zero removes the time.
 */
export function StepTimeControl({
  name,
  value,
  onChange,
}: {
  /** The step's accessible name ("שלב 2"). */
  name: string;
  value: StepTime | undefined;
  onChange: (time: StepTime | null) => void;
}) {
  const t = useTranslations("editor");
  const duration = useDuration();
  const [kind, setKind] = useState<StepTimeKind>(value?.kind ?? "prep");
  const shown = value?.kind ?? kind;
  return (
    <Popover>
      <PopoverTrigger
        aria-label={t("stepTimeFor", { name })}
        className="inline-flex min-h-11 items-center gap-1.5 rounded-full border border-dashed border-line px-3 text-sm font-medium text-ink-soft outline-none hover:border-ink-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring data-[set=true]:border-solid data-[set=true]:border-primary data-[set=true]:bg-accent-soft data-[set=true]:text-foreground"
        data-set={value ? "true" : "false"}
      >
        <ClockIcon size={16} />
        {value
          ? t("stepTimeValue", {
              time: duration.minutes(value.minutes),
              kind: t(`time_${value.kind}`),
            })
          : t("addStepTime")}
      </PopoverTrigger>
      <PopoverContent className="flex w-80 flex-col gap-4">
        <MinutesSlider
          label={t("stepTime")}
          noneLabel={t("noStepTime")}
          value={value?.minutes ?? 0}
          onChange={(minutes) => onChange(minutes ? { minutes, kind: shown } : null)}
        />
        <ChipSelect
          legend={t("stepTimeKind")}
          legendClassName="text-sm"
          options={STEP_TIME_KINDS.map((k) => ({ value: k, label: t(`time_${k}`) }))}
          value={[shown]}
          // One pick, and always one: tapping the picked chip keeps it.
          onChange={(v) => {
            const next = (v.at(-1) ?? shown) as StepTimeKind;
            setKind(next);
            if (value) onChange({ ...value, kind: next });
          }}
        />
      </PopoverContent>
    </Popover>
  );
}
