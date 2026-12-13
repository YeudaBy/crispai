"use client";

import type { Me } from "@crispai/api-client";
import { useTranslations } from "next-intl";
import { useActionState } from "react";

import { ActionToast, SubmitButton, TextareaField, TextField } from "@/components/form";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { IDLE } from "@/features/auth/form-state";

import { saveProfile } from "./actions";
import { AvatarPicker } from "./avatar-picker";
import { ProfilePhotos } from "./profile-photos";
import { linkFor, NETWORKS } from "./social";

/**
 * The public profile: what other people see on your page. Account details (email, password,
 * units, notifications) are on the account settings page.
 */
export function ProfileForm({ me }: { me: Me }) {
  const t = useTranslations("settings");
  const tAuth = useTranslations("auth");
  const [state, action] = useActionState(saveProfile, IDLE);
  return (
    <div className="flex flex-col gap-8">
      <ProfilePhotos me={me} />
      <form action={action} className="flex flex-col gap-6" noValidate>
        <AvatarPicker value={me.default_avatar} />
        <ActionToast
          state={state}
          error={state.error ? tAuth(`errors.${state.error}`) : null}
          success={state.status === "done" ? t("saved") : null}
        />
        <TextField
          name="display_name"
          label={tAuth("displayName")}
          hint={tAuth("displayNameHint")}
          autoComplete="name"
          required
          maxLength={60}
          defaultValue={state.values?.display_name ?? me.display_name}
          error={state.fields?.display_name}
        />
        <TextField
          name="handle"
          label={tAuth("username")}
          hint={tAuth("usernameHint")}
          autoComplete="username"
          autoCapitalize="none"
          autoCorrect="off"
          spellCheck={false}
          dir="ltr"
          required
          minLength={3}
          maxLength={30}
          pattern="@?[A-Za-z0-9_]{3,30}"
          defaultValue={state.values?.handle ?? me.handle}
          error={
            state.fields?.handle ?? (state.error === "handle_taken" ? "handle_taken" : undefined)
          }
        />
        <TextareaField
          name="bio"
          label={t("bio")}
          hint={t("bioHint")}
          rows={3}
          maxLength={500}
          dir="auto"
          defaultValue={state.values?.bio ?? me.bio ?? ""}
          error={state.fields?.bio}
        />
        <fieldset className="flex flex-col gap-3">
          <legend className="font-medium">{t("social")}</legend>
          <p className="text-sm text-muted-foreground">{t("socialHint")}</p>
          {NETWORKS.map((network) => (
            <div key={network} className="flex flex-col gap-1.5">
              <Label htmlFor={`link-${network}`} className="text-sm">
                {t(network)}
              </Label>
              <Input
                id={`link-${network}`}
                name={`link_${network}`}
                defaultValue={linkFor(me.links, network)}
                dir="ltr"
                inputMode="url"
                autoComplete="off"
                placeholder={network === "website" ? "https://" : "@"}
              />
            </div>
          ))}
        </fieldset>
        <SubmitButton>{t("save")}</SubmitButton>
      </form>
    </div>
  );
}
