"use client";

import { useTranslations } from "next-intl";
import { useState, useTransition } from "react";
import { toast } from "sonner";

import { Button } from "@/components/ui/button";
import type { FormState } from "@/features/auth/form-state";

import type { SetupState } from "./actions";
import { CodeForm } from "./code-form";

/** Groups of four are easier to type into an app than one long string. */
export function groupKey(secret: string): string {
  return secret.replace(/(.{4})(?=.)/g, "$1 ");
}

export function SetupForm({
  start,
  confirm,
}: {
  start: () => Promise<SetupState>;
  confirm: (previous: FormState, form: FormData) => Promise<FormState>;
}) {
  const t = useTranslations("staff");
  const [setup, setSetup] = useState<SetupState>({ status: "idle" });
  const [pending, startTransition] = useTransition();

  const begin = () =>
    startTransition(async () => {
      const next = await start();
      if (next.status === "error") toast.error(t(`errors.${next.error}`), { duration: 8000 });
      setSetup(next);
    });

  if (setup.status !== "ready") {
    return (
      <Button onClick={begin} disabled={pending} aria-disabled={pending} className="w-full">
        {pending ? t("setup.starting") : t("setup.start")}
      </Button>
    );
  }

  const copy = async () => {
    try {
      await navigator.clipboard.writeText(setup.secret);
      toast.success(t("setup.copied"));
    } catch {
      toast.error(t("errors.copy_failed"));
    }
  };

  return (
    <div className="flex flex-col gap-6">
      <ol className="flex list-decimal flex-col gap-4 ps-5">
        <li className="flex flex-col gap-3">
          <p>{t("setup.addKey")}</p>
          <div className="flex flex-wrap items-center gap-2">
            <code
              dir="ltr"
              aria-label={t("setup.keyLabel")}
              className="rounded-card border border-line bg-surface-2 px-4 py-3 font-mono text-lg break-all select-all"
            >
              {groupKey(setup.secret)}
            </code>
            <Button type="button" variant="outline" onClick={copy}>
              {t("setup.copy")}
            </Button>
          </div>
          <p className="text-sm text-ink-muted">
            {t("setup.onPhone")}{" "}
            <a href={setup.uri} className="font-medium text-primary underline underline-offset-4">
              {t("setup.openApp")}
            </a>
          </p>
        </li>
        <li className="flex flex-col gap-3">
          <p>{t("setup.typeCode")}</p>
          <CodeForm action={confirm} submitLabel={t("setup.confirm")} />
        </li>
      </ol>
    </div>
  );
}
