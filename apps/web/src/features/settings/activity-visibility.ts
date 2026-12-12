import type { Schemas } from "@crispai/api-client";

export type ActivityVisibility = Schemas["ActivityVisibility"];

/** Shown in this order: the default first, then the most open, then the most hidden. */
export const ACTIVITY_VISIBILITIES = [
  "followers",
  "public",
  "anonymous",
] as const satisfies readonly ActivityVisibility[];

export function isActivityVisibility(value: string): value is ActivityVisibility {
  return (ACTIVITY_VISIBILITIES as readonly string[]).includes(value);
}
