import AxeBuilder from "@axe-core/playwright";
import { expect, type Page, test } from "@playwright/test";

/**
 * Critical read path against a real API with seed data (`make api-seed`):
 * profile -> recipe -> scale -> cooking mode -> done. The UI is Hebrew; recipes keep
 * their own language and direction.
 */
const API = process.env.E2E_API_URL ?? "http://localhost:8000";

async function seededRecipe(handle: string, title: string): Promise<{ id: string; slug: string }> {
  const response = await fetch(`${API}/v1/users/${handle}/recipes?limit=50`);
  expect(response.ok, "seed data missing: run `make api-seed`").toBe(true);
  const page = (await response.json()) as {
    items: Array<{ id: string; slug: string; title: string }>;
  };
  const recipe = page.items.find((r) => r.title === title);
  expect(recipe, `seeded recipe "${title}"`).toBeDefined();
  return recipe!;
}

const path = (r: { id: string; slug: string }) => `/r/${r.id}-${r.slug}`;
const progress = (page: Page, n: number, total: number) => page.getByText(`שלב ${n} מתוך ${total}`);

test("browse to an English recipe, scale it and cook it to the end", async ({ page }) => {
  await page.goto("/@sam_bakes");
  await expect(page.locator("html")).toHaveAttribute("dir", "rtl");
  await page.getByRole("link", { name: /Lemon Garlic Roast Chicken/ }).click();
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("Lemon Garlic Roast Chicken");
  await expect(page.locator("article")).toHaveAttribute("dir", "ltr"); // recipe keeps its direction
  await expect(page.getByRole("button", { name: /Imperial|אימפריאלי/ })).toHaveCount(0); // units come from settings

  await page.getByRole("button", { name: "יותר מנות" }).click();
  await expect(page.locator("#ingredients-title ~ div li").first()).toContainText("chicken");

  await page.getByRole("link", { name: /מתחילים להכין/ }).click();
  await expect(page).toHaveURL(/\/cook\?servings=5$/);
  await page.getByRole("button", { name: "יאללה, מתחילים" }).click();
  await expect(progress(page, 1, 4)).toBeVisible();

  for (let step = 2; step <= 4; step++) {
    await page.getByRole("button", { name: "לשלב הבא" }).click();
    await expect(progress(page, step, 4)).toBeVisible();
  }
  await page.getByRole("button", { name: "לשלב הבא" }).click();
  await expect(page.getByRole("heading", { name: /סיימתם!/ })).toBeVisible();
});

test("ingredient sections show in the viewer and in cooking mode", async ({ page }) => {
  const recipe = await seededRecipe("noa_cooks", "עוגת שוקולד בחושה");
  await page.goto(path(recipe));
  const ingredients = page.locator("section[aria-labelledby='ingredients-title']");
  await expect(ingredients.getByRole("heading", { name: "לעוגה" })).toBeVisible();
  await expect(ingredients.getByRole("heading", { name: "לציפוי" })).toBeVisible();
  // Phones show one column at a time: switch to the steps.
  const stepsTab = page.getByRole("tab", { name: /שלבים/ });
  if (await stepsTab.isVisible()) await stepsTab.click();
  const method = page.locator("section[aria-labelledby='steps-title']");
  await expect(method.getByRole("heading", { name: "הציפוי" })).toBeVisible();

  await page.goto(`${path(recipe)}/cook`);
  await expect(page.getByRole("heading", { name: "לציפוי" })).toBeVisible(); // mise en place
});

test("Hebrew recipe navigates right-to-left and resumes after reload", async ({ page }) => {
  const recipe = await seededRecipe("noa_cooks", "שקשוקה");
  await page.goto(`${path(recipe)}/cook`);
  await page.getByRole("button", { name: "יאללה, מתחילים" }).click();
  await page.keyboard.press("ArrowLeft"); // forward in RTL
  await expect(progress(page, 2, 4)).toBeVisible();
  await page
    .getByRole("button", { name: /הפעלת טיימר/ })
    .first()
    .click();
  await expect(page.getByRole("timer")).toBeVisible();

  await page.reload();
  await page.getByRole("button", { name: "המשך", exact: true }).click();
  await expect(progress(page, 2, 4)).toBeVisible();
  await expect(page.getByRole("timer")).toBeVisible(); // the timer survived the reload
});

test("old slugs redirect to the canonical URL", async ({ page }) => {
  const recipe = await seededRecipe("sam_bakes", "Banana Bread");
  await page.goto(`/r/${recipe.id}-old-title`);
  await expect(page).toHaveURL(new RegExp(`${path(recipe)}$`));
});

test("recipe page and cooking mode have no detectable accessibility violations", async ({
  page,
}) => {
  const recipe = await seededRecipe("noa_cooks", "עוף בזיגוג סילאן");
  for (const url of [path(recipe), `${path(recipe)}/cook`]) {
    await page.goto(url);
    const results = await new AxeBuilder({ page })
      .withTags(["wcag2a", "wcag2aa", "wcag22aa"])
      .analyze();
    expect(
      results.violations.map((v) => `${v.id}: ${v.help}`),
      url,
    ).toEqual([]);
  }
});
