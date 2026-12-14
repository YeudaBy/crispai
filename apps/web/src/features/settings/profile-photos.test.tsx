import type { Me } from "@crispai/api-client";
import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it, vi } from "vitest";

import { browserApi } from "@/lib/api/browser";
import { renderWithProviders } from "@/test/render";

const refresh = vi.fn();
vi.mock("next/navigation", () => ({ useRouter: () => ({ refresh }) }));
const uploadImage = vi.fn();
vi.mock("@/lib/upload", () => ({
  ACCEPTED_IMAGES: "image/jpeg,image/png,image/webp",
  uploadImage: (...args: unknown[]) => uploadImage(...args),
}));
// The cropper draws on a canvas, which jsdom lacks: crop at once and say which shape was asked.
vi.mock("@/components/image-cropper", () => ({
  ImageCropper: ({
    src,
    shape,
    title,
    onDone,
  }: {
    src: string | null;
    shape: string;
    title: string;
    onDone: (file: File) => void;
  }) =>
    src ? (
      <button type="button" onClick={() => onDone(new File(["x"], `${shape}.jpg`))}>
        {title}
      </button>
    ) : null,
}));

const { ProfilePhotos } = await import("./profile-photos");

const me = {
  id: "00000000-0000-0000-0000-000000000001",
  handle: "noa_cooks",
  display_name: "נועה",
  default_avatar: "pot",
  avatar_url: "https://cdn.example/a/thumb.webp",
  banner_url: null,
} as Me;

describe("ProfilePhotos", () => {
  beforeEach(() => {
    vi.restoreAllMocks();
    URL.createObjectURL = vi.fn(() => "blob:photo");
    URL.revokeObjectURL = vi.fn();
  });

  it("crops, uploads and saves a banner", async () => {
    uploadImage.mockResolvedValue({ id: "m1", url: null });
    const patch = vi.spyOn(browserApi, "PATCH").mockResolvedValue({
      data: { ...me, banner_url: "https://cdn.example/b/lg.webp" },
      response: new Response(),
    } as never);
    renderWithProviders(<ProfilePhotos me={me} />);
    expect(screen.getByText("כאן תופיע תמונה רחבה בראש העמוד שלכם")).toBeInTheDocument();
    // An empty banner has only the round edit button on it, no delete.
    expect(screen.getByRole("button", { name: "הוספת באנר" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "הסרת הבאנר" })).not.toBeInTheDocument();

    const photo = new File(["x"], "cake.jpg", { type: "image/jpeg" });
    await userEvent.upload(screen.getByTestId("banner-file"), photo);
    await userEvent.click(screen.getByRole("button", { name: "מיקום הבאנר" }));

    expect((uploadImage.mock.calls[0]?.[0] as File).name).toBe("wide.jpg");
    expect(patch).toHaveBeenCalledWith("/v1/me", { body: { banner_media_id: "m1" } });
    expect(await screen.findByText("הבאנר נשמר.")).toBeInTheDocument();
    expect(screen.getByRole("img", { name: "הבאנר בראש עמוד הפרופיל" })).toHaveAttribute(
      "src",
      "https://cdn.example/b/lg.webp",
    );
    expect(refresh).toHaveBeenCalled();
    expect(URL.revokeObjectURL).toHaveBeenCalledWith("blob:photo");
  });

  it("removes the profile photo", async () => {
    const patch = vi.spyOn(browserApi, "PATCH").mockResolvedValue({
      data: { ...me, avatar_url: null },
      response: new Response(),
    } as never);
    renderWithProviders(<ProfilePhotos me={me} />);
    await userEvent.click(screen.getByRole("button", { name: "הסרת התמונה" }));
    expect(patch).toHaveBeenCalledWith("/v1/me", { body: { avatar_media_id: null } });
    expect(await screen.findByText("תמונת הפרופיל הוסרה.")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "העלאת תמונת פרופיל" })).toBeInTheDocument();
  });

  it("says when the photo could not be saved", async () => {
    uploadImage.mockRejectedValue(new Error("processing failed"));
    renderWithProviders(<ProfilePhotos me={me} />);
    await userEvent.upload(
      screen.getByTestId("avatar-file"),
      new File(["x"], "me.png", { type: "image/png" }),
    );
    await userEvent.click(screen.getByRole("button", { name: "מיקום תמונת הפרופיל" }));
    expect(
      await screen.findByText("לא הצלחנו לשמור את התמונה. אפשר לנסות שוב."),
    ).toBeInTheDocument();
  });
});
