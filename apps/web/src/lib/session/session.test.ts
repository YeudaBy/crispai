import { ApiError } from "@crispai/api-client";
import { afterEach, describe, expect, it, vi } from "vitest";

import { toFormState } from "@/features/auth/form-state";

import {
  ACCESS_COOKIE,
  REFRESH_COOKIE,
  accessCookieMaxAge,
  clearSession,
  writeSession,
} from "./cookies";
import { isSameOrigin, safeNextPath } from "./origin";
import { refreshSession, resetRefreshCache } from "./refresh";

describe("safeNextPath", () => {
  it.each([
    ["/r/abc", "/r/abc"],
    ["/settings?tab=units", "/settings?tab=units"],
    ["https://evil.example", "/"],
    ["//evil.example", "/"],
    ["/\\evil.example", "/"],
    ["/ok\r\nSet-Cookie: x", "/"],
    ["", "/"],
    [undefined, "/"],
    [42, "/"],
  ])("%j → %s", (input, expected) => {
    expect(safeNextPath(input)).toBe(expected);
  });
});

describe("isSameOrigin", () => {
  const site = "https://crispai.app";
  const req = (headers: Record<string, string>) =>
    new Request("https://crispai.app/api/v1/me", { method: "POST", headers });

  it("accepts our own origin", () => {
    expect(isSameOrigin(req({ origin: site }), site)).toBe(true);
  });
  it("rejects another origin", () => {
    expect(isSameOrigin(req({ origin: "https://evil.example" }), site)).toBe(false);
  });
  it("falls back to Sec-Fetch-Site without an Origin header", () => {
    expect(isSameOrigin(req({ "sec-fetch-site": "same-origin" }), site)).toBe(true);
    expect(isSameOrigin(req({ "sec-fetch-site": "cross-site" }), site)).toBe(false);
    expect(isSameOrigin(req({}), site)).toBe(false);
  });
});

describe("session cookies", () => {
  const result = {
    access_token: "a",
    expires_in: 900,
    refresh_token: "r",
    refresh_expires_at: "2027-01-01T00:00:00Z",
  };

  it("writes both tokens as httpOnly, SameSite=Lax cookies", () => {
    const set = vi.fn();
    writeSession({ set, delete: vi.fn() }, result);
    expect(set).toHaveBeenCalledWith(
      ACCESS_COOKIE,
      "a",
      expect.objectContaining({ httpOnly: true, sameSite: "lax", path: "/", maxAge: 870 }),
    );
    expect(set).toHaveBeenCalledWith(
      REFRESH_COOKIE,
      "r",
      expect.objectContaining({ httpOnly: true, expires: new Date(result.refresh_expires_at) }),
    );
  });

  it("clears both", () => {
    const remove = vi.fn();
    clearSession({ set: vi.fn(), delete: remove });
    expect(remove.mock.calls).toEqual([[ACCESS_COOKIE], [REFRESH_COOKIE]]);
  });

  it("expires the access cookie early but never at zero", () => {
    expect(accessCookieMaxAge(900)).toBe(870);
    expect(accessCookieMaxAge(10)).toBe(1);
  });
});

describe("refreshSession", () => {
  afterEach(() => resetRefreshCache());

  const ok = () =>
    vi.fn(async () =>
      Response.json({
        token_type: "bearer",
        access_token: "new-access",
        expires_in: 900,
        refresh_token: "new-refresh-token-value",
        refresh_expires_at: "2027-01-01T00:00:00Z",
        user: {},
        is_new_user: false,
      }),
    );

  it("shares one API call between concurrent requests with the same token", async () => {
    const fetch = ok();
    const [a, b] = await Promise.all([
      refreshSession("old-refresh-token-value", { fetch }),
      refreshSession("old-refresh-token-value", { fetch }),
    ]);
    expect(fetch).toHaveBeenCalledTimes(1);
    expect(a).toEqual(b);
    expect(a.ok && a.result.access_token).toBe("new-access");
  });

  it("reuses the result for requests that arrive just after, then forgets it", async () => {
    const fetch = ok();
    await refreshSession("old-refresh-token-value", { fetch, now: 1_000 });
    await refreshSession("old-refresh-token-value", { fetch, now: 15_000 });
    expect(fetch).toHaveBeenCalledTimes(1);
    await refreshSession("old-refresh-token-value", { fetch, now: 60_000 });
    expect(fetch).toHaveBeenCalledTimes(2);
  });

  it("reports the API status when the session is over", async () => {
    const fetch = vi.fn(async () =>
      Response.json(
        { type: "about:blank", title: "Unauthorized", status: 401, code: "refresh_token_reused" },
        { status: 401 },
      ),
    );
    expect(await refreshSession("old-refresh-token-value", { fetch })).toEqual({
      ok: false,
      status: 401,
    });
  });

  it("does not remember network failures", async () => {
    const failing = vi.fn(async () => {
      throw new TypeError("fetch failed");
    });
    expect(await refreshSession("old-refresh-token-value", { fetch: failing })).toEqual({
      ok: false,
      status: 503,
    });
    const fetch = ok();
    expect((await refreshSession("old-refresh-token-value", { fetch })).ok).toBe(true);
  });
});

describe("toFormState", () => {
  const problem = (status: number, code: string, extra: object = {}) =>
    new ApiError(status, { type: "about:blank", title: "x", status, code, ...extra });

  it("maps known codes to messages", () => {
    expect(toFormState(problem(401, "invalid_credentials"), { email: "a@b.c" })).toEqual({
      status: "error",
      error: "invalid_credentials",
      values: { email: "a@b.c" },
    });
  });

  it("maps validation errors to fields", () => {
    const state = toFormState(
      problem(422, "validation_error", {
        errors: [
          { loc: ["body", "password"], code: "string_too_short", message: "" },
          { loc: ["body", "email"], code: "value_error", message: "" },
          { loc: ["body", "display_name"], code: "missing", message: "" },
        ],
      }),
    );
    expect(state.fields).toEqual({
      password: "too_short",
      email: "invalid_email",
      display_name: "required",
    });
    expect(state.error).toBeUndefined();
  });

  it("keeps a known code on a field, such as a breached password", () => {
    const state = toFormState(
      problem(422, "validation_error", {
        errors: [{ loc: ["body", "password"], code: "password_breached", message: "" }],
      }),
    );
    expect(state.fields).toEqual({ password: "password_breached" });
  });

  it("treats any 429 as rate limited and anything else as generic", () => {
    expect(toFormState(problem(429, "auth_ip")).error).toBe("rate_limited");
    expect(toFormState(problem(500, "internal")).error).toBe("generic");
    expect(toFormState(new Error("boom")).error).toBe("generic");
  });
});
