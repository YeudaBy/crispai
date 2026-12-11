import "server-only";

import { type Me, type Schemas, unwrap } from "@crispai/api-client";
import { notFound, redirect } from "next/navigation";

import { accessToken, getViewer, userApi } from "@/lib/session/server";

export interface StaffViewer {
  viewer: Me;
  mfa: Schemas["MfaStatus"];
}

/**
 * The staff area is for moderators and up. Everyone else gets a plain 404, so the pages
 * don't advertise themselves. The API checks the role and the second step again on every call.
 */
export async function staffGate(path: string): Promise<StaffViewer> {
  const viewer = await getViewer();
  if (!viewer) redirect(`/login?next=${encodeURIComponent(path)}`);
  if (viewer.role === "member") notFound();
  const mfa = unwrap(await userApi(await accessToken()).GET("/v1/auth/mfa"));
  return { viewer, mfa };
}

/** Where a staff member must go before the queue, or null when they can see it. */
export function stepFor(mfa: Schemas["MfaStatus"]): "/staff/setup" | "/staff/verify" | null {
  if (!mfa.required || mfa.verified) return null;
  return mfa.enrolled ? "/staff/verify" : "/staff/setup";
}
