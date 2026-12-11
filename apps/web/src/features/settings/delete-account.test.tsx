import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import { renderWithProviders } from "@/test/render";

const deleteAccount = vi.fn();
vi.mock("./actions", () => ({ deleteAccount: (...args: unknown[]) => deleteAccount(...args) }));

const { DeleteAccount } = await import("./delete-account");

describe("DeleteAccount", () => {
  it("asks before deleting and can be cancelled", async () => {
    renderWithProviders(<DeleteAccount />);
    await userEvent.click(screen.getByRole("button", { name: "מחיקת החשבון" }));
    expect(screen.getByText(/תוך 30 יום/)).toBeInTheDocument();
    await userEvent.click(screen.getByRole("button", { name: "ביטול" }));
    expect(deleteAccount).not.toHaveBeenCalled();
    expect(screen.getByRole("button", { name: "מחיקת החשבון" })).toBeInTheDocument();
  });

  it("deletes on the second press and shows an error if it fails", async () => {
    deleteAccount.mockResolvedValue({ status: "error", error: "generic" });
    renderWithProviders(<DeleteAccount />);
    await userEvent.click(screen.getByRole("button", { name: "מחיקת החשבון" }));
    await userEvent.click(screen.getByRole("button", { name: "כן, למחוק את החשבון" }));
    expect(deleteAccount).toHaveBeenCalledTimes(1);
    expect(await screen.findByRole("alert")).toHaveTextContent("לא הצלחנו למחוק");
  });
});
