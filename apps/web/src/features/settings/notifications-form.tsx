"use client";

import { useTranslations } from "next-intl";
import { useActionState, useState } from "react";

import { ActionToast, SubmitButton } from "@/components/form";
import { Checkbox } from "@/components/ui/checkbox";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { type FormState, IDLE } from "@/features/auth/form-state";
import { PushSwitch } from "@/features/notifications/push-switch";

import {
  CHANNELS,
  fieldName,
  NOTIFICATION_TYPES,
  type NotificationSettings,
  withDefaults,
} from "./notification-settings";

function browserZone(fallback: string): string {
  try {
    return Intl.DateTimeFormat().resolvedOptions().timeZone || fallback;
  } catch {
    return fallback;
  }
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
  const s = withDefaults(settings);
  const [quiet, setQuiet] = useState(s.quiet_hours.enabled ?? false);
  return (
    <form action={formAction} className="flex flex-col gap-6">
      <ActionToast
        state={state}
        error={state.status === "error" ? t("saveFailed") : null}
        success={state.status === "done" ? t("saved") : null}
      />
      <div className="flex flex-col gap-2">
        <h3 className="font-medium">{t("notifications")}</h3>
        <p className="text-sm text-muted-foreground">{t("notificationsHint")}</p>
      </div>

      <PushSwitch />

      <table className="w-full border-collapse text-sm">
        <thead>
          <tr className="text-muted-foreground">
            <th scope="col" className="py-2 text-start font-normal">
              <span className="sr-only">{t("notifyType")}</span>
            </th>
            {CHANNELS.map((channel) => (
              <th key={channel} scope="col" className="w-14 py-2 text-center font-normal">
                {t(`channels.${channel}`)}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {NOTIFICATION_TYPES.map((type) => (
            <tr key={type} className="border-t border-line">
              <th scope="row" className="py-1 text-start font-normal">
                {t(`notify.${type}`)}
              </th>
              {CHANNELS.map((channel) => (
                <td key={channel} className="text-center">
                  <label className="inline-flex size-11 cursor-pointer items-center justify-center">
                    <Checkbox
                      name={fieldName(channel, type)}
                      defaultChecked={s[channel][type] !== false}
                      aria-label={t("channelFor", {
                        type: t(`notify.${type}`),
                        channel: t(`channels.${channel}`),
                      })}
                    />
                  </label>
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
      <p className="-mt-4 text-xs text-muted-foreground">{t("emailNeedsVerify")}</p>

      <fieldset className="flex flex-col gap-2">
        <legend className="font-medium">{t("announcements.title")}</legend>
        <p className="text-sm text-muted-foreground">{t("announcements.hint")}</p>
        <div className="flex flex-wrap gap-2">
          {CHANNELS.map((channel) => (
            <Label
              key={channel}
              className="min-h-11 cursor-pointer gap-3 rounded-card border border-border bg-card px-4 font-normal"
            >
              <Checkbox
                name={`announcements.${channel}`}
                defaultChecked={s.announcements[channel] === true}
              />
              {t(`announcements.${channel}`)}
            </Label>
          ))}
        </div>
      </fieldset>

      <fieldset className="flex flex-col gap-2">
        <legend className="font-medium">{t("quiet.title")}</legend>
        <p className="text-sm text-muted-foreground">{t("quiet.hint")}</p>
        <Label className="min-h-11 cursor-pointer gap-3 rounded-card border border-border bg-card px-4 font-normal">
          <Checkbox
            name="quiet.enabled"
            checked={quiet}
            onCheckedChange={(value) => setQuiet(value === true)}
          />
          {t("quiet.enabled")}
        </Label>
        <div className="flex items-end gap-3">
          <Label className="flex flex-col items-start gap-1 font-normal">
            {t("quiet.start")}
            <Input
              type="time"
              name="quiet.start"
              defaultValue={s.quiet_hours.start}
              disabled={!quiet}
              dir="ltr"
              className="w-32"
            />
          </Label>
          <Label className="flex flex-col items-start gap-1 font-normal">
            {t("quiet.end")}
            <Input
              type="time"
              name="quiet.end"
              defaultValue={s.quiet_hours.end}
              disabled={!quiet}
              dir="ltr"
              className="w-32"
            />
          </Label>
        </div>
        <input
          type="hidden"
          name="quiet.time_zone"
          value={browserZone(s.quiet_hours.time_zone ?? "Asia/Jerusalem")}
        />
      </fieldset>

      <SubmitButton>{t("saveNotifications")}</SubmitButton>
    </form>
  );
}
