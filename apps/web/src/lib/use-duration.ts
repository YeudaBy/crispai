import { useTranslations } from "next-intl";

/**
 * Durations as people say them: never more than 59 minutes as minutes ("45 דק׳", "שעה",
 * "שעה ו-30 דק׳", "2 ש׳ ו-15 דק׳"). See docs/design.md#times. Works in client components and
 * in server components that aren't async.
 */
export function useDuration() {
  const t = useTranslations("time");
  const minutes = (total: number) => {
    const n = Math.max(0, Math.round(total));
    const h = Math.floor(n / 60);
    const m = n % 60;
    if (!h) return t("minutes", { count: m });
    return m ? t("hoursMinutes", { h, m }) : t("hours", { count: h });
  };
  const seconds = (total: number) =>
    total < 60 ? t("seconds", { count: Math.round(total) }) : minutes(total / 60);
  return { minutes, seconds };
}
