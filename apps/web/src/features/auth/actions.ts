"use server";

import { createApiClient, unwrap } from "@crispai/api-client";
import { cookies, headers } from "next/headers";
import { redirect } from "next/navigation";

import { SERVER_API_URL } from "@/lib/env";
import { clearSession, REFRESH_COOKIE, writeSession } from "@/lib/session/cookies";
import { safeNextPath } from "@/lib/session/origin";
import { accessToken } from "@/lib/session/server";

import { type FormState, secret, text, toFormState } from "./form-state";

/**
 * Auth runs as Server Actions (ADR-0008): the API's tokens go straight into httpOnly cookies
 * and are never returned to the page. Next.js checks the Origin of every action (CSRF).
 */
async function api() {
  const incoming = await headers();
  const forwarded: Record<string, string> = {};
  const userAgent = incoming.get("user-agent");
  if (userAgent) forwarded["user-agent"] = userAgent;
  const forwardedFor = incoming.get("x-forwarded-for");
  if (forwardedFor) forwarded["x-forwarded-for"] = forwardedFor;
  return createApiClient({
    baseUrl: SERVER_API_URL,
    headers: forwarded,
    getAccessToken: accessToken,
    fetch: (input, init) => fetch(input, { ...init, cache: "no-store" }),
  });
}

export async function signIn(_previous: FormState, form: FormData): Promise<FormState> {
  const email = text(form, "email");
  let result;
  try {
    result = unwrap(
      await (
        await api()
      ).POST("/v1/auth/login", {
        body: { email, password: secret(form, "password"), client: "web" },
      }),
    );
  } catch (error) {
    return toFormState(error, { email });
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
  redirect(safeNextPath(form.get("next")));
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
  redirect(safeNextPath(next));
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
