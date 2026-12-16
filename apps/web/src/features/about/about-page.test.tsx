import { fireEvent, screen, within } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { renderWithProviders } from "@/test/render";

import messages from "../../../messages/he.json";
import { AboutPage } from "./about-page";

const t = messages.about;
const categories = [
  { id: "1", slug: "baking", name: "אפייה" },
  { id: "2", slug: "gluten_free_soon", name: "חדש" },
];

describe("AboutPage", () => {
  it("leads with the product and links to the site and the Android beta", () => {
    renderWithProviders(<AboutPage categories={categories} signedIn={false} />);
    expect(screen.getByRole("heading", { level: 1, name: t.hero.title })).toBeInTheDocument();
    expect(screen.getByRole("link", { name: t.nav.home })).toHaveAttribute("href", "/");
    expect(screen.getByRole("link", { name: t.hero.ctaStart })).toHaveAttribute("href", "/");
    expect(screen.getByRole("link", { name: t.hero.ctaAndroid })).toHaveAttribute("href", "/beta");
    expect(screen.getByRole("link", { name: t.android.cta })).toHaveAttribute("href", "/beta");
    expect(screen.getByRole("link", { name: t.closing.ctaSignUp })).toHaveAttribute(
      "href",
      "/register",
    );
  });

  it("drops the sign-up button for someone already signed in", () => {
    renderWithProviders(<AboutPage categories={categories} signedIn />);
    expect(screen.queryByRole("link", { name: t.closing.ctaSignUp })).not.toBeInTheDocument();
  });

  it("links each category to its browse page, with or without a drawing", () => {
    renderWithProviders(<AboutPage categories={categories} signedIn={false} />);
    const list = screen.getByRole("list", { name: t.browse.label });
    expect(within(list).getByRole("link", { name: "אפייה" })).toHaveAttribute(
      "href",
      "/recipes/baking",
    );
    expect(within(list).getByRole("link", { name: "חדש" })).toHaveAttribute(
      "href",
      "/recipes/gluten-free-soon",
    );
  });

  it("shows at most eight categories", () => {
    const many = Array.from({ length: 11 }, (_, i) => ({
      id: String(i),
      slug: `cat_${i}`,
      name: `קטגוריה ${i}`,
    }));
    renderWithProviders(<AboutPage categories={many} signedIn={false} />);
    const list = screen.getByRole("list", { name: t.browse.label });
    expect(within(list).getAllByRole("link")).toHaveLength(8);
  });

  it("shows a cooked post with its reactions in the feed example", () => {
    renderWithProviders(<AboutPage categories={[]} signedIn={false} />);
    const feed = screen.getByRole("figure", { name: t.share.demoLabel });
    expect(within(feed).getByRole("img", { name: t.share.cookedPhotoAlt })).toBeInTheDocument();
    const reactions = within(feed).getByRole("list", { name: t.share.reactionsLabel });
    expect(within(reactions).getByText("❤️ 9")).toBeInTheDocument();
    expect(within(feed).getByText(t.share.forkTitle)).toBeInTheDocument();
  });

  it("leaves out the category strip when the taxonomy could not load", () => {
    renderWithProviders(<AboutPage categories={[]} signedIn={false} />);
    expect(screen.queryByRole("heading", { name: t.browse.title })).not.toBeInTheDocument();
  });

  it("scales the demo ingredients when servings change", () => {
    renderWithProviders(<AboutPage categories={[]} signedIn={false} />);
    const demo = screen.getByRole("region", { name: t.scale.demoLabel });
    expect(within(demo).getByText("800 גרם עגבניות מרוסקות")).toBeInTheDocument();
    fireEvent.click(within(demo).getByRole("button", { name: t.scale.more }));
    fireEvent.click(within(demo).getByRole("button", { name: t.scale.more }));
    expect(within(demo).getByText('1.2 ק"ג עגבניות מרוסקות')).toBeInTheDocument();
    expect(within(demo).getByText("6 מנות")).toBeInTheDocument();
  });

  it("steps through the cooking demo and starts its timer", () => {
    renderWithProviders(<AboutPage categories={[]} signedIn={false} />);
    const demo = screen.getByRole("region", { name: t.cookDemo.label });
    const steps = t.cookDemo.steps;
    expect(within(demo).getByText(steps[0]!.text)).toBeInTheDocument();
    expect(within(demo).getByRole("button", { name: t.cookDemo.back })).toBeDisabled();
    fireEvent.click(within(demo).getByRole("button", { name: t.cookDemo.next }));
    expect(within(demo).getByText(steps[1]!.text)).toBeInTheDocument();
    const timer = within(demo).getByRole("button", { name: /12/ });
    fireEvent.click(timer);
    expect(timer).toHaveTextContent("12:00");
    expect(timer).toBeDisabled();
  });
});
