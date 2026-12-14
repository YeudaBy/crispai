import { screen } from "@testing-library/react";

import { renderWithProviders } from "@/test/render";

import { GroupHeader } from "./chat-group";
import { GroupInfo } from "./group-info";

it("shows the chat's top bar as a group, opening its details", () => {
  renderWithProviders(<GroupHeader scope="everyone" />);
  expect(screen.getByRole("heading", { name: "What's cooking?" })).toBeInTheDocument();
  expect(screen.getByText(/מכל קריספי/)).toBeInTheDocument();
  expect(screen.getByRole("link", { name: /What's cooking\?/ })).toHaveAttribute(
    "href",
    "/feed/info?tab=everyone",
  );
});

it("explains the chat, how to show up, whose messages to see and who sees you", () => {
  renderWithProviders(<GroupInfo scope="following" visibility="anonymous" />);
  expect(screen.getByRole("heading", { name: "What's cooking?" })).toBeInTheDocument();
  expect(screen.getByRole("heading", { name: "מה רואים כאן" })).toBeInTheDocument();
  expect(screen.getByText(/„בישלתי את זה!”/)).toBeInTheDocument();
  expect(screen.getByText("מפרסמים מתכון חדש.")).toBeInTheDocument();
  expect(screen.getByText("כותבים תגובה על מתכון.")).toBeInTheDocument();

  const following = screen.getByRole("link", { name: /האנשים שבמעקב/ });
  expect(following).toHaveAttribute("href", "/feed");
  expect(following).toHaveAttribute("aria-current", "true");
  expect(screen.getByRole("link", { name: /כל קריספי/ })).toHaveAttribute(
    "href",
    "/feed?tab=everyone",
  );

  expect(screen.getByText("כרגע: כולם, בלי שם")).toBeInTheDocument();
  expect(screen.getByRole("link", { name: "שינוי בהגדרות" })).toHaveAttribute(
    "href",
    "/settings#activity",
  );
  expect(screen.getByRole("link", { name: "חזרה לשיחה" })).toHaveAttribute("href", "/feed");
});

it("asks a signed-out visitor to sign in for the people they follow", () => {
  renderWithProviders(<GroupInfo scope="everyone" visibility={null} />);
  expect(screen.queryByRole("link", { name: /האנשים שבמעקב/ })).not.toBeInTheDocument();
  expect(screen.queryByText(/כרגע:/)).not.toBeInTheDocument();
  expect(screen.getByRole("link", { name: "התחברו" })).toHaveAttribute(
    "href",
    "/login?next=/feed/info",
  );
  expect(screen.getByRole("link", { name: "התחברות" })).toBeInTheDocument();
});
