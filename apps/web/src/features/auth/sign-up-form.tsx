"use client";

import { useTranslations } from "next-intl";
import { useActionState } from "react";

import { FormAlert, PasswordField, SubmitButton, TextField } from "@/components/form";

import { signUp } from "./actions";
import { IDLE } from "./form-state";

export function SignUpForm({ next }: { next: string }) {
  const t = useTranslations("auth");
  const [state, action] = useActionState(signUp, IDLE);
  return (
    <form action={action} className="flex flex-col gap-5" noValidate>
      {state.error ? <FormAlert tone="error">{t(`errors.${state.error}`)}</FormAlert> : null}
      <input type="hidden" name="next" value={next} />
      <TextField
        name="display_name"
        label={t("displayName")}
        hint={t("displayNameHint")}
        autoComplete="name"
        required
        maxLength={60}
        defaultValue={state.values?.display_name}
        error={state.fields?.display_name}
      />
      <TextField
        name="email"
        type="email"
        label={t("email")}
        autoComplete="email"
        dir="ltr"
        required
        defaultValue={state.values?.email}
        error={state.fields?.email}
      />
      <PasswordField
        name="password"
        label={t("password")}
        hint={t("passwordHint")}
        autoComplete="new-password"
        required
        minLength={10}
        error={state.fields?.password}
      />
      <SubmitButton>{t("submitSignUp")}</SubmitButton>
    </form>
  );
}
