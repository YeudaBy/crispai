"use client";

import { unwrap } from "@crispai/api-client";
import { useState } from "react";
import { useTranslations } from "next-intl";

import { browserApi } from "@/lib/api/browser";

import { Button } from "@/components/ui/button";
import { Checkbox } from "@/components/ui/checkbox";
import { Label } from "@/components/ui/label";
import { RadioGroup, RadioGroupItem } from "@/components/ui/radio-group";
import { Textarea } from "@/components/ui/textarea";

import { Dialog } from "./dialog";
import { useSignIn } from "./use-sign-in";
import { FlagIcon } from "@/components/icons";

const REASONS = [
  "spam",
  "abuse",
  "copyright",
  "dangerous",
  "nsfw",
  "impersonation",
  "other",
] as const;
/** Pretending to be someone else is about an account, not a single post. */
const reasonsFor = (target: Target) =>
  REASONS.filter((r) => r !== "impersonation" || target === "user");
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
  const ts = useTranslations("social");
  const signIn = useSignIn();
  const [open, setOpen] = useState(false);
  return (
    <>
      <Button
        type="button"
        variant="ghost"
        size="sm"
        onClick={() => (signedIn ? setOpen(true) : signIn())}
        className={className ?? "font-normal text-muted-foreground"}
      >
        <FlagIcon size={18} /> {ts("report")}
      </Button>
      {open && (
        <ReportDialog targetType={targetType} targetId={targetId} onClose={() => setOpen(false)} />
      )}
    </>
  );
}

/** The report form in a dialog. Render it when it should be open; it closes through onClose. */
export function ReportDialog({
  targetType,
  targetId,
  onClose,
}: {
  targetType: Target;
  targetId: string;
  onClose: () => void;
}) {
  const t = useTranslations("report");
  const [done, setDone] = useState(false);
  const [busy, setBusy] = useState(false);

  async function submit(form: FormData) {
    setBusy(true);
    try {
      const reason = String(form.get("reason") ?? "other") as (typeof REASONS)[number];
      const details = String(form.get("details") ?? "").trim();
      const urgent = form.get("urgent") === "on";
      unwrap(
        await browserApi.POST("/v1/reports", {
          body: {
            target_type: targetType,
            target_id: targetId,
            reason,
            ...(details ? { details } : {}),
            urgent,
          },
        }),
      );
      setDone(true);
    } finally {
      setBusy(false);
    }
  }

  return (
    <Dialog title={t("title")} onClose={onClose}>
      {done ? (
        <>
          <p role="status">{t("thanks")}</p>
          <Button type="button" variant="outline" className="justify-self-start" onClick={onClose}>
            {t("cancel")}
          </Button>
        </>
      ) : (
        <form action={submit} className="flex flex-col gap-4">
          <div role="group" aria-labelledby="report-reason" className="flex flex-col gap-1">
            <p id="report-reason" className="font-medium">
              {t("reason")}
            </p>
            <RadioGroup name="reason" defaultValue={REASONS[0]} aria-labelledby="report-reason">
              {reasonsFor(targetType).map((r) => (
                <Label key={r} className="min-h-11 cursor-pointer gap-3 font-normal">
                  <RadioGroupItem value={r} />
                  {t(r)}
                </Label>
              ))}
            </RadioGroup>
          </div>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="report-details">{t("details")}</Label>
            <Textarea id="report-details" name="details" maxLength={2000} rows={3} />
          </div>
          <Label className="min-h-11 cursor-pointer items-start gap-3 font-normal">
            <Checkbox name="urgent" aria-describedby="report-urgent-hint" className="mt-0.5" />
            <span className="flex flex-col gap-0.5">
              <span className="font-medium">{t("urgent")}</span>
              <span id="report-urgent-hint" className="text-sm text-muted-foreground">
                {t("urgentHint")}
              </span>
            </span>
          </Label>
          <div className="flex gap-2">
            <Button type="submit" disabled={busy}>
              {t("submit")}
            </Button>
            <Button type="button" variant="ghost" onClick={onClose}>
              {t("cancel")}
            </Button>
          </div>
        </form>
      )}
    </Dialog>
  );
}
