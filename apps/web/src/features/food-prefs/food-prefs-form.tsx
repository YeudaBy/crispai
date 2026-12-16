"use client";

import type { Schemas } from "@crispai/api-client";
import { useTranslations } from "next-intl";
import { useActionState, useState } from "react";

import { ActionToast, SubmitButton } from "@/components/form";
import { Switch } from "@/components/ui/switch";
import { type FormState, IDLE } from "@/features/auth/form-state";

import {
  allergenEnabled,
  DEFAULT_KOSHER,
  DIETS,
  type FoodPreferences,
  KOSHER,
  type Kosher,
} from "./model";

type Allergen = Schemas["AllergenInfo"];
type Action = (previous: FormState, form: FormData) => Promise<FormState>;

const chip =
  "inline-flex min-h-11 cursor-pointer items-center rounded-full border border-line bg-surface px-4 text-sm font-medium text-ink transition-colors select-none hover:border-ink-muted has-[:checked]:border-accent has-[:checked]:bg-accent-soft has-[:checked]:text-accent has-[:disabled]:cursor-not-allowed has-[:disabled]:opacity-40 has-[:focus-visible]:ring-2 has-[:focus-visible]:ring-focus";

/**
 * What doesn't go on your plate: diet, kosher and allergens, as chips. The same form serves the
 * sign-up step (with a skip) and settings (with the hide switch). Nothing here is required.
 */
export function FoodPrefsForm({
  mode,
  initial,
  allergens,
  next,
  action,
  skipAction,
}: {
  mode: "welcome" | "settings";
  initial: FoodPreferences | null;
  allergens: Allergen[];
  next?: string;
  action: Action;
  skipAction?: Action;
}) {
  const t = useTranslations("foodPrefs");
  const [state, formAction] = useActionState(action, IDLE);
  const [skipState, skipFormAction] = useActionState(skipAction ?? action, IDLE);
  // New people start at "keeps kosher"; anyone who already answered sees what they chose.
  const [kosher, setKosher] = useState<Kosher>(initial?.asked_at ? initial.kosher : DEFAULT_KOSHER);
  const chosen = new Set(initial?.allergens ?? []);
  const failed = state.status === "error" || skipState.status === "error";
  return (
    <div className="flex flex-col gap-3">
      <form action={formAction} className="flex flex-col gap-6">
        <ActionToast
          state={state}
          error={failed ? t("saveFailed") : null}
          success={mode === "settings" && state.status === "done" ? t("saved") : null}
        />
        {next ? <input type="hidden" name="next" value={next} /> : null}

        <fieldset className="flex flex-col gap-2">
          <legend className="mb-2 text-lg font-medium">{t("diet.title")}</legend>
          <div className="flex flex-wrap gap-2">
            {DIETS.map((value) => (
              <label key={value} className={chip}>
                <input
                  type="radio"
                  name="diet"
                  value={value}
                  defaultChecked={(initial?.diet ?? "omnivore") === value}
                  className="sr-only"
                />
                {t(`diet.${value}`)}
              </label>
            ))}
          </div>
        </fieldset>

        <fieldset className="flex flex-col gap-2">
          <legend className="mb-2 text-lg font-medium">{t("kosher.title")}</legend>
          <div className="flex flex-wrap gap-2">
            {KOSHER.map((value) => (
              <label key={value} className={chip}>
                <input
                  type="radio"
                  name="kosher"
                  value={value}
                  checked={kosher === value}
                  onChange={() => setKosher(value)}
                  className="sr-only"
                />
                {t(`kosher.${value}`)}
              </label>
            ))}
          </div>
        </fieldset>

        <fieldset className="flex flex-col gap-2" aria-describedby="food-allergens-hint">
          <legend className="text-lg font-medium">{t("allergensTitle")}</legend>
          <p id="food-allergens-hint" className="mb-1 text-sm text-ink-muted">
            {kosher === "none" ? t("allergensHint") : t("allergensHintKosher")}
          </p>
          <div className="flex flex-wrap gap-2">
            {allergens.map((item) => {
              const enabled = allergenEnabled(item.code, kosher);
              return (
                <label key={item.code} className={chip}>
                  <input
                    type="checkbox"
                    name="allergens"
                    value={item.code}
                    defaultChecked={chosen.has(item.code)}
                    disabled={!enabled}
                    className="sr-only"
                  />
                  {item.name}
                </label>
              );
            })}
          </div>
        </fieldset>

        {mode === "settings" ? (
          <label className="flex min-h-11 cursor-pointer items-center justify-between gap-4 rounded-card border border-line bg-surface px-4 py-3">
            <span className="flex flex-col gap-0.5">
              <span className="font-medium">{t("hide.title")}</span>
              <span className="text-sm text-ink-muted">{t("hide.hint")}</span>
            </span>
            <Switch name="hide_unsuitable" defaultChecked={initial?.hide_unsuitable ?? false} />
          </label>
        ) : null}

        <p className="text-xs text-ink-muted">{t("disclaimer")}</p>
        <SubmitButton>{mode === "welcome" ? t("saveAndContinue") : t("save")}</SubmitButton>
      </form>
      {skipAction ? (
        <form action={skipFormAction}>
          {next ? <input type="hidden" name="next" value={next} /> : null}
          <button
            type="submit"
            className="inline-flex min-h-11 w-full items-center justify-center rounded-full font-medium text-accent outline-none hover:text-ink focus-visible:ring-2 focus-visible:ring-focus"
          >
            {t("skip")}
          </button>
        </form>
      ) : null}
    </div>
  );
}
