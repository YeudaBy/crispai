import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";

import { renderWithProviders } from "@/test/render";

import { ProfileActions } from "./profile-actions";

const post = vi.fn();
const refresh = vi.fn();
vi.mock("@/lib/api/browser", () => ({
  browserApi: { POST: (...a: unknown[]) => post(...a), DELETE: vi.fn(), GET: vi.fn() },
}));
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), refresh }),
  usePathname: () => "/",
}));

const ok = (data: unknown) => ({ data, response: new Response(null) });
const rel = { following: false, followed_by: false, blocked: false };

beforeEach(() => {
  post.mockReset();
  Object.defineProperty(navigator, "vibrate", { value: vi.fn(), configurable: true });
});

it("follows with one tap, then shows the following state", async () => {
  post.mockResolvedValue(ok({ ...rel, following: true }));
  renderWithProviders(
    <ProfileActions userId="u1" name="דנה" isMe={false} initial={rel} signedIn />,
  );

  await userEvent.click(screen.getByRole("button", { name: "מעקב" }));

  expect(post).toHaveBeenCalledWith("/v1/users/{user_id}/follow", expect.anything());
  expect(screen.getByRole("button", { name: "במעקב" })).toHaveAttribute("aria-pressed", "true");
  expect(navigator.vibrate).toHaveBeenCalled();
});

it("asks before blocking and keeps report in the menu", async () => {
  post.mockResolvedValue(ok({ ...rel, blocked: true }));
  renderWithProviders(
    <ProfileActions userId="u1" name="דנה" isMe={false} initial={rel} signedIn />,
  );

  await userEvent.click(screen.getByRole("button", { name: "עוד פעולות" }));
  expect(screen.getAllByRole("menuitem").map((i) => i.textContent?.trim())).toEqual([
    "חסימה",
    "דיווח",
  ]);
  await userEvent.click(screen.getByRole("menuitem", { name: "חסימה" }));
  expect(screen.getByRole("alertdialog")).toHaveTextContent("לחסום את דנה?");
  await userEvent.click(screen.getByRole("button", { name: "חסימה" }));
  expect(post).toHaveBeenCalledWith("/v1/users/{user_id}/block", expect.anything());
  expect(await screen.findByRole("button", { name: "ביטול חסימה" })).toBeInTheDocument();
});

it("gives you edit and share on your own profile", () => {
  renderWithProviders(<ProfileActions userId="u1" name="דנה" isMe initial={null} signedIn />);
  expect(screen.getByRole("link", { name: /עריכת פרופיל/ })).toHaveAttribute(
    "href",
    "/settings/profile",
  );
  expect(screen.getByRole("button", { name: "שיתוף פרופיל" })).toBeInTheDocument();
  expect(screen.queryByRole("button", { name: "מעקב" })).not.toBeInTheDocument();
});
