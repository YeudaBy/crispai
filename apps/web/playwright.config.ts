import { defineConfig, devices } from "@playwright/test";

/**
 * E2E tests run against a real API (seeded with `make api-seed`) and this web app.
 * Locally: `make infra-up api-migrate api-seed`, start the API with RATE_LIMIT_ENABLED=false
 * (the auth tests sign in many times from one IP), then `pnpm --filter web e2e`.
 */
const baseURL = process.env.E2E_BASE_URL ?? "http://localhost:3000";

export default defineConfig({
  testDir: "./e2e",
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 2 : 0,
  reporter: process.env.CI ? "github" : "list",
  use: { baseURL, locale: "he-IL" },
  projects: [
    { name: "desktop", use: { ...devices["Desktop Chrome"] } },
    { name: "phone", use: { ...devices["Pixel 7"] } },
  ],
  ...(process.env.E2E_BASE_URL
    ? {}
    : {
        webServer: {
          command: "pnpm build && pnpm start",
          url: baseURL,
          timeout: 180_000,
          reuseExistingServer: !process.env.CI,
        },
      }),
});
