import type { Schemas } from "@crispai/api-client";
import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import type { FormState } from "@/features/auth/form-state";
import { renderWithProviders } from "@/test/render";

import { contentHref, ReportCard, type ReportActions } from "./report-card";

const author = {
  id: "00000000-0000-4000-8000-000000000002",
  handle: "dana",
  display_name: "דנה",
  avatar_url: null,
  default_avatar: "pot" as const,
  is_verified_creator: false,
};

function report(overrides: Partial<Schemas["AdminReport"]> = {}): Schemas["AdminReport"] {
  return {
    id: "00000000-0000-4000-8000-000000000001",
    target: {
      type: "comment",
      id: "00000000-0000-4000-8000-000000000003",
      available: true,
      title: "שקשוקה",
      excerpt: "תגובה מעליבה",
      author,
      recipe_id: "00000000-0000-4000-8000-000000000004",
      recipe_slug: "shakshuka",
      moderation_state: "ok",
    },
    reason: "abuse",
    details: "כתב דברים לא יפים",
    urgent: false,
    status: "open",
    reporter: { ...author, id: "00000000-0000-4000-8000-000000000005", display_name: "יוסי" },
    assignee: null,
    resolution_note: null,
    resolved_at: null,
    created_at: "2026-12-10T10:00:00Z",
    open_reports_on_target: 3,
    ...overrides,
  };
}

function actions(): ReportActions & { decide: ReturnType<typeof vi.fn> } {
  return {
    claim: vi.fn(async (): Promise<FormState> => ({ status: "done", values: { done: "claimed" } })),
    decide: vi.fn<(previous: FormState, form: FormData) => Promise<FormState>>(async () => ({
      status: "done",
      values: { done: "hidden" },
    })),
    restore: vi.fn(async (): Promise<FormState> => ({ status: "done" })),
  };
}

describe("ReportCard", () => {
  it("shows what was reported, by whom, and how many others reported it", () => {
    renderWithProviders(<ReportCard report={report()} actions={actions()} />);
    expect(screen.getByRole("heading", { name: "שקשוקה" })).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "שקשוקה" })).toHaveAttribute(
      "href",
      "/r/00000000-0000-4000-8000-000000000004",
    );
    expect(screen.getByText("פוגעני")).toBeInTheDocument();
    expect(screen.getByText("תגובה מעליבה")).toBeInTheDocument();
    expect(screen.getByText("עוד 2 דיווחים פתוחים על אותו תוכן")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "לקחת לטיפול" })).toBeInTheDocument();
    expect(screen.queryByText("דחוף")).not.toBeInTheDocument();
  });

  it("marks an urgent report", () => {
    renderWithProviders(<ReportCard report={report({ urgent: true })} actions={actions()} />);
    expect(screen.getByText("דחוף")).toBeInTheDocument();
  });

  it("sends the note with the chosen decision and confirms it", async () => {
    const card = actions();
    renderWithProviders(<ReportCard report={report()} actions={card} />);
    await userEvent.type(screen.getByLabelText("הסבר להחלטה"), "הטרדה");
    await userEvent.click(screen.getByRole("button", { name: "הסתרת התוכן" }));
    expect(await screen.findByText("התוכן הוסתר.")).toBeInTheDocument();
    const form = card.decide.mock.calls[0]?.[1] as FormData;
    expect(form.get("decision")).toBe("hide");
    expect(form.get("note")).toBe("הטרדה");
  });

  it("shows a missing note next to the field", async () => {
    const card = actions();
    card.decide.mockResolvedValueOnce({ status: "error", fields: { note: "note_required" } });
    renderWithProviders(<ReportCard report={report()} actions={card} />);
    await userEvent.click(screen.getByRole("button", { name: "סגירה בלי הסתרה" }));
    expect(await screen.findByText("כתבו כמה מילים על ההחלטה.")).toBeInTheDocument();
    expect(screen.getByLabelText("הסבר להחלטה")).toHaveAttribute("aria-invalid", "true");
  });

  it("does not offer to hide a user", () => {
    const target = { ...report().target, type: "user" as const, moderation_state: null };
    renderWithProviders(<ReportCard report={report({ target })} actions={actions()} />);
    expect(screen.queryByRole("button", { name: "הסתרת התוכן" })).not.toBeInTheDocument();
    expect(screen.getByRole("button", { name: "דחיית הדיווח" })).toBeInTheDocument();
  });

  it("offers to restore hidden content once the report is closed", () => {
    const target = { ...report().target, moderation_state: "hidden" as const };
    renderWithProviders(
      <ReportCard
        report={report({ target, status: "actioned", resolution_note: "הטרדה" })}
        actions={actions()}
      />,
    );
    expect(screen.queryByRole("button", { name: "הסתרת התוכן" })).not.toBeInTheDocument();
    expect(screen.getByRole("button", { name: "החזרה" })).toBeInTheDocument();
    expect(screen.getByText("מוסתר")).toBeInTheDocument();
  });
});

describe("contentHref", () => {
  it("links users to their profile and drops deleted content", () => {
    const target = report().target;
    expect(contentHref({ ...target, type: "user" })).toBe("/@dana");
    expect(contentHref({ ...target, available: false })).toBeNull();
  });
});
