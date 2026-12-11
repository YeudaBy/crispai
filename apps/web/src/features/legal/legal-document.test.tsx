import { screen, within } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { renderWithProviders } from "@/test/render";

import messages from "../../../messages/he.json";
import { LegalDocument } from "./legal-document";

describe("LegalDocument", () => {
  it.each(["terms", "accountDeletion"] as const)("renders every %s section", (namespace) => {
    renderWithProviders(<LegalDocument namespace={namespace} />);
    const text = messages[namespace];
    expect(screen.getByRole("heading", { level: 1, name: text.title })).toBeInTheDocument();
    const headings = screen.getAllByRole("heading", { level: 2 }).map((h) => h.textContent);
    expect(headings).toEqual([...text.sections.map((s) => s.heading), text.contactHeading]);
  });

  it("numbers the account deletion steps", () => {
    renderWithProviders(<LegalDocument namespace="accountDeletion" />);
    const steps = screen.getByRole("heading", { name: "איך מבקשים מחיקה" }).parentElement!;
    const list = within(steps).getByRole("list");
    expect(list.tagName).toBe("OL");
    expect(within(list).getAllByRole("listitem")).toHaveLength(3);
  });
});
