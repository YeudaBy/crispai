"use server";

import { unwrap } from "@crispai/api-client";
import { cookies } from "next/headers";
import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";

import { type FormState, text, toFormState } from "@/features/auth/form-state";
import { clearSession } from "@/lib/session/cookies";
import { accessToken, userApi } from "@/lib/session/server";

const SYSTEMS = new Set(["metric", "imperial"]);

export async function saveSettings(_previous: FormState, form: FormData): Promise<FormState> {
  const display_name = text(form, "display_name");
  const system = text(form, "measurement_system");
  const measurement_system = SYSTEMS.has(system) ? (system as "metric" | "imperial") : undefined;
  try {
    unwrap(
      await userApi(await accessToken()).PATCH("/v1/me", {
        body: { display_name, ...(measurement_system ? { measurement_system } : {}) },
      }),
    );
  } catch (error) {
    return toFormState(error, { display_name });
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
