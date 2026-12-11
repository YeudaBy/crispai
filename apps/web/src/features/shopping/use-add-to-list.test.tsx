import { act, fireEvent, screen } from "@testing-library/react";

import { renderWithProviders } from "@/test/render";

import { useAddToShoppingList } from "./use-add-to-list";

const post = vi.fn();
const push = vi.fn();
vi.mock("@/lib/api/browser", () => ({ browserApi: { POST: (...a: unknown[]) => post(...a) } }));
vi.mock("next/navigation", () => ({ useRouter: () => ({ push }), usePathname: () => "/r/x" }));

function Harness({ texts }: { texts: string[] }) {
  const { add, added } = useAddToShoppingList("recipe-1", true);
  return (
    <button type="button" data-added={added ?? ""} onClick={() => add(texts, "missing")}>
      add
    </button>
  );
}

const ok = (data: unknown) => ({ data, response: new Response(null, { status: 201 }) });

beforeEach(() => {
  post.mockReset();
  push.mockReset();
  Object.defineProperty(navigator, "vibrate", { value: vi.fn(), configurable: true });
});

it("adds the lines, shows a toast with a link to the list, and marks the button", async () => {
  post.mockResolvedValue(ok([{ id: "1" }, { id: "2" }]));
  renderWithProviders(<Harness texts={["קמח", "סוכר"]} />);
  const button = screen.getByRole("button", { name: "add" });
  fireEvent.click(button);

  expect(await screen.findByText("2 פריטים נוספו לרשימת הקניות")).toBeInTheDocument();
  expect(post.mock.calls[0]![1].body.items).toEqual([
    { text: "קמח", recipe_id: "recipe-1" },
    { text: "סוכר", recipe_id: "recipe-1" },
  ]);
  expect(button).toHaveAttribute("data-added", "missing");
  expect(navigator.vibrate).toHaveBeenCalled();

  fireEvent.click(screen.getByRole("button", { name: "לרשימת הקניות" }));
  expect(push).toHaveBeenCalledWith("/shopping");
});

it("says so when the request fails", async () => {
  post.mockResolvedValue({ error: {}, response: new Response(null, { status: 500 }) });
  renderWithProviders(<Harness texts={["קמח"]} />);
  fireEvent.click(screen.getByRole("button", { name: "add" }));
  expect(await screen.findByText("לא הצלחנו להוסיף לרשימה. נסו שוב.")).toBeInTheDocument();
  expect(screen.getByRole("button", { name: "add" })).toHaveAttribute("data-added", "");
});

it("tells you when there is nothing left to add", async () => {
  renderWithProviders(<Harness texts={[]} />);
  await act(async () => fireEvent.click(screen.getByRole("button", { name: "add" })));
  expect(await screen.findByText(/אין מה להוסיף/)).toBeInTheDocument();
  expect(post).not.toHaveBeenCalled();
});
