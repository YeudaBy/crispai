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
    new Notification(message, { tag: "crispai-timer", requireInteraction: true });
  }
}

export function stopAlarm() {
  if (!active) return;
  active = false;
  if (loop) clearInterval(loop);
  loop = null;
  navigator.vibrate?.(0);
}

/** Ask once, when the user starts their first timer. */
export function requestNotificationPermission() {
  if (typeof window === "undefined" || !("Notification" in window)) return;
  if (Notification.permission === "default") void Notification.requestPermission();
}
