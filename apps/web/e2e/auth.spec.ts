import AxeBuilder from "@axe-core/playwright";
import { expect, type Locator, type Page, test } from "@playwright/test";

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

/** A Sonner toast (form errors and confirmations show there, not inline). */
function toast(page: Page, text: string): Locator {
  return page.locator("[data-sonner-toast]").filter({ hasText: text });
}

async function signIn(page: Page, email: string, password = DEMO_PASSWORD) {
  await page.getByLabel("אימייל או שם משתמש").fill(email);
  await page.getByLabel("סיסמה", { exact: true }).fill(password);
  await page.getByRole("button", { name: "התחברות", exact: true }).click();
}

/**
 * An item among the account links: in the header on desktop, in the menu on phones and tablets.
 * On phones the menu sheet is opened (again, if a navigation closed it) until the item shows.
 */
async function accountItem(page: Page, pick: (nav: Locator) => Locator): Promise<Locator> {
  if (test.info().project.name !== "phone") {
    return pick(page.getByRole("navigation", { name: "החשבון שלי" }));
  }
  // Scoped to the menu sheet: the bottom tab bar is also named "ניווט ראשי".
  const menu = page.getByRole("dialog", { name: "תפריט" });
  const item = pick(menu.getByRole("navigation"));
  await expect(async () => {
    if (!(await menu.isVisible())) {
      await page.getByRole("banner").getByRole("button", { name: "תפריט" }).click();
    }
    await expect(item).toBeVisible({ timeout: 1_000 });
  }).toPass({ timeout: 10_000 });
  return item;
}

const accountLink = (page: Page, name: string) =>
  accountItem(page, (nav) => nav.getByRole("link", { name }));

/** The profile link (its accessible name differs between the header and the menu; the menu adds the @handle). */
const profileLink = (page: Page) => accountItem(page, (nav) => nav.locator('a[href^="/@"]'));

test("sign up, switch to imperial units, and see recipes converted", async ({ page }, info) => {
  const email = `e2e-${Date.now()}-${info.project.name}@example.com`;
  const shakshuka = await recipePath("noa_cooks", "שקשוקה");

  await page.goto(shakshuka);
  await expect(page.getByText("800 גרם עגבניות מרוסקות")).toBeVisible(); // anonymous: as written

  await (await accountLink(page, "הרשמה")).click();
  await page.getByLabel("שם לתצוגה").fill("טסטר אוטומטי");
  await page.getByLabel("אימייל").fill(email);
  await page.getByLabel("סיסמה", { exact: true }).fill("a fresh kitchen passphrase 42");
  await page.getByRole("button", { name: "יצירת חשבון" }).click();

  await expect(await profileLink(page)).toContainText("טסטר אוטומטי");
  await expect(page.getByText("אמתו את כתובת המייל")).toBeVisible();

  await (await accountLink(page, "הגדרות חשבון")).click();
  await page.getByLabel(/אמריקאי/).check();
  await page.getByRole("button", { name: "שמירה" }).click();
  await expect(toast(page, "נשמר.")).toBeVisible();

  await page.goto(shakshuka);
  await expect(page.getByText("1.75 ליברות עגבניות מרוסקות")).toBeVisible();

  // Scaling goes through the same-origin proxy and keeps the user's units.
  await page.getByRole("button", { name: "יותר מנות" }).click();
  await expect(page.getByText(/ליברות עגבניות מרוסקות/)).not.toHaveText(
    "1.75 ליברות עגבניות מרוסקות",
  );
  await expect(page.getByText("800 גרם")).toHaveCount(0);

  await (await accountItem(page, (nav) => nav.getByRole("button", { name: "התנתקות" }))).click();
  // Signed out: a sign-in link shows in the header on every screen size.
  await expect(
    page.getByRole("banner").getByRole("link", { name: "התחברות", exact: true }),
  ).toBeVisible();
  await page.goto(shakshuka);
  await expect(page.getByText("800 גרם עגבניות מרוסקות")).toBeVisible();
});

test("sign in returns to the page you came from; wrong password says so", async ({ page }) => {
  await page.goto("/settings");
  await expect(page).toHaveURL(/\/login\?next=(%2F|\/)settings$/);

  await signIn(page, "noa@demo.crispai.app", "not the right password");
  await expect(toast(page, "האימייל, שם המשתמש או הסיסמה שגויים.")).toBeVisible();
  await expect(page.getByLabel("אימייל או שם משתמש")).toHaveValue("noa@demo.crispai.app");

  await signIn(page, "noa@demo.crispai.app");
  await expect(page).toHaveURL(/\/settings$/);
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("הגדרות חשבון");
});

test("the session survives an expired access token", async ({ page, context }) => {
  await page.goto("/login");
  await signIn(page, "sam@demo.crispai.app");
  await expect(await accountLink(page, "הגדרות חשבון")).toBeVisible();

  const before = (await context.cookies()).find((c) => c.name === "crispai_rt")?.value;
  await context.clearCookies({ name: "crispai_at" });
  await page.reload();

  await expect(await accountLink(page, "הגדרות חשבון")).toBeVisible();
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
  await expect(await accountLink(page, "הגדרות חשבון")).toBeVisible();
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

test("the terms and deletion pages are public and accessible", async ({ page }) => {
  await page.goto("/");
  await page.getByRole("contentinfo").getByRole("link", { name: "תנאי שימוש" }).click();
  await expect(page).toHaveURL(/\/terms$/);
  await expect(page.getByRole("heading", { level: 1, name: "תנאי שימוש" })).toBeVisible();
  expect((await new AxeBuilder({ page }).analyze()).violations).toEqual([]);

  // Not in the footer (it lives in settings), but the address stays public for the app stores.
  await page.goto("/delete-account");
  await expect(page.getByRole("heading", { level: 1, name: "מחיקת חשבון" })).toBeVisible();
  expect((await new AxeBuilder({ page }).analyze()).violations).toEqual([]);
});

test("sign up, read the terms line, then delete the account from settings", async ({
  page,
}, info) => {
  const email = `e2e-delete-${Date.now()}-${info.project.name}@example.com`;
  const password = "a passphrase to delete soon 7";
  await page.goto("/register");
  await expect(page.getByRole("link", { name: "תנאי השימוש" })).toHaveAttribute("href", "/terms");
  await expect(page.getByRole("link", { name: "מדיניות הפרטיות" })).toHaveAttribute(
    "href",
    "/privacy",
  );
  await page.getByLabel("שם לתצוגה").fill("חשבון למחיקה");
  await page.getByLabel("אימייל").fill(email);
  await page.getByLabel("סיסמה", { exact: true }).fill(password);
  await page.getByRole("button", { name: "יצירת חשבון" }).click();
  // New accounts get the welcome steps first: food preferences, then notifications. Skipping
  // keeps the defaults.
  await expect(
    page.getByRole("heading", { level: 1, name: "מה לא נכנס אצלכם לצלחת?" }),
  ).toBeVisible();
  expect((await new AxeBuilder({ page }).include("main").analyze()).violations).toEqual([]);
  await page.getByRole("button", { name: "דילוג, אחליט אחר כך" }).click();
  await expect(page.getByRole("heading", { level: 1, name: "ברוכים הבאים לקריספי" })).toBeVisible();
  // The welcome step itself (the header and the verify banner are shared by every page).
  expect((await new AxeBuilder({ page }).include("main").analyze()).violations).toEqual([]);
  await page.getByRole("link", { name: "דילוג, אחליט אחר כך" }).click();
  await expect(page).toHaveURL(/\/$/);
  await expect(await profileLink(page)).toContainText("חשבון למחיקה");

  await page.goto("/settings");
  await page.getByRole("button", { name: "מחיקת החשבון" }).click();
  await page.getByRole("button", { name: "כן, למחוק את החשבון" }).click();
  await expect(page).toHaveURL(/\/$/);
  // Signed out: a sign-in link shows in the header on every screen size.
  await expect(
    page.getByRole("banner").getByRole("link", { name: "התחברות", exact: true }),
  ).toBeVisible();

  await page.goto("/login");
  await signIn(page, email, password);
  await expect(toast(page, "האימייל, שם המשתמש או הסיסמה שגויים.")).toBeVisible();
});
