import AxeBuilder from "@axe-core/playwright";
import { expect, test } from "@playwright/test";

/**
 * Critical read path against a real API with seed data (`make api-seed`):
 * profile -> recipe -> scale -> cooking mode -> done.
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

test("browse to a recipe, scale it and cook it to the end (English)", async ({ page }) => {
  await page.goto("/en/@sam_bakes");
  await page.getByRole("link", { name: /Lemon Garlic Roast Chicken/ }).click();
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("Lemon Garlic Roast Chicken");

  await page.getByRole("button", { name: "More servings" }).click();
  await page.getByRole("button", { name: "Imperial" }).click();
  await expect(page.getByText("2 tbsp + ", { exact: false })).toHaveCount(0);
  await expect(page.locator("#ingredients-title ~ div li").first()).toContainText("chicken");

  await page.getByRole("link", { name: /Start cooking/ }).click();
  await expect(page).toHaveURL(/\/cook\?servings=5&system=imperial/);
  await page.getByRole("button", { name: "Let's cook" }).click();
  await expect(page.getByText("Step 1 of 4")).toBeVisible();

  for (let step = 2; step <= 4; step++) {
    await page.getByRole("button", { name: "Next step" }).click();
    await expect(page.getByText(`Step ${step} of 4`)).toBeVisible();
  }
  await page.getByRole("button", { name: "Next step" }).click();
  await expect(page.getByRole("heading", { name: /Done!/ })).toBeVisible();
});

test("Hebrew recipe renders right-to-left and cooking mode resumes after reload", async ({
  page,
}) => {
  const recipe = await seededRecipe("noa_cooks", "שקשוקה");
  await page.goto(`/he/r/${recipe.id}-${recipe.slug}/cook`);
  await expect(page.locator("html")).toHaveAttribute("dir", "rtl");
  await page.getByRole("button", { name: "יאללה מבשלים" }).click();
  await page.keyboard.press("ArrowLeft"); // forward in RTL
  await expect(page.getByText("שלב 2 מתוך 4")).toBeVisible();
  await page
    .getByRole("button", { name: /הפעלת טיימר/ })
    .first()
    .click();
  await expect(page.getByRole("timer")).toBeVisible();

  await page.reload();
  await page.getByRole("button", { name: "המשך", exact: true }).click();
  await expect(page.getByText("שלב 2 מתוך 4")).toBeVisible();
  await expect(page.getByRole("timer")).toBeVisible(); // the timer survived the reload
});

test("old slugs redirect to the canonical URL", async ({ page }) => {
  const recipe = await seededRecipe("sam_bakes", "Banana Bread");
  await page.goto(`/en/r/${recipe.id}-old-title`);
  await expect(page).toHaveURL(new RegExp(`/en/r/${recipe.id}-${recipe.slug}$`));
});

test("recipe page and cooking mode have no detectable accessibility violations", async ({
  page,
}) => {
  const recipe = await seededRecipe("noa_cooks", "שקשוקה");
  for (const path of [
    `/he/r/${recipe.id}-${recipe.slug}`,
    `/en/r/${recipe.id}-${recipe.slug}/cook`,
  ]) {
    await page.goto(path);
    const results = await new AxeBuilder({ page })
      .withTags(["wcag2a", "wcag2aa", "wcag22aa"])
      .analyze();
    expect(
      results.violations.map((v) => `${v.id}: ${v.help}`),
      path,
    ).toEqual([]);
  }
});
