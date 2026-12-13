/**
 * Timer alarm: a repeating beep via Web Audio (works without asset files), vibration, and
 * a system notification when the page is hidden and permission was granted.
 */
let context: AudioContext | null = null;
let loop: ReturnType<typeof setInterval> | null = null;
let active = false;

function beep(ctx: AudioContext) {
  const now = ctx.currentTime;
  for (const offset of [0, 0.25, 0.5]) {
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();
    osc.type = "sine";
    osc.frequency.value = 880;
    gain.gain.setValueAtTime(0.0001, now + offset);
    gain.gain.exponentialRampToValueAtTime(0.4, now + offset + 0.02);
    gain.gain.exponentialRampToValueAtTime(0.0001, now + offset + 0.18);
    osc.connect(gain).connect(ctx.destination);
    osc.start(now + offset);
    osc.stop(now + offset + 0.2);
  }
}

/** Call from a user gesture (e.g. starting a timer) so browsers allow audio later. */
export function primeAudio() {
  if (typeof window === "undefined" || !("AudioContext" in window)) return;
  context ??= new AudioContext();
  if (context.state === "suspended") void context.resume();
}

export function startAlarm(message: string) {
  if (typeof window === "undefined" || active) return;
  active = true;
  if (context && !loop) {
    beep(context);
    loop = setInterval(() => context && beep(context), 1500);
  }
  navigator.vibrate?.([400, 200, 400, 200, 400]);
  if (
    document.visibilityState === "hidden" &&
    "Notification" in window &&
    Notification.permission === "granted"
  ) {
    void showTimerNotification(message);
  }
}

const TIMER_TAG = "crispai-timer";

/**
 * Shows the "timer done" notification. Android Chrome has no `new Notification()` (it throws
 * "Illegal constructor", which used to crash the cooking page), so the service worker shows it
 * when there is one. A tap brings back the page the timer runs on (see sw.js).
 */
async function showTimerNotification(message: string) {
  const path = `${window.location.pathname}${window.location.search}`;
  const options: NotificationOptions = {
    tag: TIMER_TAG,
    requireInteraction: true,
    icon: "/icon-192.png",
    badge: "/icon-192.png",
    lang: "he",
    dir: "rtl",
    data: { path },
  };
  try {
    const registration =
      "serviceWorker" in navigator ? await navigator.serviceWorker.getRegistration("/") : undefined;
    if (registration) {
      await registration.showNotification(message, options);
      return;
    }
    const notification = new Notification(message, options);
    notification.onclick = () => {
      window.focus();
      notification.close();
    };
  } catch {
    // No way to notify on this browser: the sound and vibration still play.
  }
}

export function stopAlarm() {
  if (!active) return;
  active = false;
  void closeTimerNotifications();
  if (loop) clearInterval(loop);
  loop = null;
  navigator.vibrate?.(0);
}

/** Ask once, when the user starts their first timer. */
export function requestNotificationPermission() {
  if (typeof window === "undefined" || !("Notification" in window)) return;
  if (Notification.permission === "default") void Notification.requestPermission();
}

/** Once the alarm stops, a "timer done" notification still on screen is out of date. */
async function closeTimerNotifications() {
  try {
    const registration =
      "serviceWorker" in navigator ? await navigator.serviceWorker.getRegistration("/") : undefined;
    const open = (await registration?.getNotifications({ tag: TIMER_TAG })) ?? [];
    for (const notification of open) notification.close();
  } catch {
    // Nothing to close.
  }
}
