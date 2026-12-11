"use client";

import { useTranslations } from "next-intl";
import { useEffect, useRef, useState, useTransition } from "react";

import { FormAlert } from "@/components/form";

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
        id.renderButton(parent, {
          type: "standard",
          theme: "outline",
          size: "large",
          shape: "rectangular",
          text: "continue_with",
          logo_alignment: "center",
          locale: "he",
          // Google's button is 200 to 400 px wide.
          width: Math.max(200, Math.min(parent.clientWidth || 400, 400)),
        });
      })
      .catch(() => {
        if (!cancelled) setState({ status: "error", error: "google_unavailable" });
      });
    return () => {
      cancelled = true;
    };
  }, [clientId, next, context]);

  return (
    <div className="flex flex-col gap-5">
      {state.error ? <FormAlert tone="error">{t(`errors.${state.error}`)}</FormAlert> : null}
      <div
        ref={slot}
        aria-busy={pending}
        className="flex min-h-11 items-center justify-center aria-busy:opacity-60"
      />
      <div className="flex items-center gap-3 text-sm text-ink-muted" aria-hidden="true">
        <span className="h-px flex-1 bg-line" />
        {t("orEmail")}
        <span className="h-px flex-1 bg-line" />
      </div>
    </div>
  );
}
