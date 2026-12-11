import { readdirSync, readFileSync } from "node:fs";
import { join, relative, resolve } from "node:path";

/**
 * Links on the site are never underlined (docs/design.md, Navigation): inline links take the
 * accent colour, and a link that is an action is a small button. This keeps the class out.
 */
const SRC = resolve(__dirname, "..");

function walk(dir: string): string[] {
  return readdirSync(dir, { withFileTypes: true }).flatMap((entry) => {
    const path = join(dir, entry.name);
    if (entry.isDirectory()) return walk(path);
    return /\.tsx?$/.test(entry.name) && !/\.test\.tsx?$/.test(entry.name) ? [path] : [];
  });
}

it("uses no underline classes", () => {
  const offenders = walk(SRC)
    .filter((path) => /(?<![\w-])(?:[\w-]+:)*underline(?![\w-])/.test(readFileSync(path, "utf8")))
    .map((path) => relative(SRC, path));
  expect(offenders).toEqual([]);
});
