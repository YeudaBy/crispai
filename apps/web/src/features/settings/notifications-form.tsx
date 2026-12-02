"use client";

import type { Schemas } from "@crispai/api-client";
import { useTranslations } from "next-intl";
import { useActionState } from "react";

import { FormAlert, SubmitButton } from "@/components/form";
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
      {state.status === "done" ? <FormAlert tone="success">{t("saved")}</FormAlert> : null}
      {state.status === "error" ? <FormAlert tone="error">{t("saveFailed")}</FormAlert> : null}
      <fieldset className="flex flex-col gap-2">
        <legend className="font-semibold">{t("notifications")}</legend>
        <p className="text-sm text-ink-muted">{t("notificationsHint")}</p>
        {NOTIFICATION_TYPES.map((type) => (
          <label
            key={type}
            className="flex min-h-12 cursor-pointer items-center gap-3 rounded-xl border border-line bg-surface px-4"
          >
            <input
              type="checkbox"
              name={type}
              defaultChecked={inApp?.[type] !== false}
              className="size-5 accent-[var(--accent)]"
            />
            {t(`notify.${type}`)}
          </label>
        ))}
      </fieldset>
      <SubmitButton>{t("saveNotifications")}</SubmitButton>
    </form>
  );
}
