# Android release (Google Play)

Releases are built and uploaded by the **Mobile release (Android)** workflow
(`.github/workflows/mobile-release.yml`). It only runs when you start it:
GitHub → **Actions** → **Mobile release (Android)** → **Run workflow**.

| Input | Meaning |
|---|---|
| `track` | `internal` (default), `alpha` (closed testing), `beta` (open testing) or `production` |
| `status` | `completed` rolls the release out immediately; `draft` leaves it in Play Console for you to review and roll out |
| `release_notes` | Optional "What's new" text (Hebrew, up to 500 characters) |
| `upload` | Turn off to only build the signed `.aab` and attach it to the run (used for the first upload) |
| `update_priority` | In-app update priority, `0` (default) to `5`. `4`–`5` show the app's full-screen update; see [In-app updates](#in-app-updates) |

Each run runs `flutter analyze` and `flutter test`, builds a signed app bundle and uploads it.
`versionCode` is the workflow run number + 10 (1–10 are left for bundles built by hand), so it always goes up.
`versionName` follows it: the major.minor of `version:` in `apps/mobile/pubspec.yaml`, then the
`versionCode`, so build 52 is `0.1.52`. Bump major.minor in pubspec.yaml for big releases.

## One-time setup

### 1. Upload key

Create the upload keystore on your own machine and keep a backup somewhere safe (a password
manager). Play App Signing holds the real app-signing key; this one only proves uploads
come from you, and Google can reset it if it is lost.

```bash
keytool -genkeypair -v -keystore upload-keystore.jks -storetype JKS \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
base64 -w0 upload-keystore.jks > upload-keystore.b64   # macOS: base64 -i upload-keystore.jks
```

Never commit the keystore (`*.jks` and `key.properties` are git-ignored).

### 2. GitHub secrets and variables

In the repository: **Settings → Environments → New environment** named `play-store`
(optionally add yourself as a required reviewer), then add these **secrets** to it:

| Secret | Value |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Contents of `upload-keystore.b64` |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_ALIAS` | `upload` (or the alias you chose) |
| `ANDROID_KEY_PASSWORD` | Key password (same as the keystore password unless you set another) |
| `PLAY_SERVICE_ACCOUNT_JSON` | Full JSON key of the service account (step 4) |

Optional **variables** (Settings → Secrets and variables → Actions → Variables):

| Variable | Default when unset |
|---|---|
| `MOBILE_API_BASE_URL` | The default in `apps/mobile/lib/core/config.dart` |
| `MOBILE_WEB_BASE_URL` | Same as the API URL |

### 3. Create the app and upload the first build by hand

The Play API cannot create an app or accept its very first bundle.

1. Play Console → **Create app**: name *CrispAI*, default language Hebrew, App, Free.
2. Run the workflow with **upload off**. Download the `crispai-android-<n>` artifact from the run.
3. Play Console → **Testing → Internal testing → Create new release**, accept Play App
   Signing, upload the `.aab`, add yourself as a tester, roll out.
4. Complete **App content** ([play-store.md](play-store.md) has the answers and pushes the store
   listing through the API): privacy policy URL (`https://crispai.yeudaby.com/privacy`, served by
   `apps/web`; text in `messages/he.json` under `privacy`), Data safety (account info, email, photos
   the user uploads), content rating, target audience, ads declaration. Fill in the
   **Store listing** (icon 512×512, feature graphic 1024×500, phone screenshots, descriptions).

### 4. Service account for automatic uploads

1. Google Cloud Console → pick or create a project → enable **Google Play Android Developer API**.
2. **IAM & Admin → Service accounts → Create**. No project roles are needed.
   Open it → **Keys → Add key → JSON**. Paste the whole file into `PLAY_SERVICE_ACCOUNT_JSON`
   and delete the local copy.
3. Play Console → **Users and permissions → Invite new users** → the service account's email.
   Under **App permissions** add CrispAI (`com.yeudaby.crispai`) with *Release to testing tracks* (and *Release to
   production* if you want to publish to production from CI).

Permissions can take up to a day to apply. After that, every run with **upload on** goes straight to the track you choose.

## Production access

Personal developer accounts created after November 2023 must run a **closed test**
(`alpha` track) with at least 12 opted-in testers for 14 days before they can apply for
production access. Organization accounts are exempt.

## Building a signed bundle locally

Create `apps/mobile/android/key.properties` (git-ignored):

```properties
storeFile=/absolute/path/to/upload-keystore.jks
storePassword=…
keyAlias=upload
keyPassword=…
```

Then `cd apps/mobile && flutter build appbundle --release`. Without `key.properties`,
release builds are signed with the debug key, which Google Play rejects.

## In-app updates

The app asks Google Play for a newer version on launch and each time it returns to the
foreground (Play In-App Updates; `apps/mobile/lib/features/updates/`,
`android/app/src/main/kotlin/com/yeudaby/crispai/InAppUpdates.kt`).

- **Ordinary releases** (priority 0–3) are offered as a *flexible* update: Play asks once, the
  download runs in the background, and when it finishes the app shows "גרסה חדשה של CrispAI
  מחכה להתקנה" with an install button (Android restarts the app to install). "Not now" is
  respected for three days per version, and we ask at most once per launch.
- **Priority 4–5** releases use the *immediate* flow: a full-screen Play screen until the
  update is installed. An interrupted immediate update is resumed when the app comes back.
- The priority is set per release with the workflow's `update_priority` input (it is sent to
  Play as `inAppUpdatePriority`; Play Console has no field for it). It defaults to `0`.

It only works when the app was installed by Google Play. Debug builds and sideloaded APKs
never see an update. To try it:

1. Upload build N to the internal track (or use **Internal app sharing**) and install it on a
   phone from the Play Store link.
2. Upload build N+1 (higher `versionCode`) to the same track.
3. Open the Play Store page for the app once so it notices the new version (for internal
   app sharing, open the N+1 link but don't tap Update), then open CrispAI.
