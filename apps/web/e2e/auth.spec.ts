import AxeBuilder from "@axe-core/playwright";
import { expect, type Page, test } from "@playwright/test";

/**
 * Sign-up, sign-in, settings and session handling through the BFF (ADR-0008).
 * The API should run with RATE_LIMIT_ENABLED=false, since every test signs in from one IP.
 */
const API = process.env.E2E_API_URL ?? "http://localhost:8000";
const DEMO_PASSWORD = "crispai-demo-password";

async function recipePath(handle: string, title: string): Promise<string> {
  const response = await fetch(`${API}/v1/users/${handle}/recipes?limit=50`);
  expect(response.ok, "seed data missing: run `make api-seed`").toBe(true);
  const { items } = (await response.json()) as {
    items: Array<{ id: string; slug: string; title: string }>;
  };
  const recipe = items.find((r) => r.title === title);
  expect(recipe, `seeded recipe "${title}"`).toBeDefined();
  return `/r/${recipe!.id}-${recipe!.slug}`;
}

async function signIn(page: Page, email: string, password = DEMO_PASSWORD) {
  await page.getByLabel("אימייל").fill(email);
  await page.getByLabel("סיסמה", { exact: true }).fill(password);
  await page.getByRole("button", { name: "התחברות", exact: true }).click();
}

const header = (page: Page) => page.getByRole("navigation", { name: "החשבון שלי" });

test("sign up, switch to imperial units, and see recipes converted", async ({ page }, info) => {
  const email = `e2e-${Date.now()}-${info.project.name}@example.com`;
  const shakshuka = await recipePath("noa_cooks", "שקשוקה");

  await page.goto(shakshuka);
  await expect(page.getByText("800 גרם עגבניות מרוסקות")).toBeVisible(); // anonymous: as written

  await header(page).getByRole("link", { name: "הרשמה" }).click();
  await page.getByLabel("שם לתצוגה").fill("טסטר אוטומטי");
  await page.getByLabel("אימייל").fill(email);
  await page.getByLabel("סיסמה", { exact: true }).fill("a fresh kitchen passphrase 42");
  await page.getByRole("button", { name: "יצירת חשבון" }).click();

  await expect(header(page).getByRole("link", { name: "הפרופיל שלי" })).toHaveText("טסטר אוטומטי");
  await expect(page.getByText("אמתו את כתובת המייל")).toBeVisible();

  await header(page).getByRole("link", { name: "הגדרות" }).click();
  await page.getByLabel(/אמריקאי/).check();
  await page.getByRole("button", { name: "שמירה" }).click();
  await expect(page.getByRole("status").filter({ hasText: "נשמר." })).toBeVisible();

  await page.goto(shakshuka);
  await expect(page.getByText("1¾ ליברות עגבניות מרוסקות")).toBeVisible();

  // Scaling goes through the same-origin proxy and keeps the user's units.
  await page.getByRole("button", { name: "יותר מנות" }).click();
  await expect(page.getByText(/ליברות עגבניות מרוסקות/)).not.toHaveText(
    "1¾ ליברות עגבניות מרוסקות",
  );
  await expect(page.getByText("800 גרם")).toHaveCount(0);

  await header(page).getByRole("button", { name: "התנתקות" }).click();
  await expect(header(page).getByRole("link", { name: "התחברות" })).toBeVisible();
  await page.goto(shakshuka);
  await expect(page.getByText("800 גרם עגבניות מרוסקות")).toBeVisible();
});

test("sign in returns to the page you came from; wrong password says so", async ({ page }) => {
  await page.goto("/settings");
  await expect(page).toHaveURL(/\/login\?next=(%2F|\/)settings$/);

  await signIn(page, "noa@demo.crispai.app", "not the right password");
  await expect(page.getByRole("alert").filter({ hasText: /./ })).toHaveText(
    "האימייל או הסיסמה שגויים.",
  );
  await expect(page.getByLabel("אימייל")).toHaveValue("noa@demo.crispai.app");

  await signIn(page, "noa@demo.crispai.app");
  await expect(page).toHaveURL(/\/settings$/);
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("הגדרות");
});

test("the session survives an expired access token", async ({ page, context }) => {
  await page.goto("/login");
  await signIn(page, "sam@demo.crispai.app");
  await expect(header(page).getByRole("link", { name: "הגדרות" })).toBeVisible();

  const before = (await context.cookies()).find((c) => c.name === "crispai_rt")?.value;
  await context.clearCookies({ name: "crispai_at" });
  await page.reload();

  await expect(header(page).getByRole("link", { name: "הגדרות" })).toBeVisible();
  const cookies = await context.cookies();
  expect(cookies.find((c) => c.name === "crispai_at")?.httpOnly).toBe(true);
  expect(cookies.find((c) => c.name === "crispai_rt")?.value).not.toBe(before); // rotated
});

test("tokens never reach the page, and the API proxy refuses cross-site writes", async ({
  page,
  request,
}) => {
  await page.goto("/login");
  await signIn(page, "noa@demo.crispai.app");
  await expect(header(page).getByRole("link", { name: "הגדרות" })).toBeVisible();
  expect(await page.evaluate(() => document.cookie)).not.toMatch(/crispai_(at|rt)/);

  const crossSite = await request.patch("/api/v1/me", {
    headers: { origin: "https://evil.example", "content-type": "application/json" },
    data: { display_name: "pwned" },
  });
  expect(crossSite.status()).toBe(403);
  expect((await request.post("/api/v1/auth/login", { data: {} })).status()).toBe(404);
});

test("auth pages are accessible", async ({ page }) => {
  for (const path of ["/login", "/register", "/forgot-password"]) {
    await page.goto(path);
    await expect(page.getByRole("heading", { level: 1 })).toBeVisible();
    const results = await new AxeBuilder({ page }).analyze();
    expect(results.violations, path).toEqual([]);
  }
});

test("the privacy policy is public, linked from the footer and accessible", async ({ page }) => {
  await page.goto("/");
  await page.getByRole("link", { name: "מדיניות פרטיות" }).click();
  await expect(page).toHaveURL(/\/privacy$/);
  await expect(page.getByRole("heading", { level: 1, name: "מדיניות פרטיות" })).toBeVisible();
  const results = await new AxeBuilder({ page }).analyze();
  expect(results.violations).toEqual([]);
});
