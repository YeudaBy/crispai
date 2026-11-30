"use client";

import { useTranslations } from "next-intl";
import { type InputHTMLAttributes, type ReactNode, useId, useState } from "react";
import { useFormStatus } from "react-dom";

const inputClass =
  "min-h-12 w-full rounded-xl border border-line bg-surface px-4 text-lg text-ink placeholder:text-ink-muted aria-[invalid=true]:border-danger";

interface FieldProps extends Omit<InputHTMLAttributes<HTMLInputElement>, "id" | "className"> {
  name: string;
  label: string;
  hint?: string;
  /** Message key under `auth.errors`. */
  error?: string | undefined;
}

function FieldShell({
  id,
  label,
  hint,
  error,
  children,
}: {
  id: string;
  label: string;
  hint?: string | undefined;
  error?: string | undefined;
  children: ReactNode;
}) {
  const t = useTranslations("auth.errors");
  return (
    <div className="flex flex-col gap-1.5">
      <label htmlFor={id} className="font-semibold">
        {label}
      </label>
      {children}
      {hint && !error ? (
        <p id={`${id}-hint`} className="text-sm text-ink-muted">
          {hint}
        </p>
      ) : null}
      {error ? (
        <p id={`${id}-error`} className="text-sm font-semibold text-danger">
          {t(error)}
        </p>
      ) : null}
    </div>
  );
}

function describedBy(id: string, hint?: string, error?: string) {
  if (error) return `${id}-error`;
  if (hint) return `${id}-hint`;
  return undefined;
}

export function TextField({ label, hint, error, ...input }: FieldProps) {
  const id = useId();
  return (
    <FieldShell id={id} label={label} hint={hint} error={error}>
      <input
        id={id}
        className={inputClass}
        aria-invalid={error ? true : undefined}
        aria-describedby={describedBy(id, hint, error)}
        {...input}
      />
    </FieldShell>
  );
}

export function PasswordField({ label, hint, error, ...input }: FieldProps) {
  const id = useId();
  const t = useTranslations("auth");
  const [visible, setVisible] = useState(false);
  return (
    <FieldShell id={id} label={label} hint={hint} error={error}>
      <div className="relative">
        <input
          id={id}
          type={visible ? "text" : "password"}
          dir="ltr"
          className={`${inputClass} ps-24`}
          aria-invalid={error ? true : undefined}
          aria-describedby={describedBy(id, hint, error)}
          {...input}
        />
        <button
          type="button"
          onClick={() => setVisible((v) => !v)}
          aria-pressed={visible}
          className="absolute inset-y-0 end-0 min-w-11 px-3 text-sm font-semibold text-accent underline"
        >
          {visible ? t("hidePassword") : t("showPassword")}
        </button>
      </div>
    </FieldShell>
  );
}

export function SubmitButton({ children }: { children: ReactNode }) {
  const { pending } = useFormStatus();
  const t = useTranslations("auth");
  return (
    <button
      type="submit"
      disabled={pending}
      aria-disabled={pending}
      className="min-h-12 w-full rounded-full bg-accent px-6 text-lg font-bold text-accent-ink shadow-sm hover:opacity-90 disabled:opacity-60"
    >
      {pending ? t("submitting") : children}
    </button>
  );
}

/** Form-level message. `role="alert"` so screen readers hear errors right after submitting. */
export function FormAlert({ tone, children }: { tone: "error" | "success"; children: ReactNode }) {
  return (
    <div
      role={tone === "error" ? "alert" : "status"}
      className={
        tone === "error"
          ? "rounded-xl border border-danger bg-surface p-3 font-semibold text-danger"
          : "rounded-xl bg-fresh-soft p-3 font-semibold text-ink"
      }
    >
      {children}
    </div>
  );
}
