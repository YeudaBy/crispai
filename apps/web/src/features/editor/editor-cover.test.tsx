import { fireEvent, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it, vi } from "vitest";

import type * as Upload from "@/lib/upload";
import { ACCEPTED_IMAGES } from "@/lib/upload";
import { recipeFixture } from "@/test/fixtures";
import { renderWithProviders } from "@/test/render";

vi.mock("next/navigation", () => ({
  useRouter: () => ({ refresh: vi.fn(), push: vi.fn(), replace: vi.fn() }),
}));
const uploadImage = vi.fn();
vi.mock("@/lib/upload", async (importOriginal) => ({
  ...(await importOriginal<typeof Upload>()),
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

const { RecipeEditor } = await import("./editor");

describe("the recipe photo", () => {
  beforeEach(() => {
    uploadImage.mockReset();
    URL.createObjectURL = vi.fn(() => "blob:photo");
    URL.revokeObjectURL = vi.fn();
  });

  it("is cropped to 4:3 before it is uploaded", async () => {
    uploadImage.mockResolvedValue({ id: "m9", url: "https://cdn.example/m9/lg.webp" });
    const { container } = renderWithProviders(
      <RecipeEditor
        initial={{ ...recipeFixture(), cover: null }}
        taxonomy={{ categories: [], cuisines: [], diets: [] }}
        emailVerified
      />,
    );
    const input = container.querySelector<HTMLInputElement>(
      `input[type="file"][accept="${ACCEPTED_IMAGES}"]`,
    )!;
    fireEvent.change(input, { target: { files: [new File(["raw"], "cake.png")] } });

    await userEvent.click(await screen.findByRole("button", { name: "מיקום התמונה" }));

    await waitFor(() => expect(uploadImage).toHaveBeenCalledTimes(1));
    expect((uploadImage.mock.calls[0]![0] as File).name).toBe("photo.jpg");
    expect(URL.revokeObjectURL).toHaveBeenCalledWith("blob:photo");
    expect(screen.queryByRole("button", { name: "מיקום התמונה" })).not.toBeInTheDocument();
    expect(await screen.findByRole("button", { name: "הסרת תמונה" })).toBeInTheDocument();
  });
});
