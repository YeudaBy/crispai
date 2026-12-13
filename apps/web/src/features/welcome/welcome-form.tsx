"use client";

import type { Me } from "@crispai/api-client";
import Link from "next/link";
import { useTranslations } from "next-intl";
import { useActionState } from "react";

import { ActionToast, SubmitButton } from "@/components/form";
import { Checkbox } from "@/components/ui/checkbox";
import { Label } from "@/components/ui/label";
import { RadioGroup, RadioGroupItem } from "@/components/ui/radio-group";
import { type FormState, IDLE } from "@/features/auth/form-state";
import { PushSwitch } from "@/features/notifications/push-switch";

const VISIBILITIES = ["followers", "public", "anonymous"] as const;

const option =
  "min-h-11 cursor-pointer gap-3 rounded-card border border-border bg-card px-4 font-normal transition-colors has-[[data-state=checked]]:border-primary has-[[data-state=checked]]:bg-accent-soft";

export function WelcomeForm({
  next,
  visibility,
  action,
}: {
  next: string;
  visibility: Me["activity_visibility"];
  action: (previous: FormState, form: FormData) => Promise<FormState>;
}) {
  const t = useTranslations("welcome");
  const [state, formAction] = useActionState(action, IDLE);
  return (
    <form action={formAction} className="flex flex-col gap-6">
      <ActionToast state={state} error={state.status === "error" ? t("saveFailed") : null} />
      <input type="hidden" name="next" value={next} />

      <section aria-labelledby="welcome-push" className="flex flex-col gap-2">
        <h2 id="welcome-push" className="text-lg font-medium">
          {t("pushTitle")}
        </h2>
        <p className="text-sm text-muted-foreground">{t("pushHint")}</p>
        <PushSwitch />
      </section>

      <section aria-labelledby="welcome-email" className="flex flex-col gap-2">
        <h2 id="welcome-email" className="text-lg font-medium">
          {t("emailTitle")}
        </h2>
        <Label className={option}>
          <Checkbox name="email.replies" />
          {t("emailReplies")}
        </Label>
      </section>

      <section aria-labelledby="welcome-team" className="flex flex-col gap-2">
        <h2 id="welcome-team" className="text-lg font-medium">
          {t("teamTitle")}
        </h2>
        <p className="text-sm text-muted-foreground">{t("teamHint")}</p>
        <div className="flex flex-wrap gap-2">
          <Label className={option}>
            <Checkbox name="announcements.push" />
            {t("teamPush")}
          </Label>
          <Label className={option}>
            <Checkbox name="announcements.email" />
            {t("teamEmail")}
          </Label>
        </div>
      </section>

      <section aria-labelledby="welcome-activity" className="flex flex-col gap-2">
        <h2 id="welcome-activity" className="text-lg font-medium">
          {t("activityTitle")}
        </h2>
        <p className="text-sm text-muted-foreground">{t("activityHint")}</p>
        <RadioGroup
          name="activity_visibility"
          defaultValue={visibility}
          aria-labelledby="welcome-activity"
          className="gap-2"
        >
          {VISIBILITIES.map((value) => (
            <Label key={value} className={option}>
              <RadioGroupItem value={value} />
              {t(`activity.${value}`)}
            </Label>
          ))}
        </RadioGroup>
      </section>

      <div className="flex flex-wrap items-center gap-4">
        <SubmitButton>{t("save")}</SubmitButton>
        <Link href={next} className="font-medium text-accent hover:text-ink">
          {t("skip")}
        </Link>
      </div>
    </form>
  );
}
