# Deep links (Android App Links)

A link to a Crispai page opens the Android app when it is installed and the page has a screen in
the app. Everywhere else it opens the website, which is the fallback for every link.

## How it fits together

1. **The website** serves `/.well-known/assetlinks.json` on every host
   (`apps/web/src/app/.well-known/assetlinks.json/route.ts`, data in
   `apps/web/src/lib/app-links.ts`). It answers 200 with `application/json` and no redirect, on
   the app host, its aliases and the landing host alike (the proxy skips `/.well-known/`).
2. **The Android manifest** claims those paths on those hosts with `android:autoVerify="true"`.
   When the app is installed or updated, Android fetches `assetlinks.json` from each host and
   checks that it lists the package and the certificate that signed the installed copy.
3. **`DeepLinks.kt`** checks each incoming link again (MainActivity is exported, so any app can
   send it one). A website page the app can't show goes to the browser.
4. **`lib/app/app_links.dart`** turns the website path into the app's location for go_router.

## Paths

| Website | App | Notes |
|---|---|---|
| `/` | `/` | App and staging hosts only; `/` on the landing host stays the landing page |
| `/r/{id}` and `/r/{id}-{slug}` | `/r/{id}` | Any other page under the recipe (the web editor) opens the recipe |
| `/r/{id}/cook?servings=` | `/r/{id}/cook?servings=` | |
| `/@{handle}` | `/u/{handle}` | |
| `/search?q=&category=&diet=&difficulty=&max_minutes=` | `/search` with the same parameters | |
| `/recipes` | `/search` | |
| `/recipes/{category}` | `/search?category={code}` | Slug hyphens become underscores |
| `/diets/{diet}` | `/search?diet={code}` | |
| `/saved` | `/saved` | |
| `/feed` | `/activity` | "What's cooking" |
| `/new` | `/new` | |
| `/settings`, `/settings/profile` | same | |

Everything else (sign-in, password reset, email links, collections, cuisines, the pantry, legal
pages) stays on the website. To add a path, change all three: the manifest filter, `webRoutes`
in `DeepLinks.kt` and `webLinkLocation` in `app_links.dart`, with a test.

Hosts: `app.crispai.yeudaby.com`, `staging.crispai.yeudaby.com` and `crispai.yeudaby.com`. A new
domain (production) needs the manifest, `DeepLinks.kt` and a new app release; the website serves
`assetlinks.json` on any host by itself.

## Signing certificates

`assetlinks.json` lists the SHA-256 fingerprint of each certificate that signs an installed copy:

- **Google Play app signing key** (Play Console → Test and release → App integrity). Every copy
  installed from Google Play, internal testing included.

A copy signed with another key (a test APK, a local build) installs fine but its links don't
verify, so they open the website. To test one anyway: Android Settings → Apps → Crispai → Open by
default → Add link. Or add that certificate's SHA-256 to `ANDROID_CERT_FINGERPRINTS`
(`keytool -printcert -jarfile app.apk` prints it).

## Checking

```bash
# The file, as Android sees it (200, application/json, no redirect)
curl -sI https://app.crispai.yeudaby.com/.well-known/assetlinks.json

# Google's own check, per host
curl -s "https://digitalassetlinks.googleapis.com/v1/statements:list?source.web.site=https://app.crispai.yeudaby.com&relation=delegate_permission/common.handle_all_urls"

# On a phone with the Play build installed
adb shell pm get-app-links com.yeudaby.crispai      # each host should say "verified"
adb shell pm verify-app-links --re-verify com.yeudaby.crispai
adb shell am start -a android.intent.action.VIEW -d "https://app.crispai.yeudaby.com/@dana"
```
