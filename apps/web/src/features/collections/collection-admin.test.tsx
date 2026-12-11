import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";

import { renderWithProviders } from "@/test/render";

import { CollectionAdmin } from "./collection-admin";

const patch = vi.fn();
const refresh = vi.fn();
vi.mock("@/lib/api/browser", () => ({
  browserApi: { PATCH: (...a: unknown[]) => patch(...a), DELETE: vi.fn() },
}));
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), refresh }),
  usePathname: () => "/c/1",
}));

const collection = {
  id: "c1",
  name: "עוגות",
  visibility: "private",
  is_default: false,
} as never;

it("renames the collection in a dialog", async () => {
  patch.mockResolvedValue({ data: {}, response: new Response(null) });
  const user = userEvent.setup();
  renderWithProviders(<CollectionAdmin collection={collection} />);

  await user.click(screen.getByRole("button", { name: "שינוי שם" }));
  const field = screen.getByRole("textbox", { name: "שם האוסף" });
  expect(field).toHaveValue("עוגות");
  await user.clear(field);
  await user.type(field, "עוגות שבת");
  await user.click(screen.getByRole("button", { name: "שמירה" }));

  expect(patch.mock.calls[0]![1].body).toEqual({ name: "עוגות שבת" });
  expect(refresh).toHaveBeenCalled();
  expect(screen.queryByRole("dialog")).toBeNull();
});
