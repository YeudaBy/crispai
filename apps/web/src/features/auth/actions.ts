"use server";

import { unwrap } from "@crispai/api-client";
import { cookies } from "next/headers";
import { redirect } from "next/navigation";

import { forwardingApi } from "@/lib/api/forwarded";
import { clearSession, REFRESH_COOKIE, writeSession } from "@/lib/session/cookies";
import { safeNextPath } from "@/lib/session/origin";

import { type FormState, secret, text, toFormState } from "./form-state";

// Auth runs as Server Actions (ADR-0008): the API's tokens go straight into httpOnly cookies
// and are never returned to the page. Next.js checks the Origin of every action (CSRF).
const api = forwardingApi;

export async function signIn(_previous: FormState, form: FormData): Promise<FormState> {
  const login = text(form, "login");
  let result;
  try {
    result = unwrap(
      await (
        await api()
      ).POST("/v1/auth/login", {
        body: { login, password: secret(form, "password"), client: "web" },
      }),
    );
  } catch (error) {
    return toFormState(error, { login });
  }
  writeSession(await cookies(), result);
  redirect(safeNextPath(form.get("next")));
}

export async function signUp(_previous: FormState, form: FormData): Promise<FormState> {
  const values = { email: text(form, "email"), display_name: text(form, "display_name") };
  let result;
  try {
    result = unwrap(
      await (
        await api()
      ).POST("/v1/auth/register", {
        body: { ...values, password: secret(form, "password"), locale: "he", client: "web" },
      }),
    );
  } catch (error) {
    return toFormState(error, values);
  }
  writeSession(await cookies(), result);
  redirect(welcomePath(form.get("next")));
}

/**
 * New accounts get the welcome steps first (food preferences, then notifications and activity),
 * then go where they meant to.
 */
function welcomePath(next: unknown): string {
  return `/welcome/food?next=${encodeURIComponent(safeNextPath(next))}`;
}

/** Called with the ID token from Google's button (see `google-sign-in.tsx`). */
export async function signInWithGoogle(
  idToken: string,
  nonce: string,
  next: string,
): Promise<FormState> {
  let result;
  try {
    result = unwrap(
      await (
        await api()
      ).POST("/v1/auth/oauth/{provider}", {
        params: { path: { provider: "google" } },
        body: { id_token: idToken, nonce, locale: "he", client: "web" },
      }),
    );
  } catch (error) {
    return toFormState(error);
  }
  writeSession(await cookies(), result);
  redirect(result.is_new_user ? welcomePath(next) : safeNextPath(next));
}

export async function signOut(): Promise<void> {
  const store = await cookies();
  const refreshToken = store.get(REFRESH_COOKIE)?.value;
  if (refreshToken) {
    // Best effort: the cookies are cleared either way.
    await (
      await api()
    )
      .POST("/v1/auth/logout", { body: { refresh_token: refreshToken } })
      .catch(() => undefined);
  }
  clearSession(store);
  redirect("/");
}

export async function requestPasswordReset(
  _previous: FormState,
  form: FormData,
): Promise<FormState> {
  const email = text(form, "email");
  try {
    unwrap(await (await api()).POST("/v1/auth/password/forgot", { body: { email } }));
  } catch (error) {
    return toFormState(error, { email });
  }
  return { status: "done", values: { email } };
}

export async function resetPassword(_previous: FormState, form: FormData): Promise<FormState> {
  try {
    unwrap(
      await (
        await api()
      ).POST("/v1/auth/password/reset", {
        body: { token: text(form, "token"), password: secret(form, "password") },
      }),
    );
  } catch (error) {
    return toFormState(error);
  }
  // The API signs the user out everywhere after a reset, including this browser.
  clearSession(await cookies());
  redirect("/login?reset=1");
}

export async function resendVerification(): Promise<FormState> {
  try {
    unwrap(await (await api()).POST("/v1/auth/verify-email/resend"));
  } catch (error) {
    return toFormState(error);
  }
  return { status: "done" };
}
