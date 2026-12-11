import { expect, test } from "@playwright/test";

/**
 * The critical write path (PLAN 2.8): sign up → verify the email → create a recipe → publish it →
 * cook it to the end.
 *
 * Needs, besides the API (RATE_LIMIT_ENABLED=false) and this app: the worker (`make api-worker`),
 * which sends the verification email, and Mailpit (`make infra-up`), where the test reads it.
 */
const MAILPIT = process.env.E2E_MAILPIT_URL ?? "http://localhost:8025";

/** The verification link from the newest email to [email], waiting for the worker to send it. */
async function verificationLink(email: string): Promise<string> {
  const deadline = Date.now() + 30_000;
  while (Date.now() < deadline) {
    const search = await fetch(
      `${MAILPIT}/api/v1/search?query=${encodeURIComponent(`to:"${email}"`)}`,
    );
    expect(search.ok, `Mailpit not reachable at ${MAILPIT}: run \`make infra-up\``).toBe(true);
    const { messages } = (await search.json()) as { messages: Array<{ ID: string }> };
    const newest = messages[0];
    if (newest) {
      const message = (await (await fetch(`${MAILPIT}/api/v1/message/${newest.ID}`)).json()) as {
        Text: string;
      };
      const link = /https?:\/\/\S+\/verify-email\?token=[\w-]+/.exec(message.Text)?.[0];
      expect(link, "verification link in the email").toBeDefined();
      return new URL(link!).pathname + new URL(link!).search;
    }
    await new Promise((resolve) => setTimeout(resolve, 500));
  }
  throw new Error(`No email to ${email} after 30 s: is the worker running (\`make api-worker\`)?`);
}

test("sign up, verify, create a recipe, publish it and cook it", async ({ page }, info) => {
  const email = `e2e-write-${Date.now()}-${info.project.name}@example.com`;
  const title = `שקשוקה ירוקה ${Date.now()}`;

  // Sign up.
  await page.goto("/register");
  await page.getByLabel("שם לתצוגה").fill("בשלנית אוטומטית");
  await page.getByLabel("אימייל").fill(email);
  await page.getByLabel("סיסמה", { exact: true }).fill("a fresh kitchen passphrase 42");
  await page.getByRole("button", { name: "יצירת חשבון" }).click();
  // Signed in (the banner shows on every screen size; on phones the header links are in a menu).
  await expect(page.getByText("אמתו את כתובת המייל")).toBeVisible();

  // Verify the email from the link the worker sent.
  await page.goto(await verificationLink(email));
  await expect(page.getByText("כתובת המייל אומתה. אפשר לפרסם מתכונים.")).toBeVisible();

  // Create a draft and fill it in (free-text mode: one line per ingredient and step).
  await page.goto("/new");
  await page.getByLabel("שם המתכון").fill(title);
  await page.getByRole("button", { name: "התחלה" }).click();
  await expect(page).toHaveURL(/\/r\/[^/]+\/edit$/);

  await page
    .getByRole("group", { name: "אופן העריכה של מצרכים" })
    .getByRole("button", { name: "טקסט חופשי" })
    .click();
  await page
    .getByRole("textbox", { name: "מצרכים", exact: true })
    .fill("2 כפות שמן זית\n200 גרם תרד\n4 ביצים");
  await page
    .getByRole("group", { name: "אופן העריכה של אופן ההכנה" })
    .getByRole("button", { name: "טקסט חופשי" })
    .click();
  await page
    .getByRole("textbox", { name: "אופן ההכנה", exact: true })
    .fill("מטגנים את התרד 5 דקות.\nשוברים פנימה את הביצים ומבשלים 6 דקות.");

  // Publishing saves first, then opens the published recipe.
  await page.getByRole("button", { name: "פרסום", exact: true }).click();
  await expect(page.getByRole("heading", { level: 1, name: title })).toBeVisible();
  await expect(page.getByText("200 גרם תרד")).toBeVisible();

  // The new recipe is public: an anonymous visitor can open it.
  const url = page.url();
  const anonymous = await page.context().browser()!.newContext({ locale: "he-IL" });
  const visitor = await anonymous.newPage();
  await visitor.goto(url);
  await expect(visitor.getByRole("heading", { level: 1, name: title })).toBeVisible();
  await anonymous.close();

  // Cook it: check off the mise en place, then both steps (with the detected timer) to the end.
  await page.getByRole("link", { name: "מתחילים להכין" }).click();
  await page.getByRole("checkbox", { name: "200 גרם תרד" }).check();
  await page.getByRole("button", { name: "יאללה, מתחילים" }).click();
  await expect(page.getByText("שלב 1 מתוך 2")).toBeVisible();
  await expect(page.getByRole("button", { name: /5 דק/ })).toBeVisible();
  await page.getByRole("button", { name: "לשלב הבא" }).click();
  await expect(page.getByText("שלב 2 מתוך 2")).toBeVisible();
  await page.getByRole("button", { name: "לשלב הבא" }).click();
  await expect(page.getByRole("heading", { name: /סיימתם!/ })).toBeVisible();
});
