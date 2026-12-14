import { screen, within } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { renderWithProviders } from "@/test/render";

import messages from "../../../messages/he.json";
import { BetaGuide, TESTERS_GROUP_URL } from "./beta-guide";

const text = messages.beta;

describe("BetaGuide", () => {
  it("shows the three steps in order", () => {
    renderWithProviders(<BetaGuide playOptInUrl={null} />);
    expect(screen.getByRole("heading", { level: 1, name: text.title })).toBeInTheDocument();
    const items = within(screen.getByRole("list")).getAllByRole("listitem");
    expect(items.map((li) => within(li).getByRole("heading").textContent)).toEqual([
      text.steps.group.title,
      text.steps.play.title,
      text.steps.stay.title,
    ]);
  });

  it("links to the testers group in a new tab", () => {
    renderWithProviders(<BetaGuide playOptInUrl={null} />);
    const link = screen.getByRole("link", { name: text.steps.group.cta });
    expect(link).toHaveAttribute("href", TESTERS_GROUP_URL);
    expect(link).toHaveAttribute("target", "_blank");
    expect(link).toHaveAttribute("rel", expect.stringContaining("noopener"));
  });

  it("says the Play link is coming while there is no build in the closed test", () => {
    renderWithProviders(<BetaGuide playOptInUrl={null} />);
    expect(screen.getByText(text.steps.play.soon)).toBeInTheDocument();
    expect(screen.queryByRole("link", { name: text.steps.play.cta })).not.toBeInTheDocument();
  });

  it("links to the Play opt-in page once it exists", () => {
    const url = "https://play.google.com/apps/testing/com.yeudaby.crispai";
    renderWithProviders(<BetaGuide playOptInUrl={url} />);
    expect(screen.getByRole("link", { name: text.steps.play.cta })).toHaveAttribute("href", url);
    expect(screen.queryByText(text.steps.play.soon)).not.toBeInTheDocument();
  });

  it("explains updates, feedback and what to check when Play shows nothing", () => {
    renderWithProviders(<BetaGuide playOptInUrl={null} />);
    for (const key of ["updates", "feedback", "account", "trouble"] as const) {
      expect(screen.getByRole("heading", { level: 2, name: text[key].title })).toBeInTheDocument();
    }
    expect(screen.getByRole("link", { name: text.feedback.email })).toHaveAttribute(
      "href",
      `mailto:${text.feedback.email}`,
    );
  });
});
