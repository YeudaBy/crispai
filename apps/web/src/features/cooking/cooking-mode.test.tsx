import { act, fireEvent, screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { recipeFixture } from "@/test/fixtures";
import { renderWithProviders } from "@/test/render";

import { CookingMode } from "./cooking-mode";
import { sessionKey } from "./session";

const push = vi.fn();
vi.mock("next/navigation", () => ({ useRouter: () => ({ push }) }));

const recipe = recipeFixture();
const next = () => fireEvent.keyDown(window, { key: "ArrowRight" });
const progress = () => screen.queryByText(/^שלב \d מתוך \d$/)?.textContent;

beforeEach(() => {
  vi.useFakeTimers({ shouldAdvanceTime: true, now: new Date("2026-11-30T12:00:00Z") });
  push.mockReset();
});
afterEach(() => vi.useRealTimers());

async function advance(ms = 400) {
  await act(async () => {
    vi.advanceTimersByTime(ms); // past the 300 ms double-tap guard
  });
}

describe("CookingMode", () => {
  it("goes from mise en place through every step to the done screen", async () => {
    renderWithProviders(<CookingMode recipe={recipe} backHref="/r/x" />);
    expect(screen.getByRole("heading", { name: "מכינים הכול מראש" })).toBeInTheDocument();
    expect(screen.getAllByRole("checkbox")).toHaveLength(4);

    fireEvent.click(screen.getByRole("button", { name: "יאללה, מתחילים" }));
    expect(progress()).toBe("שלב 1 מתוך 3");
    expect(
      screen.getByText("Heat the oil and simmer the tomatoes 10 minutes."),
    ).toBeInTheDocument();
    expect(screen.getByRole("heading", { name: "צריך לשלב הזה" })).toBeInTheDocument();
    expect(screen.getByText("800 g tomatoes")).toBeInTheDocument();

    next();
    expect(progress()).toBe("שלב 2 מתוך 3");
    next(); // keys and buttons are deliberate: no double-tap guard
    expect(screen.getByText("To serve")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "לשלב הבא" }));
    expect(screen.getByRole("heading", { name: /סיימתם!/ })).toBeInTheDocument();
  });

  it("ignores an accidental second tap on the reading area within 300 ms", async () => {
    renderWithProviders(<CookingMode recipe={recipe} backHref="/r/x" />);
    fireEvent.click(screen.getByRole("button", { name: "יאללה, מתחילים" }));
    const main = screen.getByRole("main");
    main.getBoundingClientRect = () => ({ left: 0, top: 0, width: 900, height: 600 }) as DOMRect;
    const tapRight = () => {
      fireEvent.pointerDown(main, { clientX: 850, clientY: 100 });
      fireEvent.pointerUp(main, { clientX: 850, clientY: 100 });
    };
    tapRight();
    expect(progress()).toBe("שלב 2 מתוך 3");
    tapRight(); // too soon: ignored
    expect(progress()).toBe("שלב 2 מתוך 3");
    await advance();
    tapRight();
    expect(progress()).toBe("שלב 3 מתוך 3");
    fireEvent.pointerDown(main, { clientX: 450, clientY: 100 }); // middle third: reading only
    fireEvent.pointerUp(main, { clientX: 450, clientY: 100 });
    expect(progress()).toBe("שלב 3 מתוך 3");
  });

  it("pinches the step text bigger, keeps the size, and does not turn the page", async () => {
    renderWithProviders(<CookingMode recipe={recipe} backHref="/r/x" />);
    fireEvent.click(screen.getByRole("button", { name: "יאללה, מתחילים" }));
    await advance();
    const main = screen.getByRole("main");
    main.getBoundingClientRect = () => ({ left: 0, top: 0, width: 900, height: 600 }) as DOMRect;
    const text = screen.getByText("Heat the oil and simmer the tomatoes 10 minutes.");
    expect(text).toHaveStyle({ fontSize: "28px" });

    // Two fingers in the left third (the "next" zone in an LTR recipe), moving apart.
    fireEvent.pointerDown(main, { pointerId: 1, clientX: 100, clientY: 200 });
    fireEvent.pointerDown(main, { pointerId: 2, clientX: 200, clientY: 200 });
    fireEvent.pointerMove(main, { pointerId: 2, clientX: 250, clientY: 200 });
    expect(text).toHaveStyle({ fontSize: "42px" }); // spread 100 -> 150: 28 x 1.5
    fireEvent.pointerUp(main, { pointerId: 2, clientX: 250, clientY: 200 });
    fireEvent.pointerUp(main, { pointerId: 1, clientX: 100, clientY: 200 });

    expect(progress()).toBe("שלב 1 מתוך 3");
    expect(text).toHaveStyle({ fontSize: "42px" });
    expect(JSON.parse(localStorage.getItem("crispai.cook.prefs")!)).toMatchObject({ fontSize: 42 });
    localStorage.removeItem("crispai.cook.prefs");
  });

  it("uses mirrored arrow keys for right-to-left recipes", async () => {
    renderWithProviders(<CookingMode recipe={recipeFixture({ language: "he" })} backHref="/r/x" />);
    fireEvent.click(screen.getByRole("button", { name: "יאללה, מתחילים" }));
    await advance();
    fireEvent.keyDown(window, { key: "ArrowLeft" });
    expect(screen.getByText("שלב 2 מתוך 3")).toBeInTheDocument();
  });

  it("offers to resume a recent session", async () => {
    window.localStorage.setItem(
      sessionKey(recipe.id),
      JSON.stringify({ step: 2, updatedAt: Date.now() - 60_000 }),
    );
    renderWithProviders(<CookingMode recipe={recipe} backHref="/r/x" />);
    expect(screen.getByText("הייתם בשלב 3.")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "המשך" }));
    expect(progress()).toBe("שלב 3 מתוך 3");
  });

  it("starts over on request", () => {
    window.localStorage.setItem(
      sessionKey(recipe.id),
      JSON.stringify({ step: 2, updatedAt: Date.now() }),
    );
    renderWithProviders(<CookingMode recipe={recipe} backHref="/r/x" />);
    fireEvent.click(screen.getByRole("button", { name: "מההתחלה" }));
    expect(screen.getByRole("heading", { name: "מכינים הכול מראש" })).toBeInTheDocument();
  });

  it("runs a step timer that rings when it ends", async () => {
    renderWithProviders(<CookingMode recipe={recipe} backHref="/r/x" />);
    fireEvent.click(screen.getByRole("button", { name: "יאללה, מתחילים" }));
    fireEvent.click(screen.getByRole("button", { name: /הפעלת טיימר/ }));
    expect(screen.getByRole("timer")).toHaveTextContent("10:00");
    expect(screen.getByRole("button", { name: /הפעלת טיימר/ })).toBeDisabled();
    await advance(600_000);
    expect(screen.getByRole("alert")).toHaveTextContent("Simmer – הזמן נגמר!");
    fireEvent.click(screen.getByRole("button", { name: "עצירת התראה" }));
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
  });

  it("jumps to a step from the overview", async () => {
    const user = userEvent.setup({ advanceTimers: vi.advanceTimersByTime });
    renderWithProviders(<CookingMode recipe={recipe} backHref="/r/x" />);
    await user.click(screen.getByRole("button", { name: "כל השלבים" }));
    await user.click(screen.getByRole("button", { name: /Sprinkle with parsley/ }));
    expect(progress()).toBe("שלב 3 מתוך 3");
  });

  it("asks before leaving while a timer runs", async () => {
    const user = userEvent.setup();
    renderWithProviders(<CookingMode recipe={recipe} backHref="/r/x" />);
    await user.click(screen.getByRole("button", { name: "יאללה, מתחילים" }));
    await user.click(screen.getByRole("button", { name: /הפעלת טיימר/ }));
    await user.click(screen.getByRole("button", { name: "יציאה ממצב שף" }));
    const dialog = await screen.findByRole("alertdialog", { name: /יש טיימרים פעילים/ });
    await user.click(within(dialog).getByRole("button", { name: "ביטול" }));
    expect(push).not.toHaveBeenCalled();
    await user.click(screen.getByRole("button", { name: "יציאה ממצב שף" }));
    await user.click(await screen.findByRole("button", { name: "אישור" }));
    expect(push).toHaveBeenCalledWith("/r/x");
  });

  it("shows a step's video, which plays only when tapped and never turns the page", async () => {
    const withClip = recipeFixture();
    withClip.step_sections[0]!.steps[0]!.media = {
      media_id: "media-1",
      kind: "video",
      url: "/media/u/a/b/lg.webp",
      urls: { md: "/media/u/a/b/md.webp", lg: "/media/u/a/b/lg.webp" },
      video_url: "/media/u/a/b/video.mp4",
      duration_ms: 24_000,
      width: 720,
      height: 1280,
    };
    renderWithProviders(<CookingMode recipe={withClip} backHref="/r/x" />);
    fireEvent.click(screen.getByRole("button", { name: "יאללה, מתחילים" }));
    await advance();

    const clip = document.querySelector("video");
    expect(clip).not.toBeNull();
    expect(clip).toHaveAttribute("src", "/media/u/a/b/video.mp4");
    expect(clip).toHaveAttribute("poster", "/media/u/a/b/lg.webp");
    expect(clip).toHaveAttribute("preload", "none");
    expect(clip).toHaveAttribute("aria-label", "סרטון לשלב 1");
    expect(clip).not.toHaveAttribute("autoplay");
    expect(screen.getByText("סרטון · 0:24")).toBeInTheDocument();

    const main = screen.getByRole("main");
    main.getBoundingClientRect = () => ({ left: 0, top: 0, width: 900, height: 600 }) as DOMRect;
    fireEvent.pointerDown(clip!, { clientX: 850, clientY: 100 });
    fireEvent.pointerUp(clip!, { clientX: 850, clientY: 100 });
    fireEvent.keyDown(clip!, { key: "ArrowRight" });
    expect(progress()).toBe("שלב 1 מתוך 3");

    next();
    expect(progress()).toBe("שלב 2 מתוך 3");
    expect(document.querySelector("video")).toBeNull();
  });
});
