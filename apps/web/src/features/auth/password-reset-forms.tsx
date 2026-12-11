"use client";

import Link from "next/link";
import { useTranslations } from "next-intl";
import { useActionState } from "react";

import { ActionToast, FormAlert, PasswordField, SubmitButton, TextField } from "@/components/form";

import { requestPasswordReset, resetPassword } from "./actions";
import { IDLE } from "./form-state";

export function ForgotPasswordForm() {
  const t = useTranslations("auth");
  const [state, action] = useActionState(requestPasswordReset, IDLE);
  if (state.status === "done") return <FormAlert tone="success">{t("forgotSent")}</FormAlert>;
  return (
    <form action={action} className="flex flex-col gap-5" noValidate>
      <ActionToast state={state} error={state.error ? t(`errors.${state.error}`) : null} />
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
      <SubmitButton>{t("forgotSubmit")}</SubmitButton>
    </form>
  );
}

export function ResetPasswordForm({ token }: { token: string }) {
  const t = useTranslations("auth");
  const [state, action] = useActionState(resetPassword, IDLE);
  return (
    <form action={action} className="flex flex-col gap-5" noValidate>
      {state.error ? (
        <FormAlert tone="error">
          {t(`errors.${state.error}`)}{" "}
          {state.error === "invalid_token" ? (
            <Link href="/forgot-password" className="font-medium text-accent hover:text-ink">
              {t("requestNewLink")}
            </Link>
          ) : null}
        </FormAlert>
      ) : null}
      <input type="hidden" name="token" value={token} />
      <PasswordField
        name="password"
        label={t("newPassword")}
        hint={t("passwordHint")}
        autoComplete="new-password"
        required
        minLength={10}
        error={state.fields?.password}
      />
      <SubmitButton>{t("resetSubmit")}</SubmitButton>
    </form>
  );
}
