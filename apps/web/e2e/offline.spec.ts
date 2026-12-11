import { expect, test } from "@playwright/test";

/**
 * Saved recipes can be read and cooked offline (PLAN 2.6, `public/sw.js`). Chromium only, and
 * against a production build (the service worker is not registered in development).
 */
const API = process.env.E2E_API_URL ?? "http://localhost:8000";
const DEMO_PASSWORD = "crispai-demo-password";

test.skip(({ browserName }) => browserName !== "chromium", "service workers: Chromium only");

test("a saved recipe opens and cooks without a network", async ({ page, context }, info) => {
  test.skip(info.project.name !== "desktop", "one viewport is enough for the cache logic");

  // Sign in as the demo user and save one of their recipes through the API.
  const login = await fetch(`${API}/v1/auth/login`, {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({ email: "sam@demo.crispai.app", password: DEMO_PASSWORD, client: "web" }),
  });
  expect(login.ok, "seed data missing: run `make api-seed`").toBe(true);
  const { access_token } = (await login.json()) as { access_token: string };
  const list = await fetch(`${API}/v1/users/noa_cooks/recipes?limit=50`);
  const { items } = (await list.json()) as {
    items: Array<{ id: string; slug: string; title: string }>;
  };
  const recipe = items.find((r) => r.title === "שקשוקה");
  expect(recipe).toBeDefined();
  await fetch(`${API}/v1/recipes/${recipe!.id}/save`, {
    method: "POST",
    headers: { authorization: `Bearer ${access_token}` },
  });
  const path = `/r/${recipe!.id}-${recipe!.slug}`;

  await page.goto("/login");
  await page.getByLabel("אימייל").fill("sam@demo.crispai.app");
  await page.getByLabel("סיסמה", { exact: true }).fill(DEMO_PASSWORD);
  await page.getByRole("button", { name: "התחברות", exact: true }).click();
  await expect(page).toHaveURL("/");

  // The worker keeps the saved recipe and its cooking page.
  await expect
    .poll(
      () =>
        page.evaluate(async (p) => {
          const hit = await caches.match("/__offline/index.json");
          const index = hit ? ((await hit.json()) as { recipes: Array<{ path: string }> }) : null;
          return !!index?.recipes.some((r) => r.path === p) && !!(await caches.match(`${p}/cook`));
        }, path),
      { timeout: 30_000 },
    )
    .toBe(true);

  await context.setOffline(true);
  await page.goto(path);
  await expect(page.getByRole("heading", { level: 1, name: "שקשוקה" })).toBeVisible();

  await page.goto(`${path}/cook`);
  await page.getByRole("button", { name: "יאללה, מתחילים" }).click();
  await expect(page.getByText(/^שלב 1 מתוך \d+$/)).toBeVisible();

  // A page that is not on the device: the offline page lists what is.
  await page.goto("/search?q=pasta");
  await expect(page.getByRole("heading", { level: 1, name: "אין חיבור לרשת" })).toBeVisible();
  await expect(page.getByRole("link", { name: "שקשוקה" })).toBeVisible();

  // Signing out (back online) drops the kept pages.
  await context.setOffline(false);
  await page.goto("/");
  await page
    .getByRole("navigation", { name: "החשבון שלי" })
    .getByRole("button", { name: "התנתקות" })
    .click();
  await expect
    .poll(() => page.evaluate(async (p) => !!(await caches.match(p)), path), { timeout: 10_000 })
    .toBe(false);
});
