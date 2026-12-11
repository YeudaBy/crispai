"use client";

import { useTranslations } from "next-intl";
import { useActionState, useEffect, useRef } from "react";

import { ActionToast, PasswordField, SubmitButton } from "@/components/form";
import { IDLE } from "@/features/auth/form-state";

import { changePassword } from "./actions";

/** Change the password, with the current one as a check. Cleared after it is saved. */
export function PasswordForm() {
  const t = useTranslations("settings");
  const tAuth = useTranslations("auth");
  const [state, action] = useActionState(changePassword, IDLE);
  const form = useRef<HTMLFormElement>(null);

  useEffect(() => {
    if (state.status === "done") form.current?.reset();
  }, [state]);

  return (
    <form ref={form} action={action} className="flex flex-col gap-4" noValidate>
      <ActionToast
        state={state}
        error={state.error ? tAuth(`errors.${state.error}`) : null}
        success={state.status === "done" ? t("passwordChanged") : null}
      />
      <PasswordField
        name="current_password"
        label={t("currentPassword")}
        autoComplete="current-password"
        required
        error={state.fields?.current_password}
      />
      <PasswordField
        name="new_password"
        label={tAuth("newPassword")}
        hint={tAuth("passwordHint")}
        autoComplete="new-password"
        required
        minLength={10}
        error={state.fields?.new_password}
      />
      <div className="self-start">
        <SubmitButton>{t("changePassword")}</SubmitButton>
      </div>
    </form>
  );
}
