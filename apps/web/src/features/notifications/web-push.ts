"use client";

/**
 * Web push in the browser: subscribe this browser through the service worker (`public/sw.js`)
 * and tell the API where to send. The API's public key comes from `/v1/push/config`.
 */
import { unwrap } from "@crispai/api-client";

import { browserApi } from "@/lib/api/browser";

export type PushState = "unsupported" | "unavailable" | "denied" | "off" | "on";

export function pushSupported(): boolean {
  return (
    typeof window !== "undefined" &&
    "serviceWorker" in navigator &&
    "PushManager" in window &&
    "Notification" in window
  );
}

/** base64url → the bytes `applicationServerKey` wants. */
export function keyBytes(base64url: string): Uint8Array<ArrayBuffer> {
  const base64 = base64url.replace(/-/g, "+").replace(/_/g, "/");
  const padded = base64 + "=".repeat((4 - (base64.length % 4)) % 4);
  const raw = atob(padded);
  const bytes = new Uint8Array(new ArrayBuffer(raw.length));
  for (let i = 0; i < raw.length; i++) bytes[i] = raw.charCodeAt(i);
  return bytes;
}

async function serverKey(): Promise<string | null> {
  const config = unwrap(await browserApi.GET("/v1/push/config"));
  return config.web.enabled ? (config.web.vapid_public_key ?? null) : null;
}

async function registration(): Promise<ServiceWorkerRegistration> {
  const existing = await navigator.serviceWorker.getRegistration("/");
  return existing ?? (await navigator.serviceWorker.register("/sw.js"));
}

/** Where this browser stands right now. */
export async function currentPushState(): Promise<PushState> {
  if (!pushSupported()) return "unsupported";
  if ((await serverKey().catch(() => null)) === null) return "unavailable";
  if (Notification.permission === "denied") return "denied";
  const existing = await navigator.serviceWorker.getRegistration("/");
  const subscription = await existing?.pushManager.getSubscription();
  return subscription ? "on" : "off";
}

/** Ask permission, subscribe and register this browser. Returns the new state. */
export async function enablePush(): Promise<PushState> {
  if (!pushSupported()) return "unsupported";
  const key = await serverKey();
  if (key === null) return "unavailable";
  const permission = await Notification.requestPermission();
  if (permission !== "granted") return permission === "denied" ? "denied" : "off";
  const reg = await registration();
  await navigator.serviceWorker.ready;
  const subscription =
    (await reg.pushManager.getSubscription()) ??
    (await reg.pushManager.subscribe({
      userVisibleOnly: true,
      applicationServerKey: keyBytes(key),
    }));
  const json = subscription.toJSON();
  unwrap(
    await browserApi.POST("/v1/push/devices", {
      body: {
        platform: "web",
        token: subscription.endpoint,
        keys: { p256dh: json.keys?.p256dh ?? "", auth: json.keys?.auth ?? "" },
      },
    }),
  );
  return "on";
}

/** Stop pushes to this browser. */
export async function disablePush(): Promise<PushState> {
  if (!pushSupported()) return "unsupported";
  const reg = await navigator.serviceWorker.getRegistration("/");
  const subscription = await reg?.pushManager.getSubscription();
  if (subscription) {
    await browserApi
      .POST("/v1/push/devices/remove", { body: { token: subscription.endpoint } })
      .catch(() => undefined);
    await subscription.unsubscribe();
  }
  return "off";
}
