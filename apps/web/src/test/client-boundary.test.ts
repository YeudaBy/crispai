import { readdirSync, readFileSync } from "node:fs";
import { dirname, join, relative, resolve } from "node:path";

/**
 * A value exported from a "use client" module reaches server code only as a client reference:
 * `DIFFICULTIES.includes` on the server threw and took /search down with a 500. Server code
 * (pages, layouts, Server Actions, plain modules) may import components and types from client
 * modules, never other values. Put shared values in a plain module instead.
 */
const SRC = resolve(__dirname, "..");

function walk(dir: string): string[] {
  return readdirSync(dir, { withFileTypes: true }).flatMap((entry) => {
    const path = join(dir, entry.name);
    if (entry.isDirectory()) return walk(path);
    return /\.tsx?$/.test(entry.name) && !/\.test\.tsx?$/.test(entry.name) ? [path] : [];
  });
}

const files = walk(SRC).map((path) => ({ path, text: readFileSync(path, "utf8") }));
const isClient = (text: string) => /^\s*["']use client["']/.test(text);

/** Exported values that are not components (components are PascalCase, not ALL_CAPS). */
function valueExports(text: string): string[] {
  return [...text.matchAll(/^export (?:async )?(?:const|let|function|class) (\w+)/gm)]
    .map((m) => m[1]!)
    .filter((name) => !/^[A-Z][a-z0-9]/.test(name) || /^[A-Z0-9_]+$/.test(name));
}

function specifiers(from: string, to: string): string[] {
  const bare = to.replace(/\.tsx?$/, "");
  const rel = relative(dirname(from), bare);
  return [`@/${relative(SRC, bare)}`, rel.startsWith(".") ? rel : `./${rel}`];
}

describe("client/server boundary", () => {
  const clients = files.filter((f) => isClient(f.text));
  const servers = files.filter((f) => !isClient(f.text));

  it.each(servers.map((f) => [relative(SRC, f.path), f]))(
    "%s imports no values from client modules",
    (_name, server) => {
      const bad: string[] = [];
      for (const client of clients) {
        const values = new Set(valueExports(client.text));
        if (!values.size) continue;
        for (const spec of specifiers(server.path, client.path)) {
          const pattern = new RegExp(
            `import\\s*\\{([^}]*)\\}\\s*from\\s*"${spec.replace(/[.*+?^${}()|[\]\\/]/g, "\\$&")}"`,
            "g",
          );
          for (const match of server.text.matchAll(pattern)) {
            for (const raw of match[1]!.split(",")) {
              const item = raw.trim();
              if (!item || item.startsWith("type ")) continue;
              const name = item.split(/\s+as\s+/)[0]!;
              if (values.has(name)) bad.push(`${name} from ${spec}`);
            }
          }
        }
      }
      expect(bad).toEqual([]);
    },
  );
});
