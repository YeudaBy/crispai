import type { Schemas } from "@crispai/api-client";

// Plain module (no "use client"): server pages and Server Actions use these values, and a value
// exported from a client module reaches the server only as a client reference.

export type NotificationSettings = Schemas["NotificationSettings"];

/** The notification types a user can choose per channel (system messages always show). */
export const NOTIFICATION_TYPES = [
  "follow",
  "like",
  "comment",
  "reply",
  "mention",
  "fork",
  "cooked",
] as const;

export type NotificationType = (typeof NOTIFICATION_TYPES)[number];

/** The channels a type can go out on, in the order the settings table shows them. */
export const CHANNELS = ["in_app", "push", "email"] as const;
export type Channel = (typeof CHANNELS)[number];

type TypeFlags = Record<NotificationType, boolean>;

const flags = (on: boolean, overrides: Partial<TypeFlags> = {}): TypeFlags => ({
  follow: on,
  like: on,
  comment: on,
  reply: on,
  mention: on,
  fork: on,
  cooked: on,
  ...overrides,
});

/** The server's defaults (apps/api social/schemas.py). */
export const DEFAULTS: Required<NotificationSettings> = {
  in_app: flags(true),
  push: flags(true, { like: false }),
  email: flags(false),
  announcements: { in_app: true, push: false, email: false },
  quiet_hours: { enabled: false, start: "22:00", end: "08:00", time_zone: "Asia/Jerusalem" },
};

/** Stored settings with every missing value filled from the defaults. */
export function withDefaults(
  settings: NotificationSettings | undefined,
): Required<NotificationSettings> {
  const s = settings ?? {};
  return {
    in_app: { ...DEFAULTS.in_app, ...s.in_app },
    push: { ...DEFAULTS.push, ...s.push },
    email: { ...DEFAULTS.email, ...s.email },
    announcements: { ...DEFAULTS.announcements, ...s.announcements },
    quiet_hours: { ...DEFAULTS.quiet_hours, ...s.quiet_hours },
  };
}

/** Form field name for one checkbox, e.g. `push.like`. */
export const fieldName = (channel: Channel, type: NotificationType) => `${channel}.${type}`;

const TIME = /^([01]\d|2[0-3]):[0-5]\d$/;

/** Checkboxes → the full settings body (an unchecked box is absent from the form). */
export function settingsFromForm(form: FormData): NotificationSettings {
  const group = (channel: Channel): TypeFlags =>
    Object.fromEntries(
      NOTIFICATION_TYPES.map((type) => [type, form.has(fieldName(channel, type))]),
    ) as TypeFlags;
  const time = (name: string, fallback: string) => {
    const value = String(form.get(name) ?? "");
    return TIME.test(value) ? value : fallback;
  };
  const zone = String(form.get("quiet.time_zone") ?? "") || DEFAULTS.quiet_hours.time_zone;
  return {
    in_app: group("in_app"),
    push: group("push"),
    email: group("email"),
    announcements: {
      in_app: form.has("announcements.in_app"),
      push: form.has("announcements.push"),
      email: form.has("announcements.email"),
    },
    quiet_hours: {
      enabled: form.has("quiet.enabled"),
      start: time("quiet.start", DEFAULTS.quiet_hours.start!),
      end: time("quiet.end", DEFAULTS.quiet_hours.end!),
      time_zone: zone,
    },
  };
}

/** The welcome step's few choices → a partial settings body (other groups stay as they are). */
export function welcomeSettingsFromForm(form: FormData): NotificationSettings {
  const replies = form.has("email.replies");
  return {
    announcements: {
      in_app: true,
      push: form.has("announcements.push"),
      email: form.has("announcements.email"),
    },
    email: { ...DEFAULTS.email, comment: replies, reply: replies },
  };
}
