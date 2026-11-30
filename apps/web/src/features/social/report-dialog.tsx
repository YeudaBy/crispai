"use client";

import { unwrap } from "@crispai/api-client";
import { useState } from "react";
import { useTranslations } from "next-intl";

import { browserApi } from "@/lib/api/browser";

import { Dialog } from "./dialog";
import { useSignIn } from "./use-sign-in";
import { FlagIcon } from "@/components/icons";

const REASONS = ["spam", "abuse", "copyright", "dangerous", "nsfw", "other"] as const;
type Target = "recipe" | "comment" | "user" | "cooked_post";

export function ReportButton({
  targetType,
  targetId,
  signedIn,
  className,
}: {
  targetType: Target;
  targetId: string;
  signedIn: boolean;
  className?: string;
}) {
  const t = useTranslations("report");
  const ts = useTranslations("social");
  const signIn = useSignIn();
  const [open, setOpen] = useState(false);
  const [done, setDone] = useState(false);
  const [busy, setBusy] = useState(false);

  async function submit(form: FormData) {
    setBusy(true);
    try {
      const reason = String(form.get("reason") ?? "other") as (typeof REASONS)[number];
      const details = String(form.get("details") ?? "").trim();
      unwrap(
        await browserApi.POST("/v1/reports", {
          body: {
            target_type: targetType,
            target_id: targetId,
            reason,
            ...(details ? { details } : {}),
          },
        }),
      );
      setDone(true);
    } finally {
      setBusy(false);
    }
  }

  return (
    <>
      <button
        type="button"
        onClick={() => (signedIn ? setOpen(true) : signIn())}
        className={
          className ??
          "inline-flex min-h-11 items-center gap-2 rounded-full px-3 text-sm text-ink-muted hover:bg-surface-2"
        }
      >
        <FlagIcon size={18} /> {ts("report")}
      </button>
      {open && (
        <Dialog title={t("title")} onClose={() => setOpen(false)}>
          {done ? (
            <>
              <p role="status">{t("thanks")}</p>
              <button
                type="button"
                className="min-h-11 rounded-full border border-line px-4 font-semibold"
                onClick={() => setOpen(false)}
              >
                {t("cancel")}
              </button>
            </>
          ) : (
            <form action={submit} className="flex flex-col gap-4">
              <fieldset className="flex flex-col gap-2">
                <legend className="mb-1 font-semibold">{t("reason")}</legend>
                {REASONS.map((r, i) => (
                  <label key={r} className="flex min-h-11 items-center gap-3">
                    <input type="radio" name="reason" value={r} defaultChecked={i === 0} />
                    {t(r)}
                  </label>
                ))}
              </fieldset>
              <label className="flex flex-col gap-1 font-semibold">
                {t("details")}
                <textarea
                  name="details"
                  maxLength={2000}
                  rows={3}
                  className="rounded-xl border border-line bg-bg p-3 font-normal"
                />
              </label>
              <div className="flex gap-2">
                <button
                  type="submit"
                  disabled={busy}
                  className="min-h-11 rounded-full bg-accent px-5 font-semibold text-accent-ink disabled:opacity-60"
                >
                  {t("submit")}
                </button>
                <button
                  type="button"
                  onClick={() => setOpen(false)}
                  className="min-h-11 rounded-full px-4 font-semibold"
                >
                  {t("cancel")}
                </button>
              </div>
            </form>
          )}
        </Dialog>
      )}
    </>
  );
}
