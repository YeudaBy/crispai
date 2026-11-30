# @crispai/api-client

TypeScript client for the CrispAI API. It is built from `apps/api/openapi.json` with [openapi-typescript](https://openapi-ts.dev) (types) and [openapi-fetch](https://openapi-ts.dev/openapi-fetch/) (a ~6 kB typed `fetch` wrapper).

- `src/generated/schema.ts` is machine-written. **Do not edit it.** Regenerate it with `make gen-clients` from the repo root, or `pnpm --filter @crispai/api-client generate`. CI fails if it is stale.
- `src/index.ts` contains the hand-written parts: `createApiClient`, `ApiError`, `unwrap`, and type aliases.

```ts
import { createApiClient, unwrap } from "@crispai/api-client";

const api = createApiClient({ baseUrl: "http://localhost:8000", getAccessToken: () => token });
const recipe = unwrap(
  await api.GET("/v1/recipes/{recipe_id}", {
    params: { path: { recipe_id: id }, query: { servings: 8 } },
  }),
);
```
