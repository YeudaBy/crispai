"use client";

import { useTranslations } from "next-intl";
import { useActionState } from "react";

import { Button } from "@/components/ui/button";

import { resendVerification } from "./actions";
import { IDLE } from "./form-state";

/** Shown to signed-in users who have not confirmed their email yet. */
export function VerifyBanner() {
  const t = useTranslations("auth");
  const [state, action, pending] = useActionState(resendVerification, IDLE);
  return (
    <div className="border-b border-line bg-accent-soft print:hidden">
      <div className="mx-auto flex max-w-6xl flex-wrap items-center gap-x-4 gap-y-1 px-4 py-2 text-sm">
        <p>{t("verifyBanner")}</p>
        <p role="status" className="font-medium">
          {state.status === "done" ? t("verifyResent") : null}
          {state.status === "error" && state.error ? t(`errors.${state.error}`) : null}
        </p>
        {state.status === "done" ? null : (
          <form action={action}>
            <Button
              type="submit"
              variant="link"
              size="sm"
              disabled={pending}
              className="px-0 text-foreground"
            >
              {t("verifyResend")}
            </Button>
          </form>
        )}
      </div>
    </div>
  );
}
