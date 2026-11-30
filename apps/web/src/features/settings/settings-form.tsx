"use client";

import type { Me } from "@crispai/api-client";
import { useTranslations } from "next-intl";
import { useActionState } from "react";

import { FormAlert, SubmitButton, TextField } from "@/components/form";
import { IDLE } from "@/features/auth/form-state";

import { saveSettings } from "./actions";

export function SettingsForm({ me }: { me: Me }) {
  const t = useTranslations("settings");
  const tAuth = useTranslations("auth");
  const [state, action] = useActionState(saveSettings, IDLE);
  return (
    <form action={action} className="flex flex-col gap-6" noValidate>
      {state.status === "done" ? <FormAlert tone="success">{t("saved")}</FormAlert> : null}
      {state.error ? <FormAlert tone="error">{tAuth(`errors.${state.error}`)}</FormAlert> : null}
      <TextField
        name="display_name"
        label={tAuth("displayName")}
        hint={tAuth("displayNameHint")}
        autoComplete="name"
        required
        maxLength={60}
        defaultValue={state.values?.display_name ?? me.display_name}
        error={state.fields?.display_name}
      />
      <fieldset className="flex flex-col gap-2">
        <legend className="font-semibold">{t("units")}</legend>
        <p className="text-sm text-ink-muted">{t("unitsHint")}</p>
        {(["metric", "imperial"] as const).map((system) => (
          <label
            key={system}
            className="flex min-h-12 cursor-pointer items-center gap-3 rounded-xl border border-line bg-surface px-4 has-[:checked]:border-accent has-[:checked]:bg-accent-soft"
          >
            <input
              type="radio"
              name="measurement_system"
              value={system}
              defaultChecked={me.measurement_system === system}
              className="size-5 accent-[var(--accent)]"
            />
            {t(system)}
          </label>
        ))}
      </fieldset>
      <SubmitButton>{t("save")}</SubmitButton>
    </form>
  );
}
