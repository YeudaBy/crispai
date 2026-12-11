"use client";

import { useTranslations } from "next-intl";
import { useActionState, useId } from "react";

import { ActionToast, SubmitButton } from "@/components/form";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { type FormState, IDLE } from "@/features/auth/form-state";

type Action = (previous: FormState, form: FormData) => Promise<FormState>;

/** The six-digit code from the authenticator app. */
export function CodeForm({ action, submitLabel }: { action: Action; submitLabel: string }) {
  const t = useTranslations("staff");
  const id = useId();
  const [state, formAction] = useActionState(action, IDLE);
  const fieldError = state.fields?.code;
  return (
    <form action={formAction} className="flex flex-col gap-4" noValidate>
      <ActionToast state={state} error={state.error ? t(`errors.${state.error}`) : null} />
      <div className="flex flex-col gap-1.5">
        <Label htmlFor={id}>{t("code.label")}</Label>
        <Input
          id={id}
          name="code"
          dir="ltr"
          inputMode="numeric"
          autoComplete="one-time-code"
          pattern="[0-9 ]*"
          maxLength={12}
          required
          autoFocus
          className="text-center font-mono text-2xl tracking-[0.3em]"
          aria-invalid={fieldError ? true : undefined}
          aria-describedby={`${id}-${fieldError ? "error" : "hint"}`}
        />
        {fieldError ? (
          <p id={`${id}-error`} className="text-sm font-medium text-danger">
            {t(`errors.${fieldError}`)}
          </p>
        ) : (
          <p id={`${id}-hint`} className="text-sm text-ink-muted">
            {t("code.hint")}
          </p>
        )}
      </div>
      <SubmitButton>{submitLabel}</SubmitButton>
    </form>
  );
}
