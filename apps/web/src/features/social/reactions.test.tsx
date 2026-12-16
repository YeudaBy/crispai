import { screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it, vi } from "vitest";

import { browserApi } from "@/lib/api/browser";
import { renderWithProviders } from "@/test/render";

import { Reactions } from "./reactions";

const push = vi.fn();
vi.mock("@/lib/api/browser", () => ({ browserApi: { PUT: vi.fn(), DELETE: vi.fn() } }));
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push }),
  usePathname: () => "/r/x1",
}));

const put = vi.mocked(browserApi.PUT);
const del = vi.mocked(browserApi.DELETE);
const ok = (data: unknown) => ({ data, response: new Response(null, { status: 200 }) }) as never;
const path = { params: { path: { target_type: "comment", target_id: "c1" } } };

describe("Reactions", () => {
  beforeEach(() => {
    put.mockReset();
    del.mockReset();
    push.mockReset();
  });

  it("shows each chosen emoji with its count and marks yours", () => {
    renderWithProviders(
      <Reactions
        targetType="comment"
        targetId="c1"
        signedIn
        initial={{
          counts: [
            { emoji: "yum", count: 3 },
            { emoji: "heart", count: 1 },
          ],
          mine: "heart",
        }}
      />,
    );
    expect(screen.getByRole("button", { name: "טעים: 3" })).toHaveAttribute(
      "aria-pressed",
      "false",
    );
    expect(screen.getByRole("button", { name: "לב: 1" })).toHaveAttribute("aria-pressed", "true");
  });

  it("adds a reaction from the picker and shows the new counts", async () => {
    put.mockResolvedValue(ok({ counts: [{ emoji: "fire", count: 1 }], mine: "fire" }));
    renderWithProviders(
      <Reactions targetType="comment" targetId="c1" signedIn initial={{ counts: [] }} />,
    );
    await userEvent.click(screen.getByRole("button", { name: "להגיב באימוג׳י" }));
    await userEvent.click(await screen.findByRole("button", { name: "אש" }));
    await waitFor(() => expect(put).toHaveBeenCalled());
    expect(put.mock.calls[0]?.[1]).toEqual({ ...path, body: { emoji: "fire" } });
    expect(await screen.findByRole("button", { name: "אש: 1" })).toHaveAttribute(
      "aria-pressed",
      "true",
    );
  });

  it("takes your reaction back when you press it again", async () => {
    del.mockResolvedValue(ok({ counts: [], mine: null }));
    renderWithProviders(
      <Reactions
        targetType="comment"
        targetId="c1"
        signedIn
        initial={{ counts: [{ emoji: "clap", count: 1 }], mine: "clap" }}
      />,
    );
    await userEvent.click(screen.getByRole("button", { name: "מחיאות כפיים: 1" }));
    await waitFor(() => expect(del).toHaveBeenCalledWith(expect.any(String), path));
    await waitFor(() => expect(screen.queryByRole("button", { name: /מחיאות/ })).toBeNull());
  });

  it("sends a signed-out visitor to sign in", async () => {
    renderWithProviders(
      <Reactions
        targetType="recipe"
        targetId="x1"
        signedIn={false}
        initial={{ counts: [{ emoji: "wow", count: 2 }] }}
      />,
    );
    await userEvent.click(screen.getByRole("button", { name: "וואו: 2" }));
    expect(push).toHaveBeenCalledWith("/login?next=%2Fr%2Fx1");
    expect(put).not.toHaveBeenCalled();
  });
});

describe("compact", () => {
  it("folds the reactions into one pill that opens the choices with their counts", async () => {
    renderWithProviders(
      <Reactions
        compact
        targetType="recipe"
        targetId="r1"
        initial={{
          counts: [
            { emoji: "fire", count: 2 },
            { emoji: "heart", count: 3 },
          ],
          mine: null,
        }}
        signedIn
      />,
    );
    const pill = screen.getByRole("button", { name: /5 תגובות באימוג׳י/ });
    expect(pill).toHaveTextContent("❤️🔥5");
    await userEvent.setup().click(pill);
    expect(await screen.findByRole("button", { name: "לב: 3" })).toBeVisible();
    expect(screen.getByRole("button", { name: "וואו" })).toBeVisible();
  });

  it("shows only the add icon when nobody reacted yet", () => {
    renderWithProviders(
      <Reactions compact targetType="recipe" targetId="r1" initial={undefined} signedIn />,
    );
    expect(screen.getByRole("button", { name: "להגיב באימוג׳י" })).toBeVisible();
  });
});
