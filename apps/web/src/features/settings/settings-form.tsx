"use client";

import type { Me } from "@crispai/api-client";
import { useTranslations } from "next-intl";
import { useActionState } from "react";

import { ActionToast, SubmitButton, TextField } from "@/components/form";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { RadioGroup, RadioGroupItem } from "@/components/ui/radio-group";
import { IDLE } from "@/features/auth/form-state";

import { saveSettings } from "./actions";
import { AvatarPicker } from "./avatar-picker";
import { linkFor, NETWORKS } from "./social";

export function SettingsForm({ me }: { me: Me }) {
  const t = useTranslations("settings");
  const tAuth = useTranslations("auth");
  const [state, action] = useActionState(saveSettings, IDLE);
  return (
    <form action={action} className="flex flex-col gap-6" noValidate>
      <ActionToast
        state={state}
        error={state.error ? tAuth(`errors.${state.error}`) : null}
        success={state.status === "done" ? t("saved") : null}
      />
      <AvatarPicker value={me.default_avatar} />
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
      <div role="group" aria-labelledby="units-label" className="flex flex-col gap-2">
        <p id="units-label" className="font-medium">
          {t("units")}
        </p>
        <p className="text-sm text-muted-foreground">{t("unitsHint")}</p>
        <RadioGroup
          name="measurement_system"
          defaultValue={me.measurement_system}
          aria-labelledby="units-label"
          className="gap-2"
        >
          {(["metric", "imperial"] as const).map((system) => (
            <Label
              key={system}
              className="min-h-11 cursor-pointer gap-3 rounded-card border border-border bg-card px-4 font-normal transition-colors has-[[data-state=checked]]:border-primary has-[[data-state=checked]]:bg-accent-soft"
            >
              <RadioGroupItem value={system} />
              {t(system)}
            </Label>
          ))}
        </RadioGroup>
      </div>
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
  );
}
