import { screen, within } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { renderWithProviders } from "@/test/render";

import messages from "../../../messages/he.json";
import { PrivacyPolicy } from "./privacy-policy";

describe("PrivacyPolicy", () => {
  it("renders every section under one page heading", () => {
    renderWithProviders(<PrivacyPolicy />);
    expect(screen.getByRole("heading", { level: 1, name: "מדיניות פרטיות" })).toBeInTheDocument();
    const headings = screen.getAllByRole("heading", { level: 2 }).map((h) => h.textContent);
    expect(headings).toEqual([
      ...messages.privacy.sections.map((s) => s.heading),
      messages.privacy.contactHeading,
    ]);
  });

  it("links to the contact address, left-to-right", () => {
    renderWithProviders(<PrivacyPolicy />);
    const contact = screen.getByRole("heading", { name: "יצירת קשר" }).parentElement!;
    const link = within(contact).getByRole("link", { name: "me@yeudaby.com" });
    expect(link).toHaveAttribute("href", "mailto:me@yeudaby.com");
    expect(link).toHaveAttribute("dir", "ltr");
  });
});
