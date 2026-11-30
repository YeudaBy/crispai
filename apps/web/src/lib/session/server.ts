import "server-only";

import { createApiClient, type Me } from "@crispai/api-client";
import { cookies } from "next/headers";
import { cache } from "react";

import { SERVER_API_URL } from "@/lib/env";
import { ACCESS_COOKIE } from "@/lib/session/cookies";

/** The signed-in user's access token for this request, if any. */
export async function accessToken(): Promise<string | undefined> {
  return (await cookies()).get(ACCESS_COOKIE)?.value;
}

/** API client acting as the signed-in user (anonymous without a session). Never cached. */
export function userApi(token: string | undefined) {
  return createApiClient({
    baseUrl: SERVER_API_URL,
    getAccessToken: () => token,
    fetch: (input, init) => fetch(input, { ...init, cache: "no-store" }),
  });
}

/** The signed-in user, or null. Deduplicated per request. */
export const getViewer = cache(async (): Promise<Me | null> => {
  const token = await accessToken();
  if (!token) return null;
  try {
    const { data } = await userApi(token).GET("/v1/me");
    return data ?? null;
  } catch {
    return null;
  }
});
