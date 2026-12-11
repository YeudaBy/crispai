import { screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";

import { renderWithProviders } from "@/test/render";

import { FloatingNav } from "./floating-nav";

const path = vi.hoisted(() => ({ current: "/search" }));
vi.mock("next/navigation", () => ({ usePathname: () => path.current }));

describe("FloatingNav", () => {
  it("names every destination and shows the label only on the active one", () => {
    path.current = "/search";
    renderWithProviders(<FloatingNav signedIn />);
    const nav = screen.getByRole("navigation", { name: "ניווט ראשי" });
    const active = screen.getByRole("link", { name: "חיפוש" });
    expect(active).toHaveAttribute("aria-current", "page");
    expect(active).toHaveTextContent("חיפוש");
    const home = screen.getByRole("link", { name: "בית" });
    expect(home).not.toHaveAttribute("aria-current");
    expect(home.textContent).toBe("");
    for (const name of ["מתכון חדש", "שמורים", "קניות"]) {
      expect(screen.getByRole("link", { name })).toBeInTheDocument();
    }
    expect(nav.querySelectorAll("a")).toHaveLength(5);
  });

  it("offers the pantry and sign-in to visitors", () => {
    path.current = "/";
    renderWithProviders(<FloatingNav signedIn={false} />);
    expect(screen.getByRole("link", { name: "בית" })).toHaveAttribute("aria-current", "page");
    expect(screen.getByRole("link", { name: "מה יש לי" })).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "התחברות" })).toBeInTheDocument();
  });

  it("steps aside for the editor's own bar", () => {
    path.current = "/recipes/abc/edit";
    const { container } = renderWithProviders(<FloatingNav signedIn />);
    expect(container.querySelector("nav")).toBeNull();
  });
});
