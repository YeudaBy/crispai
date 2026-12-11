# Google Play: account and store listing

What Crispai needs from the Play Console account, how the store listing gets there, and the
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
   first Crispai upload to internal testing (release-android.md, step 3) is the planned way to
   meet this.

Only the account owner can do these steps. The registration fee is not refunded if the account
closes.

Other account requirements seen in Google's mail, with their dates:

| Requirement | Due | Status |
|---|---|---|
| Trader status declaration | 1 Feb 2027 | Declared as non-trader, approved 1 Dec 2026 |
| Android developer verification: register every published package name and signing key | 30 Sep 2026 | Check in Play Console; unregistered apps are removed |
| Memory (P90) and DEX optimization product requirements | 15 Feb 2027 | Applies once Crispai has users; R8 is on by default for Flutter release builds |

## Store listing (Hebrew, `iw-IL`)

The listing lives in [`apps/mobile/android/play/listing/iw-IL/`](../apps/mobile/android/play/listing/iw-IL):
`title.txt` (30 characters max), `short_description.txt` (80) and `full_description.txt`
(4,000). It is written with the humanizer rules in [design.md](design.md#writing), and every
sentence describes something the Android app does today. Edit those files, not Play Console,
so the next push doesn't overwrite a change made by hand.

Graphics go in `images/` next to them and are uploaded when present: `icon.png` (512×512),
`featureGraphic.png` (1024×500) and `phoneScreenshots/*.png` (at least two). None exist yet.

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

- **Policy links:** App content → Privacy policy: `<site>/privacy`. Data safety → Data deletion:
  `<site>/delete-account`. Terms of use are at `<site>/terms`.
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
- **Data safety, collected:** email address, name (username and display name), user IDs,
  photos the user uploads, other user-generated content (recipes, comments, ratings). Purpose:
  app functionality and account management. Shared with third parties: no (hosting, image
  storage and email providers act as service providers). Encrypted in transit: yes.
- **IP address:** stored with each sign-in for security and abuse prevention. Check Google's
  current Data safety guidance on whether this needs declaring before submitting.
- **Account deletion:** users request it by email, as `/delete-account` explains, and that page
  is the web link Play asks for. Play also requires a way to start deletion inside the app for
  apps that let users create an account; the API has `DELETE /v1/me`, but neither the app nor the
  site has a button for it yet. Add one before the production review.
- **Not collected:** location, contacts, calendar, sensors, advertising ID.
- **Permissions:** `INTERNET`; `SET_ALARM` (adds a cooking timer to the phone's Clock app).
- **Target audience:** 13 and older; the app has user-generated content and is not designed
  for children.
- **Content rating:** user-generated content with moderation and reporting; no violence,
  gambling or purchases.
