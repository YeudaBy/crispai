import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import { renderWithProviders } from "@/test/render";

import { MobileMenu } from "./mobile-menu";

vi.mock("next/navigation", () => ({ usePathname: () => "/" }));

describe("MobileMenu", () => {
  it("opens a titled sheet and closes when a link is followed", async () => {
    const user = userEvent.setup();
    renderWithProviders(
      <MobileMenu label="תפריט" title="תפריט">
        <a href="#saved">שמורים</a>
      </MobileMenu>,
    );
    expect(screen.queryByRole("dialog")).toBeNull();
    await user.click(screen.getByRole("button", { name: "תפריט" }));
    expect(screen.getByRole("dialog", { name: "תפריט" })).toBeVisible();
    await user.click(screen.getByRole("link", { name: "שמורים" }));
    expect(screen.queryByRole("dialog")).toBeNull();
  });

  it("closes on Escape and returns focus to the button", async () => {
    const user = userEvent.setup();
    renderWithProviders(
      <MobileMenu label="תפריט" title="תפריט">
        <a href="#saved">שמורים</a>
      </MobileMenu>,
    );
    const button = screen.getByRole("button", { name: "תפריט" });
    await user.click(button);
    await user.keyboard("{Escape}");
    expect(screen.queryByRole("dialog")).toBeNull();
    expect(button).toHaveFocus();
  });

  it("pins the footer below the list", async () => {
    const user = userEvent.setup();
    renderWithProviders(
      <MobileMenu label="תפריט" title="תפריט" footer={<a href="#settings">הגדרות</a>}>
        <a href="#saved">שמורים</a>
      </MobileMenu>,
    );
    await user.click(screen.getByRole("button", { name: "תפריט" }));
    const links = screen.getAllByRole("link").map((a) => a.textContent);
    expect(links).toEqual(["שמורים", "הגדרות"]);
  });
});
