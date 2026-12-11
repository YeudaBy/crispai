"use server";

import { unwrap } from "@crispai/api-client";
import { cookies } from "next/headers";
import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";

import { type FormState, text, toFormState } from "@/features/auth/form-state";
import { clearSession } from "@/lib/session/cookies";
import { accessToken, userApi } from "@/lib/session/server";

import { settingsFromForm } from "./notification-settings";
import { NETWORKS, socialUrl } from "./social";

const SYSTEMS = new Set(["metric", "imperial"]);

export async function saveSettings(_previous: FormState, form: FormData): Promise<FormState> {
  const display_name = text(form, "display_name");
  const handle = text(form, "handle").replace(/^@+/, "").toLowerCase();
  const system = text(form, "measurement_system");
  const measurement_system = SYSTEMS.has(system) ? (system as "metric" | "imperial") : undefined;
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
          links,
          ...(measurement_system ? { measurement_system } : {}),
        },
      }),
    );
  } catch (error) {
    return toFormState(error, { display_name, handle });
  }
  // Names and units appear on every page.
  revalidatePath("/", "layout");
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
