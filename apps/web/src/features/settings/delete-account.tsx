"use client";

import { useTranslations } from "next-intl";
import { useActionState, useId, useState } from "react";
import { useFormStatus } from "react-dom";

import { FormAlert } from "@/components/form";
import { IDLE } from "@/features/auth/form-state";

import { deleteAccount } from "./actions";

function ConfirmButton() {
  const { pending } = useFormStatus();
  const t = useTranslations("settings");
  return (
    <button
      type="submit"
      disabled={pending}
      aria-disabled={pending}
      className="min-h-12 rounded-full border-2 border-danger bg-surface px-5 font-bold text-danger hover:bg-surface-2 disabled:opacity-60"
    >
      {pending ? t("deletingAccount") : t("deleteAccountConfirm")}
    </button>
  );
}

/** Deleting the account takes two presses: one opens the explanation, the second deletes. */
export function DeleteAccount() {
  const t = useTranslations("settings");
  const [open, setOpen] = useState(false);
  const [state, action] = useActionState(deleteAccount, IDLE);
  const panelId = useId();
  if (!open) {
    return (
      <button
        type="button"
        aria-expanded={false}
        aria-controls={panelId}
        onClick={() => setOpen(true)}
        className="min-h-12 self-start rounded-full border border-danger px-5 font-semibold text-danger hover:bg-surface-2"
      >
        {t("deleteAccount")}
      </button>
    );
  }
  return (
    <form
      id={panelId}
      action={action}
      className="flex flex-col gap-3 rounded-card border border-danger bg-surface p-5"
    >
      <p className="font-semibold">{t("deleteAccountTitle")}</p>
      <p className="text-ink-muted">{t("deleteAccountBody")}</p>
      {state.error ? <FormAlert tone="error">{t("deleteAccountFailed")}</FormAlert> : null}
      <div className="flex flex-wrap gap-3">
        <ConfirmButton />
        <button
          type="button"
          onClick={() => setOpen(false)}
          className="min-h-12 rounded-full border border-line px-5 font-semibold hover:bg-surface-2"
        >
          {t("cancel")}
        </button>
      </div>
    </form>
  );
}
