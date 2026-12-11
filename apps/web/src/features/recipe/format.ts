/** ISO 8601 duration for schema.org, e.g. 95 -> "PT1H35M". */
export function isoDuration(minutes: number | null | undefined): string | undefined {
  if (minutes === null || minutes === undefined) return undefined;
  const h = Math.floor(minutes / 60);
  const m = minutes % 60;
  return `PT${h ? `${h}H` : ""}${m || !h ? `${m}M` : ""}`;
}

/** "4" from "4.000"; "1.5" from "1.500". Decimals arrive as strings from the API. */
export function cleanNumber(value: string): string {
  const n = Number(value);
  return Number.isFinite(n) ? String(Math.round(n * 1000) / 1000) : value;
}
