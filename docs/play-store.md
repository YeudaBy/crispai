# Google Play: account and store listing

What Crispi needs from the Play Console account, how the store listing gets there, and the
answers for the forms only the owner can submit. The release pipeline itself is in
[release-android.md](release-android.md).

## Keeping the developer account open

Google closes Play Console accounts it considers inactive
([Play Console Help: inactive developer accounts](https://support.google.com/googleplay/android-developer/answer/11605267)).
An account with apps counts as inactive when it is more than a year old, all its apps together
have fewer than 1,000 lifetime installs, the contact email and phone are not verified, and Play
Console has not been used for 180 days. Google mails the owner 60, 30 and 7 days before the
closure date. To keep the account, the owner must do both:

1. **Verify contact details:** Play Console → Account details → Contact details → verify the
   email and the phone number with the one-time codes, then save.
2. **Publish:** upload a new app bundle, either a new app or an update to an existing one.
   Google suggests internal or closed testing for an app that is not ready for the public. The
   first Crispi upload to internal testing (release-android.md, step 3) is the planned way to
   meet this.

Only the account owner can do these steps. The registration fee is not refunded if the account
closes.

Other account requirements seen in Google's mail, with their dates:

| Requirement | Due | Status |
|---|---|---|
| Trader status declaration | 1 Feb 2027 | Declared as non-trader, approved 1 Dec 2026 |
| Android developer verification: register every published package name and signing key | 30 Sep 2026 | Check in Play Console; unregistered apps are removed |
| Memory (P90) and DEX optimization product requirements | 15 Feb 2027 | Applies once Crispi has users; R8 is on by default for Flutter release builds |

## Store listing (Hebrew `iw-IL`, English `en-US`)

The listing lives in [`apps/mobile/android/play/listing/`](../apps/mobile/android/play/listing),
one folder per language. Hebrew (`iw-IL`) is the default language; English (`en-US`) is a
translation, shown to people whose phone is set to English. Each folder has `title.txt` (30
characters max), `short_description.txt` (80) and `full_description.txt` (4,000). They are
written with the humanizer rules in [design.md](design.md#writing), and every sentence
describes something the Android app does today. The English text says the app's screens are
in Hebrew, so nobody installs it expecting an English interface. Edit those files, not Play
Console, so the next push doesn't overwrite a change made by hand.

Graphics go in each language's `images/` folder and are uploaded when present:

| File | Size | State |
|---|---|---|
| `icon.png` | 512×512 | Done. A copy of [`docs/brand/play-icon-512.png`](brand/play-icon-512.png) |
| `featureGraphic.png` | 1024×500 | Done. Logo, name and one line, in each language |
| `phoneScreenshots/*.png` | 9:16, 1080×1920 | Done. Six real app screens with a line above each |

[`docs/brand/build_play.py`](brand/build_play.py) makes the icon and feature graphic from the
logo: `uv run --with pillow python docs/brand/build_play.py`. Rerun it after the logo changes.

The screenshots are the app's real screens, rendered by a Flutter test with sample recipes
and food photos, then framed with one line in each language:

```bash
cd apps/mobile
STORE_PHOTOS=/path/to/photos flutter test test/visual/store_screenshots_test.dart
cd ../..
uv run --with pillow python docs/brand/build_screenshots.py
```

The photos are not in the repo. The test expects `shakshuka.jpg`, `challah.jpg`,
`challah2.jpg`, `hummus.jpg`, `tomato-sauce.jpg` and `berry-toast.jpg`; the current set is CC0
photos from Wikimedia Commons ("Shakshuka (Unsplash)", "Challah bread on a pan", "Challah -
November 2024 - Sarah Stierch 02", "Hummus dish on a plate", "Fresh Tomato Sauce (Unsplash)",
"Aldyth Moyla 2016 (Unsplash)"). The home greeting follows the clock, so run the test with a
`TZ` that makes it evening or day. Rerun both steps after a screen changes; the workflow
uploads the files in name order and replaces what Play has.

### Pushing it to Play Console

The **Play store listing** workflow (`.github/workflows/play-listing.yml`) runs
[`infra/play/play_listing.py`](../infra/play/play_listing.py), which uses the Play Developer
API to set the default language, contact email, website and the listing text, upload any
graphics and commit. Start it from GitHub → Actions → **Play store listing** → Run workflow.
Tick *validate only* to have Google check everything without changing the listing.

It needs, in the `play-store` environment:

| Name | Kind | Value |
|---|---|---|
| `PLAY_SERVICE_ACCOUNT_JSON` | secret | Service account key ([release-android.md](release-android.md), step 4) |
| `PLAY_CONTACT_EMAIL` | variable | Public contact email shown on the listing |
| `PLAY_WEBSITE` | variable | The site's address, for example the production domain |

The app must exist in Play Console first: the API cannot create one.

### What the API can't set

These are in Play Console only. Each one is a statement made by the account owner, so the owner
fills and submits them (answers below):

- **Policy links:** App content → Privacy policy: `<site>/privacy` (today
  `https://crispai.yeudaby.com/privacy`, which names Yeuda Borodyanski as the data
  controller). Data safety → Data deletion: `<site>/delete-account`. Terms of use are at
  `<site>/terms`.
- **App content:** ads, app access (see [Review account](#review-account)),
  content rating questionnaire, target audience, data safety.
- **Category and tags:** Store settings → App category: Food & Drink.

## Review account

Play reviewers need a working sign-in to see the parts of the app behind it (the editor,
saving, cooking sessions). Give them a dedicated account, never a real user's or your own:

- It is an ordinary member, created with its email already verified, so it can publish
  without the verification mail reviewers would never receive.
- It signs in with email and password: no Google sign-in and no one-time code.
- The password is generated, printed once and stored only as a hash.
- It must keep working after approval: Google re-reviews updates with the same details.

Create it on the server the app talks to (staging until production exists), with an address
on a domain you control:

```bash
cd infra/deploy
docker compose -f docker-compose.prod.yml --env-file .env.prod \
  run --rm --no-deps api python -m app.cli create-review-account --email review@yeudaby.com
```

Re-running it changes nothing. If the password is lost, add `--reset-password`: that sets a
new one and signs the account out everywhere; then update it in Play Console. The command
refuses an email that belongs to another account.

In Play Console → App content → App access, choose "All or some functionality is restricted",
add the email and password, and in the instructions say: open the app, tap sign in, use the
details above; the account has full access, and there are no payments or two-step codes.

Reviewers judge the app with what they see, so the server they use should have some recipes
on it. An empty feed can read as an unfinished app.

## App content answers

Taken from the privacy policy (`privacy` in `apps/web/messages/he.json`) and the Android
manifest. Re-check them before submitting if either changed.

- **Ads:** no ads.
- **Data safety, overview:** collects data: yes. Encrypted in transit: yes. Users can ask for
  their data to be deleted: yes (in the app, and `<site>/delete-account` on the web). Shared
  with third parties: no; hosting, image storage and email providers process data on our
  behalf, which Google does not count as sharing. Sign-in with Google is the user's own
  choice, so it is not sharing either.
- **Data safety, by type** (all collected, none shared, none processed only on the device):

  | Play data type | What it is in Crispi | Required or optional | Purposes |
  |---|---|---|---|
  | Personal info → Email address | Account email | Required | App functionality, Account management |
  | Personal info → Name | Username and display name | Required | App functionality, Account management |
  | Personal info → User IDs | Account ID, Google account ID when signing in with Google | Required | App functionality, Account management, Fraud prevention and security |
  | Photos and videos → Photos | Recipe, profile and "I cooked this" photos | Optional | App functionality |
  | App activity → Other user-generated content | Recipes, comments, ratings, collections, reports | Optional | App functionality |
  | App activity → App interactions | Likes, saved recipes, follows | Optional | App functionality |

  Not collected: location, contacts, calendar, messages, audio, health, financial info, web
  browsing, search history (searches are not stored), crash logs and diagnostics (the app has
  no crash reporting SDK), device or advertising IDs.
- **IP address:** stored with each sign-in for security and abuse prevention. Check Google's
  current Data safety guidance on whether this needs declaring before submitting.
- **Account deletion:** in the app, Profile → the settings icon → Delete account calls
  `DELETE /v1/me` after a confirmation, then clears that account's drafts, offline recipes and
  cooking progress from the device. On the web, Settings has the same button, and users can also
  ask by email; `/delete-account` explains both and is the web link Play asks for.
- **Permissions:** `INTERNET`; `SET_ALARM` (adds a cooking timer to the phone's Clock app).
  Photos shared into the app from other apps arrive through the share sheet and need no
  storage permission.
- **Target audience:** age groups 13–15, 16–17 and 18 and over. Not under 13: the app has
  user-generated content and public profiles, and the privacy policy sets 13 as the minimum.
  "Could the store listing appeal to children?": no.
- **Content rating:** category "Social or communication" if Play asks, since people publish
  recipes, comment and follow each other. Users interact or exchange content: yes. Users share
  their location with others: no. Digital purchases: no. Gambling, violence, sexual content,
  crude language, drugs: no. Recipes can list wine or beer as an ingredient, so if the
  questionnaire asks about references to alcohol, the honest answer is yes. On 11 Dec 2026 the
  questionnaire gave 12+ (PEGI) and Teen (ESRB); that matches.
- **Other declarations:** advertising ID: no (no `AD_ID` permission). Financial features:
  none. Health features: none. News app: no. Government app: no.

## Release checklist

Where the Play release stands on 13 Dec 2026. "Yeuda" marks steps only the account owner
can do, because each is a statement, a key or an approval in the owner's name.

### Done

- Developer account open, contact email and phone verified, trader status declared.
- App created in Play Console (`com.yeudaby.crispai`, default language Hebrew, free).
- Play App Signing on. Android OAuth clients for Google sign-in registered for the Play
  signing key and the upload key.
- Store listing text in Hebrew and English, icon and feature graphic, in the repo.
- Privacy policy, terms and account deletion pages live on the site; deletion also in the app.
- App content forms filled on 11 Dec 2026 (rating, ads, advertising ID, financial and health
  features, AI-asset declaration). Re-check data safety and target audience against the
  answers above before review.
- Closed testing track (Alpha) set up for the Google Group `crispai-testers`, Israel.
- Release workflow (`mobile-release.yml`) and listing workflow (`play-listing.yml`) ready.

### Left

1. **Yeuda:** reset the lost upload key (release-android.md, "Lost upload key (reset)") and
   wait for Google's email accepting it.
2. **Yeuda:** add the four `ANDROID_*` signing secrets and, for automatic uploads, the
   `PLAY_SERVICE_ACCOUNT_JSON` secret to the `play-store` environment.
3. Build and upload a release to the Alpha closed test with the workflow.
4. New phone screenshots from that build (see
   [Store listing](#store-listing-hebrew-iw-il-english-en-us)).
5. Push the listing with the **Play store listing** workflow (validate first).
6. **Yeuda:** create the review account and enter its email and password in App access.
7. **Yeuda:** send the closed test for review (Publishing overview).
8. At least 12 testers opted in to the closed test for 14 days in a row.
9. **Yeuda:** apply for production access, answering Google's questions about the test.
10. **Yeuda:** send the production release for review.

Decide before step 10 which domain production uses: the privacy, deletion and website links
on the listing should point at the address that will stay.
