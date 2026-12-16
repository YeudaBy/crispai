import { CATEGORY_HUES, categoryHue } from "./category-hue";

/** Same sums as the browser's color-mix(in srgb, a p%, b). */
function mix(a: string, b: string, p: number): string {
  const ch = (hex: string, i: number) => parseInt(hex.slice(i, i + 2), 16);
  return (
    "#" +
    [1, 3, 5]
      .map((i) => Math.round(ch(a, i) * p + ch(b, i) * (1 - p)))
      .map((v) => v.toString(16).padStart(2, "0"))
      .join("")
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

// surface and ink from globals.css.
const themes = {
  light: { surface: "#ffffff", ink: "#171615" },
  dark: { surface: "#141414", ink: "#f4f4f3" },
};

describe.each(Object.entries(themes))("category tiles in %s mode", (_name, t) => {
  it.each(Object.entries(CATEGORY_HUES))("%s icon stands out from its tile (3:1)", (_slug, hue) => {
    const tile = mix(hue, t.surface, 0.14);
    const icon = mix(hue, t.ink, 0.72);
    expect(contrast(icon, tile)).toBeGreaterThanOrEqual(3);
  });
});

it.each(Object.entries(CATEGORY_HUES))(
  "a picked %s tile keeps its white icon readable",
  (_s, hue) => {
    expect(contrast("#ffffff", hue)).toBeGreaterThanOrEqual(3);
  },
);

it("gives an unknown category a quiet fallback hue", () => {
  expect(categoryHue("something-new")).toMatch(/^#[0-9a-f]{6}$/);
});
