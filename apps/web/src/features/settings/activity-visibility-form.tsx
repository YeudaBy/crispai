"use client";

import { useTranslations } from "next-intl";
import { useActionState } from "react";

import { ActionToast, SubmitButton } from "@/components/form";
import { Label } from "@/components/ui/label";
import { RadioGroup, RadioGroupItem } from "@/components/ui/radio-group";
import { type FormState, IDLE } from "@/features/auth/form-state";

import { ACTIVITY_VISIBILITIES, type ActivityVisibility } from "./activity-visibility";

/**
 * Who sees what you cook, publish and comment in the activity feed. Takes its action as a prop
 * so a sign-up preferences page can save it the same way the account settings do.
 */
export function ActivityVisibilityForm({
  value,
  action: save,
}: {
  value: ActivityVisibility;
  action: (previous: FormState, form: FormData) => Promise<FormState>;
}) {
  const t = useTranslations("settings");
  const tAuth = useTranslations("auth");
  const [state, action] = useActionState(save, IDLE);
  return (
    <form action={action} className="flex flex-col gap-3">
      <ActionToast
        state={state}
        error={state.error ? tAuth(`errors.${state.error}`) : null}
        success={state.status === "done" ? t("saved") : null}
      />
      <div role="group" aria-labelledby="visibility-label" className="flex flex-col gap-2">
        <h2 id="visibility-label" className="text-lg font-medium">
          {t("activityVisibility")}
        </h2>
        <p id="visibility-hint" className="text-sm text-muted-foreground">
          {t("activityVisibilityHint")}
        </p>
        <RadioGroup
          name="activity_visibility"
          defaultValue={value}
          aria-labelledby="visibility-label"
          aria-describedby="visibility-hint"
          className="gap-2"
        >
          {ACTIVITY_VISIBILITIES.map((option) => (
            <Label
              key={option}
              className="min-h-11 cursor-pointer items-start gap-3 rounded-card border border-border bg-card px-4 py-3 font-normal transition-colors has-[[data-state=checked]]:border-primary has-[[data-state=checked]]:bg-accent-soft"
            >
              <RadioGroupItem value={option} className="mt-0.5" />
              <span className="flex flex-col gap-0.5">
                <span className="font-medium">{t(`visibility.${option}`)}</span>
                <span className="text-sm text-muted-foreground">
                  {t(`visibility.${option}Hint`)}
                </span>
              </span>
            </Label>
          ))}
        </RadioGroup>
      </div>
      <div className="self-start">
        <SubmitButton>{t("saveVisibility")}</SubmitButton>
      </div>
    </form>
  );
}
