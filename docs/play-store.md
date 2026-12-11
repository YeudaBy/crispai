# Google Play: account and store listing

What Crispai needs from the Play Console account, and the text to paste into it. The release
pipeline itself is in [release-android.md](release-android.md).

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

Written with the humanizer rules in [design.md](design.md#writing). Every sentence describes
something the Android app does today.

**App name** (30 characters max)

```
CrispAI: מתכונים ובישול
```

**Short description** (80 characters max)

```
כותבים מתכונים, משנים את מספר המנות ומבשלים שלב אחרי שלב עם טיימרים.
```

**Full description** (4,000 characters max)

```
ב-CrispAI כותבים מתכונים, מוצאים מתכונים של אחרים ומבשלים מהם.

במצב בישול המסך נשאר דולק ומציג שלב אחד בכל פעם, באותיות גדולות, עם המצרכים שצריך לאותו שלב. זמן שכתוב בשלב הופך לטיימר בלחיצה. הטיימר נוסף גם לשעון של הטלפון, כך שהוא מצלצל גם כשהאפליקציה סגורה. אם יצאתם באמצע, תחזרו לאותו שלב.

שינוי מספר המנות מעדכן את כל הכמויות במתכון.

אפשר לכתוב מתכון גם בלי חיבור לרשת. הטיוטה נשמרת במכשיר ועולה לחשבון כשהחיבור חוזר.

מתכונים ששמרתם נשמרים גם במכשיר, עם התמונות, ואפשר לפתוח אותם ולבשל מהם בלי אינטרנט. אפשר לסדר אותם באוספים, לעקוב אחרי בשלנים, להגיב ולסמן שבישלתם מתכון.

מתכון שנכתב באנגלית מוצג משמאל לימין, גם כשהאפליקציה בעברית.

אין באפליקציה פרסומות ואין בה כלי מעקב.
```

**Category:** Food & Drink. **Contact email:** a public address the owner chooses.
**Privacy policy:** the web app's `/privacy` page on the production domain.

Graphics still to make: icon 512×512, feature graphic 1024×500, at least two phone screenshots.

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
- **Account deletion:** users request it by email, as the privacy policy explains. Play asks for
  a web link where users can request deletion: use the `/privacy` page until an in-app or web
  deletion flow exists.
- **Not collected:** location, contacts, calendar, sensors, advertising ID.
- **Permissions:** `INTERNET`; `SET_ALARM` (adds a cooking timer to the phone's Clock app).
- **Target audience:** 13 and older; the app has user-generated content and is not designed
  for children.
- **Content rating:** user-generated content with moderation and reporting; no violence,
  gambling or purchases.
