import { describe, expect, it } from "vitest";

import { ApiError, createApiClient, isProblem, unwrap } from "./index";

const problem = {
  type: "https://crispai.app/problems/not-found",
  title: "Not found",
  status: 404,
  code: "not_found",
  detail: "Recipe not found.",
};

function fakeFetch(handler: (request: Request) => Response): typeof fetch {
  return async (input, init) => handler(new Request(input as RequestInfo, init));
}

describe("createApiClient", () => {
  it("sends the access token and parses JSON", async () => {
    let seen: string | null = null;
    const client = createApiClient({
      baseUrl: "https://api.test/",
      getAccessToken: () => "tok",
      fetch: fakeFetch((request) => {
        seen = request.headers.get("authorization");
        expect(request.url).toBe("https://api.test/healthz");
        return Response.json({ status: "ok" });
      }),
    });
    const result = await client.GET("/healthz");
    expect(unwrap(result)).toEqual({ status: "ok" });
    expect(seen).toBe("Bearer tok");
  });

  it("omits the header when there is no token", async () => {
    const client = createApiClient({
      baseUrl: "https://api.test",
      getAccessToken: () => null,
      fetch: fakeFetch((request) => {
        expect(request.headers.has("authorization")).toBe(false);
        return Response.json({ status: "ok" });
      }),
    });
    await client.GET("/healthz");
  });
});

describe("unwrap", () => {
  it("throws ApiError with the problem code", async () => {
    const client = createApiClient({
      baseUrl: "https://api.test",
      fetch: fakeFetch(() =>
        Response.json(problem, {
          status: 404,
          headers: { "content-type": "application/problem+json" },
        }),
      ),
    });
    const result = await client.GET("/v1/recipes/{recipe_id}", {
      params: { path: { recipe_id: "0193" } },
    });
    expect(() => unwrap(result)).toThrow(ApiError);
    try {
      unwrap(result);
    } catch (error) {
      expect((error as ApiError).code).toBe("not_found");
      expect((error as ApiError).status).toBe(404);
      expect((error as ApiError).message).toBe("Recipe not found.");
    }
  });

  it("returns undefined for 204", async () => {
    const client = createApiClient({
      baseUrl: "https://api.test",
      fetch: fakeFetch(() => new Response(null, { status: 204 })),
    });
    const result = await client.POST("/v1/auth/logout", {
      body: { refresh_token: "x".repeat(43) },
    });
    expect(unwrap(result)).toBeUndefined();
  });
});

describe("isProblem", () => {
  it("recognises problem documents", () => {
    expect(isProblem(problem)).toBe(true);
    expect(isProblem({ detail: "x" })).toBe(false);
    expect(isProblem(null)).toBe(false);
  });
});
