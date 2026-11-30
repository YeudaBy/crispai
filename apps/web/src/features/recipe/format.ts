/** ISO 8601 duration for schema.org, e.g. 95 -> "PT1H35M". */
export function isoDuration(minutes: number | null | undefined): string | undefined {
  if (minutes === null || minutes === undefined) return undefined;
  const h = Math.floor(minutes / 60);
  const m = minutes % 60;
  return `PT${h ? `${h}H` : ""}${m || !h ? `${m}M` : ""}`;
}

/** Split minutes for display with the "hoursMinutes" / "minutes" messages. */
export function splitMinutes(minutes: number): { h: number; m: number } {
  return { h: Math.floor(minutes / 60), m: minutes % 60 };
}

/** Seconds -> short human duration in the given locale ("25 min", "1 h 30 min"). */
export function humanDuration(seconds: number, locale: string): string {
  const fmt = (value: number, unit: "hour" | "minute" | "second") =>
    new Intl.NumberFormat(locale, { style: "unit", unit, unitDisplay: "short" }).format(value);
  if (seconds < 60) return fmt(seconds, "second");
  const h = Math.floor(seconds / 3600);
  const m = Math.round((seconds % 3600) / 60);
  if (!h) return fmt(m, "minute");
  return m ? `${fmt(h, "hour")} ${fmt(m, "minute")}` : fmt(h, "hour");
}

/** "4" from "4.000"; "1.5" from "1.500". Decimals arrive as strings from the API. */
export function cleanNumber(value: string): string {
  const n = Number(value);
  return Number.isFinite(n) ? String(Math.round(n * 1000) / 1000) : value;
}
