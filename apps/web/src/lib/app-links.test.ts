import { describe, expect, it } from "vitest";

import { GET } from "@/app/.well-known/assetlinks.json/route";

import { ANDROID_CERT_FINGERPRINTS, ANDROID_PACKAGE, assetLinks } from "./app-links";

describe("assetlinks.json", () => {
  it("lets the Android app handle every link", () => {
    const [statement] = assetLinks();
    expect(statement?.relation).toEqual(["delegate_permission/common.handle_all_urls"]);
    expect(statement?.target.namespace).toBe("android_app");
    expect(statement?.target.package_name).toBe(ANDROID_PACKAGE);
  });

  it("lists SHA-256 fingerprints in the format Android expects", () => {
    expect(ANDROID_CERT_FINGERPRINTS.length).toBeGreaterThan(0);
    for (const fingerprint of ANDROID_CERT_FINGERPRINTS) {
      expect(fingerprint).toMatch(/^([0-9A-F]{2}:){31}[0-9A-F]{2}$/);
    }
  });

  it("answers JSON with no redirect", async () => {
    const response = GET();
    expect(response.status).toBe(200);
    expect(response.headers.get("Content-Type")).toBe("application/json");
    expect(await response.json()).toEqual(assetLinks());
  });
});
