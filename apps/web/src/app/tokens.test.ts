import { readFileSync } from "node:fs";
import { resolve } from "node:path";

/**
 * Guards the contrast promises written next to the design tokens in globals.css, so a
 * palette tweak can't quietly drop below WCAG 2.2.
 */
const css = readFileSync(resolve(__dirname, "globals.css"), "utf8");

function block(selector: string): Record<string, string> {
  const start = css.indexOf(`${selector} {`);
  expect(start, `selector ${selector}`).toBeGreaterThanOrEqual(0);
  const body = css.slice(start, css.indexOf("}", start));
  return Object.fromEntries(
    [...body.matchAll(/--([a-z0-9-]+):\s*(#[0-9a-f]{6})/gi)].map((m) => [m[1]!, m[2]!]),
  );
}

function luminance(hex: string): number {
  const [r, g, b] = [1, 3, 5].map((i) => {
    const c = parseInt(hex.slice(i, i + 2), 16) / 255;
    return c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
  });
  return 0.2126 * r! + 0.7152 * g! + 0.0722 * b!;
}

function contrast(a: string, b: string): number {
  const [hi, lo] = [luminance(a), luminance(b)].sort((x, y) => y - x);
  return (hi! + 0.05) / (lo! + 0.05);
}

const light = block(":root");
const dark = block(':root[data-theme="dark"]');
const print = block(":root:is(:root, [data-theme])");

describe.each([
  ["light", light],
  ["dark", dark],
  ["print", print],
])("%s theme", (_name, t) => {
  it.each(["bg", "surface"])("ink and ink-soft are AAA on %s", (bg) => {
    expect(contrast(t.ink!, t[bg]!)).toBeGreaterThanOrEqual(7);
    expect(contrast(t["ink-soft"]!, t[bg]!)).toBeGreaterThanOrEqual(7);
  });

  it.each(["bg", "surface", "surface-2"])("muted text is AA on %s", (bg) => {
    expect(contrast(t["ink-muted"]!, t[bg]!)).toBeGreaterThanOrEqual(4.5);
  });

  it("accent works as text and as a button", () => {
    expect(contrast(t.accent!, t.bg!)).toBeGreaterThanOrEqual(4.5);
    expect(contrast(t.accent!, t.surface!)).toBeGreaterThanOrEqual(4.5);
    expect(contrast(t["accent-ink"]!, t.accent!)).toBeGreaterThanOrEqual(4.5);
    expect(contrast(t.accent!, t["accent-soft"]!)).toBeGreaterThanOrEqual(4.5);
  });

  it("the logo's leaf stands out from the page (3:1 for graphics)", () => {
    expect(contrast(t.leaf!, t.bg!)).toBeGreaterThanOrEqual(3);
    expect(contrast(t.leaf!, t.surface!)).toBeGreaterThanOrEqual(3);
  });

  it("fresh and danger are AA text", () => {
    expect(contrast(t.fresh!, t.bg!)).toBeGreaterThanOrEqual(4.5);
    expect(contrast(t.fresh!, t["fresh-soft"]!)).toBeGreaterThanOrEqual(4.5);
    expect(contrast(t.danger!, t.surface!)).toBeGreaterThanOrEqual(4.5);
  });

  it("field borders meet the 3:1 non-text minimum", () => {
    expect(contrast(t["line-strong"]!, t.surface!)).toBeGreaterThanOrEqual(3);
  });
});

it("the system dark theme matches the explicit one", () => {
  const start = css.indexOf("@media (prefers-color-scheme: dark)");
  const body = css.slice(start, css.indexOf("}\n}", start));
  const system = Object.fromEntries(
    [...body.matchAll(/--([a-z0-9-]+):\s*(#[0-9a-f]{6})/gi)].map((m) => [m[1]!, m[2]!]),
  );
  expect(system).toEqual(dark);
});

describe.each([
  '[data-cook-theme="light"]',
  '[data-cook-theme="dark"]',
  '[data-cook-theme="contrast"]',
])("cooking theme %s", (selector) => {
  it("step text is AAA", () => {
    const t = block(selector);
    expect(contrast(t.ink!, t.bg!)).toBeGreaterThanOrEqual(7);
    expect(contrast(t["ink-muted"]!, t.bg!)).toBeGreaterThanOrEqual(7);
  });
});
