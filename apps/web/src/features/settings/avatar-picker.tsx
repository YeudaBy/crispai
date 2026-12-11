"use client";

import { RadioGroup as RadioGroupPrimitive } from "radix-ui";
import { useTranslations } from "next-intl";

import { KitchenDrawing } from "@/components/kitchen-avatar";
import { DEFAULT_AVATAR_KEYS, type DefaultAvatarKey } from "@/generated/default-avatars";

/** Pick the drawing shown next to your name when you have no photo. Posts `default_avatar`. */
export function AvatarPicker({ value }: { value: DefaultAvatarKey }) {
  const t = useTranslations("settings");
  return (
    <div role="group" aria-labelledby="avatar-label" className="flex flex-col gap-2">
      <p id="avatar-label" className="font-medium">
        {t("avatar")}
      </p>
      <p className="text-sm text-muted-foreground">{t("avatarHint")}</p>
      <input type="hidden" name="default_avatar_was" value={value} />
      <RadioGroupPrimitive.Root
        name="default_avatar"
        defaultValue={value}
        aria-labelledby="avatar-label"
        className="grid grid-cols-5 gap-2 sm:flex sm:flex-wrap"
      >
        {DEFAULT_AVATAR_KEYS.map((key) => (
          <RadioGroupPrimitive.Item
            key={key}
            value={key}
            aria-label={t(`avatars.${key}`)}
            className="flex aspect-square min-h-12 cursor-pointer items-center justify-center rounded-full border border-line bg-surface-2 p-1 text-ink transition-colors hover:border-ink-muted data-[state=checked]:border-primary data-[state=checked]:bg-accent-soft data-[state=checked]:ring-2 data-[state=checked]:ring-primary/30 sm:size-16"
          >
            <KitchenDrawing avatar={key} face="medium" />
          </RadioGroupPrimitive.Item>
        ))}
      </RadioGroupPrimitive.Root>
    </div>
  );
}
