"use client";

import { useTranslations } from "next-intl";
import { type ChangeEvent, useActionState, useId, useRef } from "react";

import { ActionToast, SubmitButton } from "@/components/form";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { type FormState, IDLE } from "@/features/auth/form-state";

type Action = (previous: FormState, form: FormData) => Promise<FormState>;

/** Digits in a code from the authenticator app. */
export const CODE_DIGITS = 6;

/**
 * The six-digit code from the authenticator app. The form sends itself as soon as the sixth
 * digit is typed or pasted; the button stays for keyboards and screen readers.
 */
export function CodeForm({ action, submitLabel }: { action: Action; submitLabel: string }) {
  const t = useTranslations("staff");
  const id = useId();
  const [state, formAction, pending] = useActionState(action, IDLE);
  const form = useRef<HTMLFormElement>(null);
  // The digits last sent on their own, so a wrong code is not sent again until it changes.
  const sent = useRef("");
  const fieldError = state.fields?.code;

  function onChange(event: ChangeEvent<HTMLInputElement>) {
    const digits = event.target.value.replace(/\D/g, "");
    if (digits.length !== CODE_DIGITS || digits === sent.current || pending) return;
    sent.current = digits;
    form.current?.requestSubmit();
  }

  return (
    <form ref={form} action={formAction} className="flex flex-col gap-4" noValidate>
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
          onChange={onChange}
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
