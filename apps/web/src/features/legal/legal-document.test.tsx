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

  it("lists the website, the app and email as ways to delete the account", () => {
    renderWithProviders(<LegalDocument namespace="accountDeletion" />);
    const steps = screen.getByRole("heading", { name: "איך מוחקים את החשבון" }).parentElement!;
    const items = within(within(steps).getByRole("list")).getAllByRole("listitem");
    expect(items).toHaveLength(3);
    expect(items[0]).toHaveTextContent(/^באתר:/);
    expect(items[1]).toHaveTextContent(/^באפליקציה:/);
    expect(items[2]).toHaveTextContent(/אימייל/);
  });
});
