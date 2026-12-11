import type { Schemas } from "@crispai/api-client";

// Plain module (no "use client"): server pages and Server Actions use these values, and a value
// exported from a client module reaches the server only as a client reference.

export type NotificationSettings = Schemas["NotificationSettings"];

/** The notification types a user can turn off (system messages always show). */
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

/** The defaults: every type on. */
export const ALL_ON: NotificationSettings = {
  in_app: {
    follow: true,
    like: true,
    comment: true,
    reply: true,
    mention: true,
    fork: true,
    cooked: true,
  },
};

/** Checkboxes → the full settings body (an unchecked box is absent from the form). */
export function settingsFromForm(form: FormData): NotificationSettings {
  return {
    in_app: {
      follow: form.has("follow"),
      like: form.has("like"),
      comment: form.has("comment"),
      reply: form.has("reply"),
      mention: form.has("mention"),
      fork: form.has("fork"),
      cooked: form.has("cooked"),
    },
  };
}
