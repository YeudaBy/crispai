/**
 * CrispAI API client. Types come from `./generated/schema.ts`, which is produced from the
 * API's OpenAPI document by `pnpm generate` (or `make gen-clients`). Never edit it by hand.
 */
import createClient, { type Client, type Middleware } from "openapi-fetch";

import type { components, operations, paths } from "./generated/schema";

export type { components, operations, paths };

/** All API schemas, e.g. `Schemas["RecipeDocument"]`. */
export type Schemas = components["schemas"];
export type Problem = Schemas["Problem"];
export type RecipeDocument = Schemas["RecipeDocument"];
export type IngredientLine = Schemas["IngredientLine"];
export type Step = Schemas["Step"];
export type Timer = Schemas["Timer"];
export type MeasurementSystem = Schemas["MeasurementSystem"];
export type AuthResult = Schemas["AuthResult"];
export type Me = Schemas["Me"];

export type ApiClient = Client<paths>;

export interface ApiClientOptions {
  baseUrl: string;
  /** Returns the current access token, if any. Called for every request. */
  getAccessToken?: () => string | null | undefined | Promise<string | null | undefined>;
  /** Extra headers on every request (e.g. Accept-Language). */
  headers?: Record<string, string>;
  fetch?: typeof globalThis.fetch;
}

export function createApiClient(options: ApiClientOptions): ApiClient {
  const client = createClient<paths>({
    baseUrl: options.baseUrl.replace(/\/$/, ""),
    ...(options.fetch ? { fetch: options.fetch } : {}),
    ...(options.headers ? { headers: options.headers } : {}),
  });
  const { getAccessToken } = options;
  if (getAccessToken) {
    const auth: Middleware = {
      async onRequest({ request }) {
        const token = await getAccessToken();
        if (token) request.headers.set("Authorization", `Bearer ${token}`);
        return request;
      },
    };
    client.use(auth);
  }
  return client;
}

/** An RFC 9457 Problem response from the API. Switch on `code`, never on `title`. */
export class ApiError extends Error {
  readonly status: number;
  readonly code: string;
  readonly problem: Problem | undefined;

  constructor(status: number, problem: Problem | undefined) {
    super(problem?.detail ?? problem?.title ?? `Request failed with status ${status}`);
    this.name = "ApiError";
    this.status = status;
    this.code = problem?.code ?? "http_error";
    this.problem = problem;
  }
}

export function isProblem(value: unknown): value is Problem {
  return (
    typeof value === "object" &&
    value !== null &&
    "code" in value &&
    "status" in value &&
    typeof (value as { code: unknown }).code === "string"
  );
}

/** Returns `data` or throws an `ApiError`. Use with any openapi-fetch call. */
export function unwrap<T>(result: { data?: T; error?: unknown; response: Response }): T {
  if (result.error !== undefined || result.data === undefined) {
    if (result.response.ok && result.error === undefined) return undefined as T; // 204
    throw new ApiError(result.response.status, isProblem(result.error) ? result.error : undefined);
  }
  return result.data;
}
