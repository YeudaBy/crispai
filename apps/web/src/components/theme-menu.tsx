"use client";

import { useTranslations } from "next-intl";
import { useState } from "react";

import { DeviceIcon, MoonIcon, SunIcon, SunMoonIcon } from "@/components/icons";
import { Button } from "@/components/ui/button";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuLabel,
  DropdownMenuRadioGroup,
  DropdownMenuRadioItem,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import { parseTheme, THEME_COOKIE, type Theme, themeAttribute, THEMES } from "@/lib/theme";

const ICONS = { system: DeviceIcon, light: SunIcon, dark: MoonIcon } as const;

/** Picks light, dark or the device's setting, for this browser. */
export function ThemeMenu({ initial }: { initial: Theme }) {
  const t = useTranslations("ui.theme");
  const [theme, setTheme] = useState(initial);

  function choose(value: string) {
    const next = parseTheme(value);
    setTheme(next);
    document.cookie = `${THEME_COOKIE}=${next}; path=/; max-age=31536000; samesite=lax`;
    const attr = themeAttribute(next);
    if (attr) document.documentElement.dataset.theme = attr;
    else delete document.documentElement.dataset.theme;
  }

  return (
    <DropdownMenu>
      <DropdownMenuTrigger asChild>
        <Button variant="ghost" size="icon" aria-label={`${t("label")}: ${t(theme)}`}>
          <SunMoonIcon size={22} />
        </Button>
      </DropdownMenuTrigger>
      <DropdownMenuContent align="end">
        <DropdownMenuLabel>{t("label")}</DropdownMenuLabel>
        <DropdownMenuRadioGroup value={theme} onValueChange={choose}>
          {THEMES.map((value) => {
            const Icon = ICONS[value];
            return (
              <DropdownMenuRadioItem key={value} value={value}>
                <Icon />
                {t(value)}
              </DropdownMenuRadioItem>
            );
          })}
        </DropdownMenuRadioGroup>
      </DropdownMenuContent>
    </DropdownMenu>
  );
}
