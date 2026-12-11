import { screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { renderWithProviders } from "@/test/render";

const signInWithGoogle = vi.fn();
vi.mock("./actions", () => ({
  signInWithGoogle: (...args: unknown[]) => signInWithGoogle(...args),
}));

const { GoogleSignIn } = await import("./google-sign-in");

type Config = { client_id: string; nonce: string; callback: (r: { credential: string }) => void };

const initialize = vi.fn<(config: Config) => void>();
const renderButton = vi.fn();

/** jsdom has no matchMedia: fake the system color scheme and let tests flip it. */
function fakeColorScheme(dark: boolean) {
  const listeners = new Set<() => void>();
  const query = {
    get matches() {
      return dark;
    },
    addEventListener: (_: string, fn: () => void) => listeners.add(fn),
    removeEventListener: (_: string, fn: () => void) => listeners.delete(fn),
  };
  window.matchMedia = vi.fn(() => query as unknown as MediaQueryList);
  return (next: boolean) => {
    dark = next;
    listeners.forEach((fn) => fn());
  };
}

describe("GoogleSignIn", () => {
  beforeEach(() => {
    window.google = { accounts: { id: { initialize, renderButton } } };
    fakeColorScheme(false);
  });
  afterEach(() => {
    delete window.google;
    vi.clearAllMocks();
  });

  it("renders Google's button for our client and a fresh nonce", async () => {
    renderWithProviders(<GoogleSignIn clientId="web-client.apps" next="/" context="signin" />);

    await waitFor(() => expect(renderButton).toHaveBeenCalled());
    const config = initialize.mock.calls.at(-1)![0];
    expect(config.client_id).toBe("web-client.apps");
    expect(config.nonce).toMatch(/^[0-9a-f-]{36}$/);
    expect(renderButton.mock.calls.at(-1)![1]).toMatchObject({ locale: "he" });
    expect(screen.getByText("או עם אימייל")).toBeInTheDocument();
  });

  it("uses Google's dark button on the dark theme and follows a theme change", async () => {
    const setDark = fakeColorScheme(true);
    renderWithProviders(<GoogleSignIn clientId="web-client.apps" next="/" context="signin" />);

    await waitFor(() => expect(renderButton).toHaveBeenCalled());
    expect(renderButton.mock.calls.at(-1)![1]).toMatchObject({ theme: "filled_black" });

    setDark(false);
    expect(renderButton.mock.calls.at(-1)![1]).toMatchObject({ theme: "outline" });
  });

  it("sends Google's ID token with the same nonce and shows the error it gets back", async () => {
    signInWithGoogle.mockResolvedValue({ status: "error", error: "oauth_email_required" });
    renderWithProviders(<GoogleSignIn clientId="web-client.apps" next="/r/abc" context="signup" />);
    await waitFor(() => expect(initialize).toHaveBeenCalled());
    const config = initialize.mock.calls.at(-1)![0];

    config.callback({ credential: "header.payload.signature" });

    // Errors show as a toast.
    expect(await screen.findByText(/חשבון ה-Google לא שיתף כתובת מייל מאומתת/)).toBeInTheDocument();
    expect(signInWithGoogle).toHaveBeenCalledWith(
      "header.payload.signature",
      config.nonce,
      "/r/abc",
    );
  });
});
