import "server-only";

import { createApiClient } from "@crispai/api-client";

import { SERVER_API_URL } from "@/lib/env";

/** API client for Server Components (anonymous until the BFF session lands, PLAN 2.1). */
export function serverApi(locale: string) {
  return createApiClient({ baseUrl: SERVER_API_URL, headers: { "Accept-Language": locale } });
}
