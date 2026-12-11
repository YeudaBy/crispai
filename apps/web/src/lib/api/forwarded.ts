import "server-only";

import { createApiClient } from "@crispai/api-client";
import { headers } from "next/headers";

import { SERVER_API_URL } from "@/lib/env";
import { accessToken } from "@/lib/session/server";

/**
 * API client for Server Actions that start or change a session. It passes on the browser's
 * User-Agent and X-Forwarded-For, so the API can show the session in the device list and
 * rate-limit by the real address.
 */
export async function forwardingApi() {
  const incoming = await headers();
  const forwarded: Record<string, string> = {};
  const userAgent = incoming.get("user-agent");
  if (userAgent) forwarded["user-agent"] = userAgent;
  const forwardedFor = incoming.get("x-forwarded-for");
  if (forwardedFor) forwarded["x-forwarded-for"] = forwardedFor;
  return createApiClient({
    baseUrl: SERVER_API_URL,
    headers: forwarded,
    getAccessToken: accessToken,
    fetch: (input, init) => fetch(input, { ...init, cache: "no-store" }),
  });
}
