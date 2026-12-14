# Google sign-in

"Continue with Google" uses Google Identity Services with an ID token only. The API checks the token
(see [security.md](security.md)); no client secret is used anywhere.

## Where it lives

- **Google Cloud project:** CrispAI (`crispai-517401`), owned by the maintainer's Google account.
- **Console:** Google Cloud console → **Google Auth Platform**. The left menu has Branding, Audience,
  Clients, Data access and Verification center.
- **Web client:** "CrispAI web". Its public ID is the default for `GOOGLE_WEB_CLIENT_ID` and
  `GOOGLE_OAUTH_CLIENT_IDS` in [`infra/deploy/docker-compose.prod.yml`](../infra/deploy/docker-compose.prod.yml).
- **Android client:** package `com.yeudaby.crispai`, using the Play App Signing SHA-1. The Flutter app
  passes the *web* client ID as `serverClientId`.

## Branding (what people see on Google's consent screen)

These are the values set in **Google Auth Platform → Branding**. The repository is the record: change a
value here first, then copy it into the Console and press **Save**.

| Field | Value |
|---|---|
| App name | CrispAI |
| User support email | the maintainer's Gmail address |
| App logo | not uploaded yet (see below). File ready: [`brand/google-oauth-logo.png`](brand/google-oauth-logo.png), 120 × 120 |
| Application home page | https://crispai.yeudaby.com |
| Application privacy policy link | https://crispai.yeudaby.com/privacy |
| Application terms of service link | https://crispai.yeudaby.com/terms |
| Authorized domains | `yeudaby.com` |
| Developer contact | the maintainer's Gmail address |

When the production domain changes, update the three links and add the new domain under
**Authorized domains** (and in the web client's authorized JavaScript origins).

### The logo

Google shows the logo on the consent screen. Uploading one means the app **must pass Google's brand
verification** before it can be published to Production (a few business days, and the domain has to be
verified in Google Search Console by the domain's owner). While the app is in Testing, a logo needs no
verification. Without a logo, an app that asks only for the basic sign-in scopes (`openid`, `email`,
`profile`) can be published without any review.

To change the logo: replace `docs/brand/google-oauth-logo.png` with a square PNG, JPG or BMP (120 × 120 is
best, 1 MB max), then in Branding press **Browse** next to *Logo file to upload*, pick the file and
**Save**. The source artwork is the app icon in [`apps/web/src/app/icon.svg`](../apps/web/src/app/icon.svg)
and the 512 × 512 Play icon.

### The description

Google's Branding page has no description field: the consent screen shows the app name, the logo and the
three links. The app's one-line description lives in the Play listing,
[`short_description.txt`](../apps/mobile/android/play/listing/iw-IL/short_description.txt), and the
longer one in `full_description.txt` next to it ([play-store.md](play-store.md)). Edit those files; the
**Play store listing** workflow pushes them.

## Leaving Testing

The app is External with publishing status **Testing**, so only listed test users can sign in. To let anyone sign in:

1. Make sure https://crispai.yeudaby.com/privacy and `/terms` load on the live site.
2. Google Auth Platform → **Audience** → **Publish app**. With no logo and only the basic scopes this
   takes effect at once. With a logo, Google asks for brand verification first.

Only the project owner presses **Publish app**.
