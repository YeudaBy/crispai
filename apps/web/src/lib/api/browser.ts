"use client";

import { createApiClient } from "@crispai/api-client";

import { PUBLIC_API_URL } from "@/lib/env";

export const browserApi = createApiClient({ baseUrl: PUBLIC_API_URL });
