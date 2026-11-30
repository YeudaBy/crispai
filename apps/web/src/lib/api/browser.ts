"use client";

import { createApiClient } from "@crispai/api-client";

/**
 * Browser calls go through the same-origin proxy (`app/api/v1`), which adds the signed-in
 * user's token from an httpOnly cookie. Page JavaScript never holds a token (ADR-0008).
 */
export const browserApi = createApiClient({ baseUrl: "/api" });
