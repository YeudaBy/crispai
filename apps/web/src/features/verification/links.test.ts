import { describe, expect, it } from "vitest";

import { parseLinks } from "./links";

describe("parseLinks", () => {
  it("splits on lines, spaces and commas and adds https://", () => {
    expect(
      parseLinks(" instagram.com/dana\nhttps://www.tiktok.com/@dana, http://dana.blog "),
    ).toEqual(["https://instagram.com/dana", "https://www.tiktok.com/@dana", "http://dana.blog"]);
  });

  it("gives nothing for an empty box", () => {
    expect(parseLinks("  \n ")).toEqual([]);
  });
});
