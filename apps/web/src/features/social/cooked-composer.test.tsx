import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";

import { renderWithProviders } from "@/test/render";

import { COOKED_EVENT, CookedComposer } from "./cooked-composer";

const post = vi.fn();
const upload = vi.fn();
vi.mock("@/lib/api/browser", () => ({
  browserApi: { POST: (...a: unknown[]) => post(...a) },
}));
vi.mock("@/lib/upload", () => ({
  ACCEPTED_IMAGES: "image/*",
  uploadImage: (...a: unknown[]) => upload(...a),
}));
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), refresh: vi.fn() }),
  usePathname: () => "/r/x",
}));

beforeAll(() => {
  URL.createObjectURL = vi.fn((f: Blob) => `blob:${(f as File).name}`);
  URL.revokeObjectURL = vi.fn();
});
beforeEach(() => {
  post.mockReset();
  upload.mockReset();
});

const image = (name: string) => new File(["x"], name, { type: "image/jpeg" });

it("uploads up to four photos and shares them with the note, a tag and the stars", async () => {
  upload.mockImplementation(async (f: File) => ({ id: `id-${f.name}` }));
  const created = { id: "p1", recipe_id: "r1" };
  post.mockResolvedValue({ data: created, response: new Response(null) });
  const heard = vi.fn();
  window.addEventListener(COOKED_EVENT, heard);

  renderWithProviders(<CookedComposer recipeId="r1" stars={4} signedIn />);
  const u = userEvent.setup();
  await u.upload(
    screen.getByLabelText("הוספת תמונה"),
    [1, 2, 3, 4, 5].map((n) => image(`${n}`)),
  );
  expect(screen.getAllByRole("img")).toHaveLength(4);
  expect(screen.queryByLabelText(/עוד תמונה|הוספת תמונה/)).toBeNull();

  await u.click(screen.getByRole("button", { name: "הסרת תמונה 2" }));
  expect(screen.getAllByRole("img")).toHaveLength(3);

  await u.type(screen.getByRole("textbox"), "יצא מעולה");
  await u.click(screen.getByRole("button", { name: "שיניתי משהו" }));
  expect(screen.getByRole("button", { name: "שיניתי משהו" })).toHaveAttribute(
    "aria-pressed",
    "true",
  );
  await u.click(screen.getByRole("button", { name: "שיתוף ההכנה" }));

  expect(upload).toHaveBeenCalledTimes(3);
  expect(post).toHaveBeenCalledWith("/v1/recipes/{recipe_id}/cooked", {
    params: { path: { recipe_id: "r1" } },
    body: { note: "יצא מעולה. שיניתי משהו", media_ids: ["id-1", "id-3", "id-4"], stars: 4 },
  });
  expect(await screen.findByText("איזה כיף! תודה ששיתפתם.")).toBeVisible();
  expect(screen.queryAllByRole("img")).toHaveLength(0);
  expect(heard).toHaveBeenCalledOnce();
  window.removeEventListener(COOKED_EVENT, heard);
});

it("keeps the share button off until there is something to share", async () => {
  renderWithProviders(<CookedComposer recipeId="r1" stars={null} signedIn />);
  expect(screen.getByRole("button", { name: "שיתוף ההכנה" })).toBeDisabled();
  await userEvent.setup().type(screen.getByRole("textbox"), "טעים");
  expect(screen.getByRole("button", { name: "שיתוף ההכנה" })).toBeEnabled();
});

it("says so when an upload fails and keeps the photos", async () => {
  upload.mockRejectedValue(new Error("nope"));
  renderWithProviders(<CookedComposer recipeId="r1" stars={null} signedIn />);
  const u = userEvent.setup();
  await u.upload(screen.getByLabelText("הוספת תמונה"), image("a"));
  await u.click(screen.getByRole("button", { name: "שיתוף ההכנה" }));
  expect(post).not.toHaveBeenCalled();
  expect(screen.getAllByRole("img")).toHaveLength(1);
  expect(screen.getByRole("status")).not.toBeEmptyDOMElement();
});
