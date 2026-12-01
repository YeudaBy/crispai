import { describe, expect, it } from "vitest";

import { socialUrl } from "./social";

describe("socialUrl", () => {
  it("turns handles into profile URLs", () => {
    expect(socialUrl("instagram", "@noa.cooks")).toBe("https://www.instagram.com/noa.cooks");
    expect(socialUrl("tiktok", "noa")).toBe("https://www.tiktok.com/@noa");
    expect(socialUrl("youtube", "@noa")).toBe("https://www.youtube.com/@noa");
    expect(socialUrl("website", "noa.co.il")).toBe("https://noa.co.il");
  });
  it("keeps full URLs and rejects junk", () => {
    expect(socialUrl("facebook", "https://facebook.com/noa")).toBe("https://facebook.com/noa");
    expect(socialUrl("instagram", "not a handle!")).toBeNull();
    expect(socialUrl("website", "hello")).toBeNull();
    expect(socialUrl("tiktok", "  ")).toBeNull();
  });
});
