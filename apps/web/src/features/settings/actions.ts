"use server";

import { unwrap } from "@crispai/api-client";
import { cookies } from "next/headers";
import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";

import { type FormState, secret, text, toFormState } from "@/features/auth/form-state";
import { DEFAULT_AVATAR_KEYS, type DefaultAvatarKey } from "@/generated/default-avatars";
import { clearSession } from "@/lib/session/cookies";
import { accessToken, userApi } from "@/lib/session/server";

import { isActivityVisibility } from "./activity-visibility";
import { settingsFromForm } from "./notification-settings";
import { NETWORKS, socialUrl } from "./social";

const SYSTEMS = new Set(["metric", "imperial"]);
const AVATARS: ReadonlySet<string> = new Set(DEFAULT_AVATAR_KEYS);

/** The public profile: name, username, bio and links. */
export async function saveProfile(_previous: FormState, form: FormData): Promise<FormState> {
  const display_name = text(form, "display_name");
  const handle = text(form, "handle").replace(/^@+/, "").toLowerCase();
  const bio = text(form, "bio");
  // Only send the drawing when it changed, so people who never picked keep the assigned one.
  const avatar = text(form, "default_avatar");
  const default_avatar =
    AVATARS.has(avatar) && avatar !== text(form, "default_avatar_was")
      ? (avatar as DefaultAvatarKey)
      : undefined;
  const links = NETWORKS.flatMap((network) => {
    const url = socialUrl(network, text(form, `link_${network}`));
    return url ? [{ label: network, url }] : [];
  });
  try {
    unwrap(
      await userApi(await accessToken()).PATCH("/v1/me", {
        body: {
          display_name,
          ...(handle ? { handle } : {}),
          bio,
          links,
          ...(default_avatar ? { default_avatar } : {}),
        },
      }),
    );
  } catch (error) {
    return toFormState(error, { display_name, handle, bio });
  }
  // Names appear on every page.
  revalidatePath("/", "layout");
  return { status: "done" };
}

/** Metric or imperial quantities in recipes. */
export async function saveUnits(_previous: FormState, form: FormData): Promise<FormState> {
  const system = text(form, "measurement_system");
  if (!SYSTEMS.has(system)) return { status: "error", error: "generic" };
  try {
    unwrap(
      await userApi(await accessToken()).PATCH("/v1/me", {
        body: { measurement_system: system as "metric" | "imperial" },
      }),
    );
  } catch (error) {
    return toFormState(error);
  }
  revalidatePath("/", "layout");
  return { status: "done" };
}

/** Who sees your cooking, publishing and comments in the activity feed. */
export async function saveActivityVisibility(
  _previous: FormState,
  form: FormData,
): Promise<FormState> {
  const value = text(form, "activity_visibility");
  if (!isActivityVisibility(value)) return { status: "error", error: "generic" };
  try {
    unwrap(
      await userApi(await accessToken()).PATCH("/v1/me", { body: { activity_visibility: value } }),
    );
  } catch (error) {
    return toFormState(error);
  }
  revalidatePath("/feed");
  revalidatePath("/settings");
  return { status: "done" };
}

/** Change the password; other sessions stay signed in (there is a button for that). */
export async function changePassword(_previous: FormState, form: FormData): Promise<FormState> {
  const current_password = secret(form, "current_password");
  const new_password = secret(form, "new_password");
  if (!current_password) return { status: "error", fields: { current_password: "required" } };
  try {
    unwrap(
      await userApi(await accessToken()).POST("/v1/me/password", {
        body: { current_password, new_password },
      }),
    );
  } catch (error) {
    const state = toFormState(error);
    // A wrong current password is about that field, not the whole form.
    if (state.error === "invalid_password")
      return { status: "error", fields: { current_password: "invalid_password" } };
    return state;
  }
  return { status: "done" };
}

export async function signOutEverywhere(): Promise<void> {
  await userApi(await accessToken())
    .DELETE("/v1/me/sessions")
    .catch(() => undefined);
  clearSession(await cookies());
  redirect("/");
}

/** Closes the account (`DELETE /v1/me`): content is hidden now, personal data purged in 30 days. */
export async function deleteAccount(): Promise<FormState> {
  try {
    unwrap(await userApi(await accessToken()).DELETE("/v1/me"));
  } catch (error) {
    return toFormState(error);
  }
  clearSession(await cookies());
  redirect("/");
}

export async function saveNotificationSettings(
  _previous: FormState,
  form: FormData,
): Promise<FormState> {
  try {
    unwrap(
      await userApi(await accessToken()).PUT("/v1/notifications/settings", {
        body: settingsFromForm(form),
      }),
    );
  } catch (error) {
    return toFormState(error);
  }
  return { status: "done" };
}
