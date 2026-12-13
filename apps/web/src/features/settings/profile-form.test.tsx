import type { Me } from "@crispai/api-client";
import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import { renderWithProviders } from "@/test/render";

const saveProfile = vi.fn();
vi.mock("next/navigation", () => ({ useRouter: () => ({ refresh: vi.fn() }) }));
vi.mock("./actions", () => ({ saveProfile: (...args: unknown[]) => saveProfile(...args) }));

const { ProfileForm } = await import("./profile-form");

const me: Me = {
  id: "00000000-0000-0000-0000-000000000001",
  handle: "noa_cooks",
  display_name: "נועה",
  bio: null,
  default_avatar: "pot",
  links: [],
  is_verified_creator: false,
  recipe_count: 0,
  follower_count: 0,
  following_count: 0,
  created_at: "2026-12-01T00:00:00Z",
  email: "noa@example.com",
  email_verified: true,
  role: "member",
  locale: "he",
  measurement_system: "metric",
  activity_visibility: "followers",
  sign_in_methods: ["password"],
};

describe("ProfileForm", () => {
  it("lets people change their username and says when it is taken", async () => {
    saveProfile.mockResolvedValue({
      status: "error",
      error: "handle_taken",
      values: { display_name: "נועה", handle: "dana" },
    });
    renderWithProviders(<ProfileForm me={me} />);

    const username = screen.getByLabelText("שם משתמש");
    expect(username).toHaveValue("noa_cooks");
    await userEvent.clear(username);
    await userEvent.type(username, "dana");
    await userEvent.click(screen.getByRole("button", { name: "שמירה" }));

    const form = saveProfile.mock.calls[0]?.[1] as FormData;
    expect(form.get("handle")).toBe("dana");
    expect(await screen.findAllByText("שם המשתמש הזה תפוס. נסו שם אחר.")).not.toHaveLength(0);
    expect(screen.getByLabelText("שם משתמש")).toHaveValue("dana");
  });

  it("saves the bio with the profile", async () => {
    saveProfile.mockResolvedValue({ status: "done" });
    renderWithProviders(<ProfileForm me={{ ...me, bio: "אופה בשבת" }} />);
    const bio = screen.getByLabelText("כמה מילים עליכם");
    expect(bio).toHaveValue("אופה בשבת");
    await userEvent.type(bio, " ובחגים");
    await userEvent.click(screen.getByRole("button", { name: "שמירה" }));
    const form = saveProfile.mock.calls.at(-1)?.[1] as FormData;
    expect(form.get("bio")).toBe("אופה בשבת ובחגים");
    expect(form.get("measurement_system")).toBeNull();
  });

  it("lets people pick a drawing for their picture", async () => {
    saveProfile.mockResolvedValue({ status: "done" });
    renderWithProviders(<ProfileForm me={me} />);

    expect(screen.getByRole("radio", { name: "סיר" })).toBeChecked();
    await userEvent.click(screen.getByRole("radio", { name: "מטרפה" }));
    await userEvent.click(screen.getByRole("button", { name: "שמירה" }));

    const form = saveProfile.mock.calls.at(-1)?.[1] as FormData;
    expect(form.get("default_avatar")).toBe("whisk");
    expect(form.get("default_avatar_was")).toBe("pot");
  });
});
