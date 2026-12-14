/**
 * Android App Links (docs/deep-links.md): /.well-known/assetlinks.json tells Android that the
 * Crispai app may open this site's links. Android checks it once, when the app is installed or
 * updated, on every host the app's manifest claims.
 *
 * Fingerprints are the SHA-256 of the certificates that sign the installed app. They are public
 * (anyone can read them from the APK), so they live here rather than in settings.
 */
export const ANDROID_PACKAGE = "com.yeudaby.crispai";

export const ANDROID_CERT_FINGERPRINTS: readonly string[] = [
  // Google Play app signing key (Play Console → Test and release → App integrity). Every copy
  // installed from Google Play, internal testing included, is signed with it.
  "45:51:72:B0:D9:39:4A:46:29:4E:C6:C8:80:2C:DD:E3:59:7D:6F:F1:ED:44:1F:70:57:4C:DD:59:EB:40:57:B7",
];

export interface AssetLinkStatement {
  relation: string[];
  target: { namespace: "android_app"; package_name: string; sha256_cert_fingerprints: string[] };
}

export function assetLinks(): AssetLinkStatement[] {
  return [
    {
      relation: ["delegate_permission/common.handle_all_urls"],
      target: {
        namespace: "android_app",
        package_name: ANDROID_PACKAGE,
        sha256_cert_fingerprints: [...ANDROID_CERT_FINGERPRINTS],
      },
    },
  ];
}
