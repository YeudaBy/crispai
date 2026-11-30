import { act, fireEvent, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { recipeFixture } from "@/test/fixtures";
import { renderWithProviders } from "@/test/render";

import { CookingMode } from "./cooking-mode";
import { sessionKey } from "./session";

const push = vi.fn();
vi.mock("@/i18n/navigation", () => ({ useRouter: () => ({ push }) }));

const recipe = recipeFixture();
const next = () => fireEvent.keyDown(window, { key: "ArrowRight" });
const progress = () => screen.queryByText(/^Step \d of \d$/)?.textContent;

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
    expect(screen.getByRole("heading", { name: "Get everything ready" })).toBeInTheDocument();
    expect(screen.getAllByRole("checkbox")).toHaveLength(4);

    fireEvent.click(screen.getByRole("button", { name: "Let's cook" }));
    expect(progress()).toBe("Step 1 of 3");
    expect(
      screen.getByText("Heat the oil and simmer the tomatoes 10 minutes."),
    ).toBeInTheDocument();
    expect(screen.getByRole("heading", { name: "You'll need" })).toBeInTheDocument();
    expect(screen.getByText("800 g tomatoes")).toBeInTheDocument();

    next();
    expect(progress()).toBe("Step 2 of 3");
    next(); // keys and buttons are deliberate: no double-tap guard
    expect(screen.getByText("To serve")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Next step" }));
    expect(screen.getByRole("heading", { name: /Done!/ })).toBeInTheDocument();
  });

  it("ignores an accidental second tap on the reading area within 300 ms", async () => {
    renderWithProviders(<CookingMode recipe={recipe} backHref="/r/x" />);
    fireEvent.click(screen.getByRole("button", { name: "Let's cook" }));
    const main = screen.getByRole("main");
    main.getBoundingClientRect = () => ({ left: 0, top: 0, width: 900, height: 600 }) as DOMRect;
    const tapRight = () => {
      fireEvent.pointerDown(main, { clientX: 850, clientY: 100 });
      fireEvent.pointerUp(main, { clientX: 850, clientY: 100 });
    };
    tapRight();
    expect(progress()).toBe("Step 2 of 3");
    tapRight(); // too soon: ignored
    expect(progress()).toBe("Step 2 of 3");
    await advance();
    tapRight();
    expect(progress()).toBe("Step 3 of 3");
    fireEvent.pointerDown(main, { clientX: 450, clientY: 100 }); // middle third: reading only
    fireEvent.pointerUp(main, { clientX: 450, clientY: 100 });
    expect(progress()).toBe("Step 3 of 3");
  });

  it("uses mirrored arrow keys for right-to-left recipes", async () => {
    renderWithProviders(
      <CookingMode recipe={recipeFixture({ language: "he" })} backHref="/r/x" />,
      "he",
    );
    fireEvent.click(screen.getByRole("button", { name: "יאללה מבשלים" }));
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
    expect(screen.getByText("You were on step 3.")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Resume" }));
    expect(progress()).toBe("Step 3 of 3");
  });

  it("starts over on request", () => {
    window.localStorage.setItem(
      sessionKey(recipe.id),
      JSON.stringify({ step: 2, updatedAt: Date.now() }),
    );
    renderWithProviders(<CookingMode recipe={recipe} backHref="/r/x" />);
    fireEvent.click(screen.getByRole("button", { name: "Start over" }));
    expect(screen.getByRole("heading", { name: "Get everything ready" })).toBeInTheDocument();
  });

  it("runs a step timer that rings when it ends", async () => {
    renderWithProviders(<CookingMode recipe={recipe} backHref="/r/x" />);
    fireEvent.click(screen.getByRole("button", { name: "Let's cook" }));
    fireEvent.click(screen.getByRole("button", { name: /Start a 10 min timer/ }));
    expect(screen.getByRole("timer")).toHaveTextContent("10:00");
    expect(screen.getByRole("button", { name: /Start a 10 min timer/ })).toBeDisabled();
    await advance(600_000);
    expect(screen.getByRole("alert")).toHaveTextContent("Simmer is done!");
    fireEvent.click(screen.getByRole("button", { name: "Stop alarm" }));
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
  });

  it("jumps to a step from the overview", async () => {
    const user = userEvent.setup({ advanceTimers: vi.advanceTimersByTime });
    renderWithProviders(<CookingMode recipe={recipe} backHref="/r/x" />);
    await user.click(screen.getByRole("button", { name: "All steps" }));
    await user.click(screen.getByRole("button", { name: /Sprinkle with parsley/ }));
    expect(progress()).toBe("Step 3 of 3");
  });

  it("asks before leaving while a timer runs", () => {
    const confirm = vi.spyOn(window, "confirm").mockReturnValue(false);
    renderWithProviders(<CookingMode recipe={recipe} backHref="/r/x" />);
    fireEvent.click(screen.getByRole("button", { name: "Let's cook" }));
    fireEvent.click(screen.getByRole("button", { name: /Start a 10 min timer/ }));
    fireEvent.click(screen.getByRole("button", { name: "Exit cooking mode" }));
    expect(confirm).toHaveBeenCalled();
    expect(push).not.toHaveBeenCalled();
    confirm.mockReturnValue(true);
    fireEvent.click(screen.getByRole("button", { name: "Exit cooking mode" }));
    expect(push).toHaveBeenCalledWith("/r/x");
  });
});
