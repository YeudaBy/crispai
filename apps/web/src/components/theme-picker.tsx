"use client";

import { useTranslations } from "next-intl";
import { RadioGroup as RadioGroupPrimitive } from "radix-ui";
import { useId, useState } from "react";

import { DeviceIcon, MoonIcon, SunIcon } from "@/components/icons";
import { cn } from "@/lib/utils";
import { parseTheme, THEME_COOKIE, type Theme, themeAttribute, THEMES } from "@/lib/theme";

const ICONS = { system: DeviceIcon, light: SunIcon, dark: MoonIcon } as const;

/**
 * Light, dark or the device's setting, as a small segmented control. The choice is kept in a
 * cookie for a year, so the server renders the right theme on the next visit with no flash.
 */
export function ThemePicker({ initial, className }: { initial: Theme; className?: string }) {
  const t = useTranslations("ui.theme");
  const [theme, setTheme] = useState(initial);
  const labelId = useId();

  function choose(value: string) {
    const next = parseTheme(value);
    setTheme(next);
    document.cookie = `${THEME_COOKIE}=${next}; path=/; max-age=31536000; samesite=lax`;
    const attr = themeAttribute(next);
    if (attr) document.documentElement.dataset.theme = attr;
    else delete document.documentElement.dataset.theme;
  }

  return (
    <div className={cn("flex items-center gap-3", className)}>
      <span id={labelId} className="text-sm text-muted-foreground">
        {t("label")}
      </span>
      <RadioGroupPrimitive.Root
        value={theme}
        onValueChange={choose}
        aria-labelledby={labelId}
        orientation="horizontal"
        className="inline-flex rounded-full border border-border bg-secondary p-0.5"
      >
        {THEMES.map((value) => {
          const Icon = ICONS[value];
          return (
            <RadioGroupPrimitive.Item
              key={value}
              value={value}
              aria-label={t(value)}
              title={t(value)}
              className="flex size-11 cursor-pointer items-center justify-center rounded-full text-muted-foreground transition-colors outline-none hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring data-[state=checked]:bg-card data-[state=checked]:text-foreground data-[state=checked]:shadow-sm"
            >
              <Icon size={20} />
            </RadioGroupPrimitive.Item>
          );
        })}
      </RadioGroupPrimitive.Root>
    </div>
  );
}
