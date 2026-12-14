import { screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import type { FormState } from "@/features/auth/form-state";
import { renderWithProviders } from "@/test/render";

import { CodeForm } from "./code-form";

type Action = (previous: FormState, form: FormData) => Promise<FormState>;

const wrong: FormState = { status: "error", fields: { code: "mfa_code_invalid" } };

function setup(action: Action) {
  renderWithProviders(<CodeForm action={action} submitLabel="אימות" />);
  return screen.getByLabelText("קוד מהאפליקציה");
}

const sentCodes = (action: ReturnType<typeof vi.fn<Action>>) =>
  action.mock.calls.map(([, form]) => form.get("code"));

describe("CodeForm", () => {
  it("checks the code as soon as the sixth digit is typed", async () => {
    const action = vi.fn<Action>(async () => wrong);
    const input = setup(action);
    await userEvent.type(input, "12345");
    expect(action).not.toHaveBeenCalled();
    await userEvent.type(input, "6");
    await waitFor(() => expect(sentCodes(action)).toEqual(["123456"]));
  });

  it("checks a pasted code with a space in it", async () => {
    const action = vi.fn<Action>(async () => wrong);
    const input = setup(action);
    await userEvent.click(input);
    await userEvent.paste("123 456");
    await waitFor(() => expect(sentCodes(action)).toEqual(["123 456"]));
  });

  it("sends a wrong code once, and the next code on its own", async () => {
    const action = vi.fn<Action>(async () => wrong);
    const input = setup(action);
    await userEvent.type(input, "123456");
    expect(
      await screen.findByText("הקוד לא נכון או שכבר פג. נסו את הקוד הבא שמופיע באפליקציה."),
    ).toBeInTheDocument();
    // Deleting a digit and typing it back is the same code: it is not sent again by itself.
    await userEvent.type(input, "{backspace}6");
    expect(action).toHaveBeenCalledTimes(1);
    await userEvent.clear(input);
    await userEvent.type(input, "654321");
    await waitFor(() => expect(sentCodes(action)).toEqual(["123456", "654321"]));
  });

  it("still sends with the button", async () => {
    const action = vi.fn<Action>(async () => wrong);
    const input = setup(action);
    await userEvent.type(input, "123");
    await userEvent.click(screen.getByRole("button", { name: "אימות" }));
    await waitFor(() => expect(sentCodes(action)).toEqual(["123"]));
  });
});
