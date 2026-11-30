import type { NextRequest } from "next/server";

import { SERVER_API_URL } from "@/lib/env";
import { ACCESS_COOKIE } from "@/lib/session/cookies";
import { isSameOrigin } from "@/lib/session/origin";

/**
 * Same-origin proxy to the API for browser code (ADR-0008). It adds the bearer token from the
 * httpOnly cookie, so client components act as the signed-in user without ever holding a token.
 * Sign-in, sign-out and token refresh are not reachable here: they run as Server Actions and in
 * `proxy.ts`, so tokens never reach page JavaScript.
 */
export const dynamic = "force-dynamic";

const REQUEST_HEADERS = ["accept", "accept-language", "content-type", "if-match", "if-none-match"];
const RESPONSE_HEADERS = [
  "content-type",
  "etag",
  "location",
  "retry-after",
  "ratelimit-limit",
  "ratelimit-remaining",
  "ratelimit-reset",
  "x-request-id",
];
const SAFE_METHODS = new Set(["GET", "HEAD", "OPTIONS"]);

function problem(status: number, code: string, title: string): Response {
  return Response.json(
    { type: "about:blank", title, status, code },
    { status, headers: { "content-type": "application/problem+json" } },
  );
}

async function forward(
  request: NextRequest,
  { params }: { params: Promise<{ path: string[] }> },
): Promise<Response> {
  const { path } = await params;
  if (path[0] === "auth") return problem(404, "not_found", "Not found");
  if (!SAFE_METHODS.has(request.method) && !isSameOrigin(request)) {
    return problem(403, "cross_origin_request", "Cross-origin request refused");
  }

  const target = new URL(`/v1/${path.map(encodeURIComponent).join("/")}`, SERVER_API_URL);
  target.search = request.nextUrl.search;

  const headers = new Headers();
  for (const name of REQUEST_HEADERS) {
    const value = request.headers.get(name);
    if (value) headers.set(name, value);
  }
  const token = request.cookies.get(ACCESS_COOKIE)?.value;
  if (token) headers.set("authorization", `Bearer ${token}`);
  const forwardedFor = request.headers.get("x-forwarded-for");
  if (forwardedFor) headers.set("x-forwarded-for", forwardedFor);

  const hasBody = !SAFE_METHODS.has(request.method);
  let upstream: Response;
  try {
    upstream = await fetch(target, {
      method: request.method,
      headers,
      ...(hasBody ? { body: await request.arrayBuffer() } : {}),
      cache: "no-store",
      redirect: "manual",
    });
  } catch {
    return problem(502, "api_unreachable", "The API is unreachable");
  }

  const responseHeaders = new Headers({ "cache-control": "private, no-store" });
  for (const name of RESPONSE_HEADERS) {
    const value = upstream.headers.get(name);
    if (value) responseHeaders.set(name, value);
  }
  return new Response(upstream.body, { status: upstream.status, headers: responseHeaders });
}

export { forward as DELETE, forward as GET, forward as PATCH, forward as POST, forward as PUT };
