import { screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it, vi } from "vitest";

import { browserApi } from "@/lib/api/browser";
import { renderWithProviders } from "@/test/render";

import { ReportDialog } from "./report-dialog";

vi.mock("@/lib/api/browser", () => ({ browserApi: { POST: vi.fn() } }));

const post = vi.mocked(browserApi.POST);

describe("ReportDialog", () => {
  beforeEach(() => {
    post.mockReset();
    post.mockResolvedValue({
      data: { id: "r1", status: "open", created_at: "2026-12-14T10:00:00Z" },
      response: new Response(null, { status: 201 }),
    } as never);
  });

  it("sends a plain report as not urgent", async () => {
    renderWithProviders(<ReportDialog targetType="recipe" targetId="x1" onClose={() => {}} />);
    await userEvent.click(screen.getByRole("button", { name: "שליחת דיווח" }));
    await waitFor(() => expect(post).toHaveBeenCalled());
    expect(post.mock.calls[0]?.[1]).toEqual({
      body: { target_type: "recipe", target_id: "x1", reason: "spam", urgent: false },
    });
  });

  it("marks the report urgent when the box is ticked", async () => {
    renderWithProviders(<ReportDialog targetType="comment" targetId="c1" onClose={() => {}} />);
    await userEvent.click(screen.getByRole("radio", { name: "מסוכן" }));
    await userEvent.click(screen.getByRole("checkbox", { name: /דחוף/ }));
    await userEvent.click(screen.getByRole("button", { name: "שליחת דיווח" }));
    await waitFor(() => expect(post).toHaveBeenCalled());
    expect(post.mock.calls[0]?.[1]).toEqual({
      body: { target_type: "comment", target_id: "c1", reason: "dangerous", urgent: true },
    });
    expect(await screen.findByText("תודה, הדיווח התקבל ויטופל.")).toBeInTheDocument();
  });
});
