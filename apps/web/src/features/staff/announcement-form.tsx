"use client";

import type { Schemas } from "@crispai/api-client";
import { useTranslations } from "next-intl";
import { type FormEvent, useActionState, useRef } from "react";
import { useFormStatus } from "react-dom";

import { useConfirm } from "@/components/confirm";
import { ActionToast } from "@/components/form";
import { Button } from "@/components/ui/button";
import { Checkbox } from "@/components/ui/checkbox";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { type FormState, IDLE } from "@/features/auth/form-state";

const CHANNELS = ["in_app", "push", "email"] as const;

const option =
  "min-h-11 cursor-pointer gap-3 rounded-card border border-border bg-card px-4 font-normal";

function SendButton() {
  const t = useTranslations("staff.announcements");
  const { pending } = useFormStatus();
  return (
    <Button type="submit" disabled={pending} aria-disabled={pending} className="self-start">
      {t("send")}
    </Button>
  );
}

/** Compose and send. A real send asks first; "only me" sends straight away. */
export function AnnouncementForm({
  audience,
  action,
}: {
  audience: Schemas["AnnouncementAudience"];
  action: (previous: FormState, form: FormData) => Promise<FormState>;
}) {
  const t = useTranslations("staff.announcements");
  const ts = useTranslations("staff");
  const confirm = useConfirm();
  const [state, formAction] = useActionState(action, IDLE);
  const confirmed = useRef(false);
  // React resets the form after each send to these values: empty after a real send, the same
  // text after a test or an error.
  const values = state.values ?? {};
  const done = state.status === "done" ? values.done : undefined;

  async function onSubmit(event: FormEvent<HTMLFormElement>) {
    const form = event.currentTarget;
    if (confirmed.current || new FormData(form).has("only_me")) {
      confirmed.current = false;
      return;
    }
    event.preventDefault();
    const ok = await confirm({
      title: t("confirmTitle"),
      description: t("confirmBody"),
      confirmLabel: t("confirmSend"),
    });
    if (ok) {
      confirmed.current = true;
      form.requestSubmit();
    }
  }

  const fieldError = (name: string) =>
    state.fields?.[name] ? ts(`errors.${state.fields[name]}`) : null;

  return (
    <form action={formAction} onSubmit={onSubmit} className="flex flex-col gap-4">
      <ActionToast
        state={state}
        error={state.error ? ts(`errors.${state.error}`) : null}
        success={done ? ts(`done.${done}`) : null}
      />
      <div className="flex flex-col gap-1">
        <Label htmlFor="announcement-title">{t("fields.title")}</Label>
        <Input
          id="announcement-title"
          name="title"
          required
          maxLength={80}
          defaultValue={values.title}
          dir="auto"
          aria-describedby="announcement-title-hint"
          aria-invalid={fieldError("title") ? true : undefined}
        />
        <p id="announcement-title-hint" className="text-sm text-muted-foreground">
          {fieldError("title") ?? t("fields.titleHint")}
        </p>
      </div>
      <div className="flex flex-col gap-1">
        <Label htmlFor="announcement-body">{t("fields.body")}</Label>
        <Textarea
          id="announcement-body"
          name="body"
          required
          maxLength={1000}
          rows={5}
          defaultValue={values.body}
          dir="auto"
          aria-describedby="announcement-body-hint"
        />
        <p id="announcement-body-hint" className="text-sm text-muted-foreground">
          {fieldError("body") ?? t("fields.bodyHint")}
        </p>
      </div>
      <div className="flex flex-col gap-1">
        <Label htmlFor="announcement-url">{t("fields.url")}</Label>
        <Input
          id="announcement-url"
          name="url"
          maxLength={300}
          pattern="/.*"
          defaultValue={values.url}
          dir="ltr"
          aria-describedby="announcement-url-hint"
          aria-invalid={fieldError("url") ? true : undefined}
        />
        <p id="announcement-url-hint" className="text-sm text-muted-foreground">
          {fieldError("url") ?? t("fields.urlHint")}
        </p>
      </div>
      <fieldset className="flex flex-col gap-2">
        <legend className="mb-1 font-medium">{t("channels.label")}</legend>
        <div className="flex flex-wrap gap-2">
          {CHANNELS.map((channel) => (
            <Label key={channel} className={option}>
              <Checkbox
                name={`channel.${channel}`}
                defaultChecked={channel === "in_app"}
                disabled={channel === "push" && !audience.push_available}
              />
              {t(`channels.${channel}`)}
              <span className="text-sm text-muted-foreground">
                ({t("reach", { count: audience[channel] })})
              </span>
            </Label>
          ))}
        </div>
        {!audience.push_available && (
          <p className="text-sm text-muted-foreground">{t("pushOff")}</p>
        )}
      </fieldset>
      <Label className={`${option} self-start`}>
        <Checkbox name="only_me" />
        {t("test")}
      </Label>
      <SendButton />
    </form>
  );
}
