/*
 * CrispAI service worker (PLAN 2.6): offline reading and cooking of saved recipes.
 *
 * - Static build assets (/_next/static, icons): cache first. They are content-hashed.
 * - Page loads: network first. Offline, a kept recipe page is served from the cache; anything
 *   else gets the /offline page, which lists the recipes kept on this device.
 * - The page tells the worker who is signed in ("session") and which recipes are saved ("keep").
 *   Kept pages belong to that user: they are deleted on sign-out or when someone else signs in.
 *
 * Plain JavaScript on purpose: it is served as-is from /sw.js, outside the Next.js build.
 */
const VERSION = "v1";
const STATIC_CACHE = `crispai-static-${VERSION}`;
const PAGES_CACHE = `crispai-pages-${VERSION}`;
const INDEX_URL = "/__offline/index.json";
const OFFLINE_URL = "/offline";

self.addEventListener("install", (event) => {
  // The offline page with its scripts, so its list of kept recipes works without a network.
  event.waitUntil(cachePage(OFFLINE_URL, STATIC_CACHE).then(() => self.skipWaiting()));
});

self.addEventListener("activate", (event) => {
  event.waitUntil(
    caches
      .keys()
      .then((keys) =>
        Promise.all(
          keys
            .filter((key) => key.startsWith("crispai-") && !key.endsWith(VERSION))
            .map((key) => caches.delete(key)),
        ),
      )
      .then(() => self.clients.claim()),
  );
});

const isStatic = (url) =>
  url.origin === self.location.origin &&
  (url.pathname.startsWith("/_next/static/") || url.pathname === "/icon.svg");

self.addEventListener("fetch", (event) => {
  const { request } = event;
  if (request.method !== "GET") return;
  const url = new URL(request.url);

  if (isStatic(url)) {
    event.respondWith(
      caches.match(request).then(
        (hit) =>
          hit ??
          fetch(request).then((response) => {
            if (response.ok) {
              const copy = response.clone();
              caches.open(STATIC_CACHE).then((cache) => cache.put(request, copy));
            }
            return response;
          }),
      ),
    );
    return;
  }

  if (request.mode === "navigate") {
    event.respondWith(
      fetch(request).catch(async () => {
        const kept = await caches.match(url.pathname, { cacheName: PAGES_CACHE });
        return kept ?? (await caches.match(OFFLINE_URL)) ?? Response.error();
      }),
    );
    return;
  }

  // Images of kept recipes (often on the media origin): cache, then network.
  if (request.destination === "image") {
    event.respondWith(
      caches.match(request, { cacheName: PAGES_CACHE }).then((hit) => hit ?? fetch(request)),
    );
  }
});

async function readIndex() {
  const hit = await caches.match(INDEX_URL, { cacheName: PAGES_CACHE });
  return hit ? hit.json() : { user: null, recipes: [] };
}

async function writeIndex(index) {
  const cache = await caches.open(PAGES_CACHE);
  await cache.put(
    INDEX_URL,
    new Response(JSON.stringify(index), { headers: { "content-type": "application/json" } }),
  );
}

/** Same-origin build assets and image URLs a page needs, so it renders offline. */
function assetsOf(html) {
  const scripts = [...html.matchAll(/["'](\/_next\/static\/[^"'\s?]+)/g)].map((m) => m[1]);
  const images = [...html.matchAll(/<img[^>]+src="([^"]+)"/g)]
    .map((m) => m[1].replaceAll("&amp;", "&"))
    .filter((src) => !src.startsWith("data:"));
  return { scripts: [...new Set(scripts)], images: [...new Set(images)] };
}

/** Caches a page under [cacheName], with the build assets and images it needs. */
async function cachePage(path, cacheName) {
  const response = await fetch(path, { credentials: "same-origin", cache: "no-store" });
  if (!response.ok) return false;
  const html = await response.clone().text();
  const pages = await caches.open(cacheName);
  await pages.put(path, response);
  const { scripts, images } = assetsOf(html);
  const statics = await caches.open(STATIC_CACHE);
  await Promise.all([
    ...scripts.map((src) => statics.add(src).catch(() => undefined)),
    ...images.map((src) =>
      fetch(src, { mode: src.startsWith("/") ? "same-origin" : "no-cors" })
        .then((r) => pages.put(src, r))
        .catch(() => undefined),
    ),
  ]);
  return true;
}

const keepPage = (path) => cachePage(path, PAGES_CACHE);

async function forgetPages() {
  await caches.delete(PAGES_CACHE);
}

/** Who is signed in. Someone else (or nobody): drop the previous user's pages. */
async function onSession(user) {
  const index = await readIndex();
  if (index.user === user) return;
  await forgetPages();
  if (user) await writeIndex({ user, recipes: [] });
}

/** Keep exactly these recipes (each with its cooking page) for the signed-in user. */
async function onKeep(user, recipes) {
  await onSession(user);
  const index = await readIndex();
  const wanted = new Set(recipes.map((r) => r.path));
  const pages = await caches.open(PAGES_CACHE);
  for (const old of index.recipes) {
    if (!wanted.has(old.path)) {
      await pages.delete(old.path);
      await pages.delete(`${old.path}/cook`);
    }
  }
  const kept = [];
  for (const recipe of recipes) {
    const ok = (await keepPage(recipe.path)) && (await keepPage(`${recipe.path}/cook`));
    if (ok) kept.push(recipe);
  }
  await writeIndex({ user, recipes: kept, updatedAt: Date.now() });
}

let queue = Promise.resolve();
self.addEventListener("message", (event) => {
  const data = event.data ?? {};
  const task =
    data.type === "session"
      ? () => onSession(data.user ?? null)
      : data.type === "keep" && data.user
        ? () => onKeep(data.user, data.recipes ?? [])
        : null;
  if (!task) return;
  // One change at a time, in order; the reply says when the device copy is up to date.
  queue = queue.then(task).catch(() => undefined);
  event.waitUntil(queue.then(() => event.source?.postMessage({ type: "done", for: data.type })));
});

/*
 * Push notifications (PLAN 4.7). The API sends JSON: { title, body, path, tag }. A click opens
 * `path` on this site, in a tab that is already open when there is one.
 */
const safePath = (path) =>
  typeof path === "string" && path.startsWith("/") && !path.startsWith("//") ? path : "/";

self.addEventListener("push", (event) => {
  let data = {};
  try {
    data = event.data ? event.data.json() : {};
  } catch {
    data = { body: event.data ? event.data.text() : "" };
  }
  event.waitUntil(
    self.registration.showNotification(data.title || "CrispAI", {
      body: data.body || "",
      tag: data.tag || undefined,
      data: { path: safePath(data.path) },
      icon: "/icon-192.png",
      badge: "/icon-192.png",
      lang: "he",
      dir: "rtl",
    }),
  );
});

self.addEventListener("notificationclick", (event) => {
  event.notification.close();
  const target = new URL(
    safePath(event.notification.data && event.notification.data.path),
    self.location.origin,
  );
  event.waitUntil(
    self.clients.matchAll({ type: "window", includeUncontrolled: true }).then(async (windows) => {
      // A tab already on that page (a timer's cooking page): just bring it back, no reload.
      const same = windows.find((client) => {
        const url = new URL(client.url);
        return url.origin === target.origin && url.pathname === target.pathname;
      });
      if (same) return same.focus();
      const open = windows.find((client) => new URL(client.url).origin === target.origin);
      if (open) {
        try {
          const client = await open.navigate(target.href);
          return (client ?? open).focus();
        } catch {
          // A tab this worker does not control cannot be navigated: open a new one.
        }
      }
      return self.clients.openWindow(target.href);
    }),
  );
});
