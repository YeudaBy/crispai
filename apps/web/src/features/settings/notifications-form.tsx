"use client";

import { useTranslations } from "next-intl";
import { useActionState } from "react";

import { ActionToast, SubmitButton } from "@/components/form";
import { Checkbox } from "@/components/ui/checkbox";
import { Label } from "@/components/ui/label";
import { type FormState, IDLE } from "@/features/auth/form-state";

import { ALL_ON, NOTIFICATION_TYPES, type NotificationSettings } from "./notification-settings";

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
