"use client";

import Link from "next/link";
import { useTranslations } from "next-intl";
import { useActionState } from "react";

import { FormAlert, SubmitButton } from "@/components/form";
import { type FormState, IDLE } from "@/features/auth/form-state";

/** Asks before stopping, so a mail scanner that opens the link changes nothing. */
export function UnsubscribeForm({
  token,
  what,
  action,
}: {
  token: string;
  what: "notifications" | "announcements";
  action: (previous: FormState, form: FormData) => Promise<FormState>;
}) {
  const t = useTranslations("unsubscribe");
  const [state, formAction] = useActionState(action, IDLE);
  if (state.status === "done") return <FormAlert tone="success">{t("done")}</FormAlert>;
  if (state.status === "error")
    return (
      <FormAlert tone="error">
        {t("invalid")}{" "}
        <Link href="/settings#notifications" className="font-medium text-accent hover:text-ink">
          {t("settings")}
        </Link>
      </FormAlert>
    );
  return (
    <form action={formAction} className="flex flex-col gap-4">
      <input type="hidden" name="token" value={token} />
      <input type="hidden" name="what" value={what} />
      <p>{t(what)}</p>
      <div className="self-start">
        <SubmitButton>{t("confirm")}</SubmitButton>
      </div>
    </form>
  );
}
