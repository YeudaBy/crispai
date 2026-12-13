import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import type { FormState } from "@/features/auth/form-state";
import { renderWithProviders } from "@/test/render";

import { AnnouncementForm } from "./announcement-form";

const audience = { in_app: 120, push: 30, email: 12, push_available: true };

function setup(overrides = {}) {
  const action = vi.fn<(previous: FormState, form: FormData) => Promise<FormState>>(async () => ({
    status: "done",
    values: { done: "announced" },
  }));
  renderWithProviders(
    <AnnouncementForm audience={{ ...audience, ...overrides }} action={action} />,
  );
  return action;
}

async function fill() {
  await userEvent.type(screen.getByLabelText("כותרת"), "מצב שף חדש");
  await userEvent.type(screen.getByLabelText("תוכן"), "אפשר להגדיל את הטקסט בזמן הבישול.");
}

describe("AnnouncementForm", () => {
  it("shows how many people each channel reaches", () => {
    setup();
    expect(screen.getByRole("checkbox", { name: /פוש/ })).toBeEnabled();
    expect(screen.getByText("(30 משתמשים)")).toBeInTheDocument();
    expect(screen.getByRole("checkbox", { name: /ברשימת ההתראות/ })).toBeChecked();
  });

  it("turns push off when the server has no push keys", () => {
    setup({ push_available: false });
    expect(screen.getByRole("checkbox", { name: /פוש/ })).toBeDisabled();
    expect(screen.getByText(/פוש עוד לא פעיל בשרת/)).toBeInTheDocument();
  });

  it("asks before a real send, and sends nothing on cancel", async () => {
    const action = setup();
    await fill();
    await userEvent.click(screen.getByRole("button", { name: "שליחה" }));
    expect(await screen.findByRole("alertdialog")).toHaveTextContent("לשלוח את ההודעה?");
    await userEvent.click(screen.getByRole("button", { name: "ביטול" }));
    expect(action).not.toHaveBeenCalled();

    await userEvent.click(screen.getByRole("button", { name: "שליחה" }));
    await userEvent.click(await screen.findByRole("button", { name: "כן, לשלוח" }));
    expect(await screen.findByText("ההודעה בדרך.")).toBeInTheDocument();
    const form = action.mock.calls[0]?.[1];
    expect(form?.get("title")).toBe("מצב שף חדש");
    expect(form?.has("channel.in_app")).toBe(true);
    expect(form?.has("only_me")).toBe(false);
  });

  it("sends a test to the sender without asking", async () => {
    const action = setup();
    await fill();
    await userEvent.click(screen.getByRole("checkbox", { name: "שליחה רק אליי" }));
    await userEvent.click(screen.getByRole("button", { name: "שליחה" }));
    expect(screen.queryByRole("alertdialog")).not.toBeInTheDocument();
    await vi.waitFor(() => expect(action).toHaveBeenCalledOnce());
    expect(action.mock.calls[0]?.[1].has("only_me")).toBe(true);
  });
});
