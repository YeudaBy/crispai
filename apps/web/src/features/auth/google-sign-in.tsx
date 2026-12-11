"use client";

import { useTranslations } from "next-intl";
import { useEffect, useRef, useState, useTransition } from "react";

import { ActionToast } from "@/components/form";

import { signInWithGoogle } from "./actions";
import { type FormState, IDLE } from "./form-state";

const GSI_SRC = "https://accounts.google.com/gsi/client";

/** The slice of Google Identity Services (`google.accounts.id`) this component uses. */
interface GoogleIdentity {
  initialize(config: {
    client_id: string;
    nonce: string;
    callback: (response: { credential: string }) => void;
    ux_mode: "popup";
    use_fedcm_for_button: boolean;
    context: "signin" | "signup";
  }): void;
  renderButton(parent: HTMLElement, options: Record<string, string | number>): void;
}

declare global {
  interface Window {
    google?: { accounts?: { id?: GoogleIdentity } };
  }
}

let loading: Promise<GoogleIdentity> | undefined;

const DARK = "(prefers-color-scheme: dark)";

/** Match the page: an explicit `data-theme` on <html> wins, else the system setting. */
function pageIsDark(): boolean {
  const forced = document.documentElement.dataset.theme;
  if (forced === "dark" || forced === "light") return forced === "dark";
  return window.matchMedia(DARK).matches;
}

/** Load Google's script once per page, on the pages that show the button. */
function loadGoogleIdentity(): Promise<GoogleIdentity> {
  const ready = window.google?.accounts?.id;
  if (ready) return Promise.resolve(ready);
  loading ??= new Promise((resolve, reject) => {
    const script = document.createElement("script");
    script.src = GSI_SRC;
    script.async = true;
    script.onload = () => {
      const id = window.google?.accounts?.id;
      if (id) resolve(id);
      else reject(new Error("Google Identity Services did not load"));
    };
    script.onerror = () => {
      loading = undefined;
      reject(new Error("Google Identity Services did not load"));
    };
    document.head.append(script);
  });
  return loading;
}

/**
 * "Continue with Google" (Google Identity Services, ID-token flow). Google's own button posts an
 * ID token back here; the Server Action sends it to the API, which checks its signature,
 * audience, issuer and nonce. No client secret is involved.
 */
export function GoogleSignIn({
  clientId,
  next,
  context,
}: {
  clientId: string;
  next: string;
  context: "signin" | "signup";
}) {
  const t = useTranslations("auth");
  const slot = useRef<HTMLDivElement>(null);
  const [state, setState] = useState<FormState>(IDLE);
  const [pending, startTransition] = useTransition();

  useEffect(() => {
    let cancelled = false;
    let stopWatching = () => {};
    // A fresh nonce per page view: the API rejects an ID token minted for another one.
    const nonce = crypto.randomUUID();
    loadGoogleIdentity()
      .then((id) => {
        const parent = slot.current;
        if (cancelled || !parent) return;
        id.initialize({
          client_id: clientId,
          nonce,
          ux_mode: "popup",
          use_fedcm_for_button: true,
          context,
          callback: ({ credential }) => {
            startTransition(async () => {
              setState(await signInWithGoogle(credential, nonce, next));
            });
          },
        });
        const render = () => {
          parent.replaceChildren();
          id.renderButton(parent, {
            type: "standard",
            // Google's dark button on the dark theme, its outlined one on the light theme.
            theme: pageIsDark() ? "filled_black" : "outline",
            size: "large",
            shape: "rectangular",
            text: "continue_with",
            logo_alignment: "center",
            locale: "he",
            // Google's button is 200 to 400 px wide.
            width: Math.max(200, Math.min(parent.clientWidth || 400, 400)),
          });
        };
        render();
        const scheme = window.matchMedia(DARK);
        scheme.addEventListener("change", render);
        stopWatching = () => scheme.removeEventListener("change", render);
      })
      .catch(() => {
        if (!cancelled) setState({ status: "error", error: "google_unavailable" });
      });
    return () => {
      cancelled = true;
      stopWatching();
    };
  }, [clientId, next, context]);

  return (
    <div className="flex flex-col gap-5">
      <ActionToast state={state} error={state.error ? t(`errors.${state.error}`) : null} />
      {/* Google's iframe is a light-scheme page. On our dark scheme the browser would paint an
          opaque white backdrop behind it, so the slot declares the iframe's own scheme. */}
      <div
        ref={slot}
        aria-busy={pending}
        className="flex min-h-11 items-center justify-center [color-scheme:light] aria-busy:opacity-60"
      />
      <div className="flex items-center gap-3 text-sm text-ink-muted" aria-hidden="true">
        <span className="h-px flex-1 bg-line" />
        {t("orEmail")}
        <span className="h-px flex-1 bg-line" />
      </div>
    </div>
  );
}
