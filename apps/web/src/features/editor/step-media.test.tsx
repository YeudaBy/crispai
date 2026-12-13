import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { useState } from "react";
import { beforeEach, describe, expect, it, vi } from "vitest";

import type * as UploadModule from "@/lib/upload";
import { renderWithProviders } from "@/test/render";

import type { StepMediaValue } from "./model";
import { StepMediaControl } from "./step-media";

const upload = vi.hoisted(() => vi.fn());

vi.mock("@/lib/upload", async (importOriginal) => ({
  ...(await importOriginal<typeof UploadModule>()),
  uploadStepMedia: upload,
}));

const { UploadError } = await import("@/lib/upload");

const clip: StepMediaValue = {
  id: "media-1",
  kind: "video",
  posterUrl: "/media/u/a/b/md.webp",
  videoUrl: "/media/u/a/b/video.mp4",
  durationMs: 24_000,
};

function Harness({ onChange }: { onChange: (media: StepMediaValue | null) => void }) {
  const [value, setValue] = useState<StepMediaValue | undefined>(undefined);
  return (
    <StepMediaControl
      name="שלב 2"
      value={value}
      onChange={(media) => {
        setValue(media ?? undefined);
        onChange(media);
      }}
    />
  );
}

function fileInput(): HTMLInputElement {
  const input = document.querySelector<HTMLInputElement>('input[type="file"]');
  if (!input) throw new Error("no file input");
  return input;
}

describe("StepMediaControl", () => {
  beforeEach(() => {
    upload.mockReset();
  });

  it("attaches a video to a step, shows its length, and removes it", async () => {
    upload.mockImplementation(async (_file: File, onPhase: (phase: string) => void) => {
      onPhase("processing");
      return clip;
    });
    const onChange = vi.fn();
    renderWithProviders(<Harness onChange={onChange} />);

    expect(screen.getByRole("button", { name: "הוספת תמונה או סרטון לשלב 2" })).toBeEnabled();
    const file = new File(["x"], "pancake-flip.mp4", { type: "video/mp4" });
    await userEvent.upload(fileInput(), file);

    expect(upload).toHaveBeenCalledWith(file, expect.any(Function));
    expect(onChange).toHaveBeenLastCalledWith(clip);
    const replace = screen.getByRole("button", { name: "החלפת התמונה או הסרטון של שלב 2" });
    expect(replace).toHaveTextContent("סרטון · 0:24");

    await userEvent.click(screen.getByRole("button", { name: "הסרת התמונה או הסרטון משלב 2" }));
    expect(onChange).toHaveBeenLastCalledWith(null);
    expect(screen.getByRole("button", { name: "הוספת תמונה או סרטון לשלב 2" })).toBeInTheDocument();
  });

  it("says why a video was turned down and keeps the step as it was", async () => {
    upload.mockRejectedValue(new UploadError("too long", "tooLong"));
    const onChange = vi.fn();
    renderWithProviders(<Harness onChange={onChange} />);

    await userEvent.upload(fileInput(), new File(["x"], "long.mp4", { type: "video/mp4" }));

    expect(onChange).not.toHaveBeenCalled();
    expect(screen.getByRole("status")).toHaveTextContent("הסרטון ארוך מדקה");
  });
});
