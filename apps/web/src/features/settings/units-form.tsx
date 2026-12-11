"use client";

import type { Me } from "@crispai/api-client";
import { useTranslations } from "next-intl";
import { useActionState } from "react";

import { ActionToast, SubmitButton } from "@/components/form";
import { Label } from "@/components/ui/label";
import { RadioGroup, RadioGroupItem } from "@/components/ui/radio-group";
import { IDLE } from "@/features/auth/form-state";

import { saveUnits } from "./actions";

/** Metric or imperial: how quantities in recipes are shown. */
export function UnitsForm({ system }: { system: Me["measurement_system"] }) {
  const t = useTranslations("settings");
  const tAuth = useTranslations("auth");
  const [state, action] = useActionState(saveUnits, IDLE);
  return (
    <form action={action} className="flex flex-col gap-3">
      <ActionToast
        state={state}
        error={state.error ? tAuth(`errors.${state.error}`) : null}
        success={state.status === "done" ? t("saved") : null}
      />
      <div role="group" aria-labelledby="units-label" className="flex flex-col gap-2">
        <h2 id="units-label" className="text-lg font-medium">
          {t("units")}
        </h2>
        <p className="text-sm text-muted-foreground">{t("unitsHint")}</p>
        <RadioGroup
          name="measurement_system"
          defaultValue={system}
          aria-labelledby="units-label"
          className="gap-2"
        >
          {(["metric", "imperial"] as const).map((value) => (
            <Label
              key={value}
              className="min-h-11 cursor-pointer gap-3 rounded-card border border-border bg-card px-4 font-normal transition-colors has-[[data-state=checked]]:border-primary has-[[data-state=checked]]:bg-accent-soft"
            >
              <RadioGroupItem value={value} />
              {t(value)}
            </Label>
          ))}
        </RadioGroup>
      </div>
      <div className="self-start">
        <SubmitButton>{t("save")}</SubmitButton>
      </div>
    </form>
  );
}
