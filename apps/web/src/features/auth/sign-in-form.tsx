"use client";

import Link from "next/link";
import { useTranslations } from "next-intl";
import { useActionState } from "react";

import { ActionToast, PasswordField, SubmitButton, TextField } from "@/components/form";

import { signIn } from "./actions";
import { IDLE } from "./form-state";

export function SignInForm({ next }: { next: string }) {
  const t = useTranslations("auth");
  const [state, action] = useActionState(signIn, IDLE);
  return (
    <form action={action} className="flex flex-col gap-5" noValidate>
      <ActionToast state={state} error={state.error ? t(`errors.${state.error}`) : null} />
      <input type="hidden" name="next" value={next} />
      <TextField
        name="login"
        type="text"
        label={t("emailOrUsername")}
        autoComplete="username"
        autoCapitalize="none"
        autoCorrect="off"
        spellCheck={false}
        dir="ltr"
        required
        defaultValue={state.values?.login}
        error={state.fields?.login}
      />
      <PasswordField
        name="password"
        label={t("password")}
        autoComplete="current-password"
        required
        error={state.fields?.password}
      />
      <Link
        href="/forgot-password"
        className="min-h-11 self-start py-2 text-sm font-medium text-accent hover:text-ink"
      >
        {t("forgotLink")}
      </Link>
      <SubmitButton>{t("submitSignIn")}</SubmitButton>
    </form>
  );
}
