"use client";

import type { Schemas } from "@crispai/api-client";
import { useTranslations } from "next-intl";
import { useActionState } from "react";

import { ActionToast, SubmitButton } from "@/components/form";
import { Checkbox } from "@/components/ui/checkbox";
import { Label } from "@/components/ui/label";
import { type FormState, IDLE } from "@/features/auth/form-state";

export type NotificationSettings = Schemas["NotificationSettings"];

/** The notification types a user can turn off (system messages always show). */
export const NOTIFICATION_TYPES = [
  "follow",
  "like",
  "comment",
  "reply",
  "mention",
  "fork",
  "cooked",
] as const;

export type NotificationType = (typeof NOTIFICATION_TYPES)[number];

/** The defaults: every type on. */
export const ALL_ON: NotificationSettings = {
  in_app: {
    follow: true,
    like: true,
    comment: true,
    reply: true,
    mention: true,
    fork: true,
    cooked: true,
  },
};

/** Checkboxes → the full settings body (an unchecked box is absent from the form). */
export function settingsFromForm(form: FormData): NotificationSettings {
  return {
    in_app: {
      follow: form.has("follow"),
      like: form.has("like"),
      comment: form.has("comment"),
      reply: form.has("reply"),
      mention: form.has("mention"),
      fork: form.has("fork"),
      cooked: form.has("cooked"),
    },
  };
}

export function NotificationsForm({
  settings,
  action,
}: {
  settings: NotificationSettings;
  action: (previous: FormState, form: FormData) => Promise<FormState>;
}) {
  const t = useTranslations("settings");
  const [state, formAction] = useActionState(action, IDLE);
  const inApp = settings.in_app ?? ALL_ON.in_app;
  return (
    <form action={formAction} className="flex flex-col gap-4">
      <ActionToast
        state={state}
        error={state.status === "error" ? t("saveFailed") : null}
        success={state.status === "done" ? t("saved") : null}
      />
      <fieldset className="flex flex-col gap-2">
        <legend className="font-medium">{t("notifications")}</legend>
        <p className="text-sm text-muted-foreground">{t("notificationsHint")}</p>
        {NOTIFICATION_TYPES.map((type) => (
          <Label
            key={type}
            className="min-h-11 cursor-pointer gap-3 rounded-card border border-border bg-card px-4 font-normal"
          >
            <Checkbox name={type} defaultChecked={inApp?.[type] !== false} />
            {t(`notify.${type}`)}
          </Label>
        ))}
      </fieldset>
      <SubmitButton>{t("saveNotifications")}</SubmitButton>
    </form>
  );
}
