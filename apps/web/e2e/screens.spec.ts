import { expect, test } from "@playwright/test";

/**
 * Design review screenshots (not assertions). Runs only with SCREENSHOTS=1 (the CI E2E job),
 * and saves full-page captures of the main screens, in light and dark, to test-results/screens/.
 */
const API = process.env.E2E_API_URL ?? "http://localhost:8000";

test.skip(!process.env.SCREENSHOTS, "set SCREENSHOTS=1 to capture design review screenshots");

async function firstRecipePath(handle: string): Promise<string> {
  const response = await fetch(`${API}/v1/users/${handle}/recipes?limit=50`);
  expect(response.ok, "seed data missing: run `make api-seed`").toBe(true);
  const page = (await response.json()) as { items: Array<{ id: string; slug: string }> };
  const recipe = page.items[0];
  if (!recipe) throw new Error(`no seeded recipes for @${handle}`);
  return `/r/${recipe.id}-${recipe.slug}`;
}

for (const scheme of ["light", "dark"] as const) {
  test(`main screens (${scheme})`, async ({ page }, info) => {
    await page.emulateMedia({ colorScheme: scheme, reducedMotion: "reduce" });
    const hebrew = await firstRecipePath("noa_cooks").catch(() => null);
    const routes: Array<[string, string]> = [
      ["home", "/"],
      ["search", "/search"],
      ["feed", "/feed"],
      ["login", "/login"],
      ["profile", "/@noa_cooks"],
      ...(hebrew
        ? ([
            ["recipe", hebrew],
            ["cook", `${hebrew}/cook`],
          ] as Array<[string, string]>)
        : []),
    ];
    for (const [name, path] of routes) {
      await page.goto(path, { waitUntil: "networkidle" });
      await page.screenshot({
        path: `test-results/screens/${info.project.name}-${scheme}-${name}.png`,
        fullPage: true,
      });
    }
  });
}
