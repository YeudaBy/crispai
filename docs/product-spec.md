# Product specification

The behavioral spec for every user-facing feature. Acceptance criteria (**AC**) are written so they can become tests.

1. [Accounts and profiles](#1-accounts-and-profiles)
2. [Recipe editor](#2-recipe-editor)
3. [Recipe viewer](#3-recipe-viewer)
4. [Cooking mode](#4-cooking-mode-מצב-שף-in-the-ui)
5. [Social](#5-social)
6. [Discovery and search](#6-discovery-and-search)
7. [Notifications](#7-notifications)
8. [Admin console](#8-admin-console)
9. [Cross-cutting UX](#9-cross-cutting-ux)

---

## 1. Accounts and profiles

- Sign up with email and password (minimum 10 characters, checked against a list of breached passwords), Google, or Apple.
- On sign-up, the user picks a handle. One is suggested from their name. Handles are unique and case-insensitive: 3–30 of a–z, 0–9 and _, and a few names (admin, support, crispai…) are reserved. The handle doubles as the username: people sign in with their email or their username, and can change the username on the profile page (Settings → Profile).
- Until the email is verified, the user can create drafts but cannot publish or comment.
- A profile shows an optional wide banner photo, the avatar, display name, handle, bio, links, counts (recipes, followers, following), and tabs: *Recipes*, *Cooked*, *Collections* (public ones only).
- Settings come in two parts. **Profile** (`/settings/profile`) is the public face, for people who share recipes: display name, username, bio, profile photo, banner, drawing (shown when there is no photo) and social links. A picked photo opens a cropper first: drag to position, pinch, scroll or use the slider to zoom; a round frame for the profile photo and a 3:1 frame for the banner. **Account** (`/settings`) is for everyone: email and sign-in methods, change password (only when the account has one), measurement system (metric/imperial: it decides how every recipe's units are shown), cooking-mode defaults, notification preferences, connected logins, active sessions (with "sign out everywhere"), export data, delete account.

- **Verified badge** (`/settings/verification`, free): a *chef* badge for people who cook for a living, a *creator* badge for people who publish recipes online. To ask, the account needs a verified email, a profile photo and bio, at least 5 published recipes and an account at least 30 days old (`VERIFICATION_*` settings; two-step sign-in becomes a check once members can turn it on). The request names 1–5 links to the person's accounts and gets a proof code to put in one of their bios. Staff check the code at `/staff/verifications` and approve (optionally as the other kind), reject with a note, or later revoke with a note. The user is told each time. The badge shows next to the name on the profile, the recipe page, recipe cards and comments. No ID documents are collected. "Pretends to be someone else" is a report reason on accounts.

**AC**
- Deleting an account soft-deletes it immediately. The user's content stops being visible and personal data is purged after 30 days. Recipes that others forked keep the attribution "deleted user".
- Exporting data produces a ZIP file (JSON + images) emailed as a link that expires after 24 hours.

## 2. Recipe editor

**Principles:** the editor is keyboard-first, never loses work, and treats structure as optional. A user can paste a whole recipe and clean it up later.

### Layout
1. **Header:** title, cover image (drag and drop, or paste from the clipboard), description.
2. **Details:** servings (amount + unit), prep, cook and rest times (with an `h:mm` picker), difficulty, cuisine, categories, tags (autocomplete; new tags can be created), dietary flags.
3. **Ingredients:** sections, each a list of lines.
   - Typing `2 cups flour, sifted` and pressing Enter parses the line immediately into chips for *quantity | unit | name | note*. Clicking a chip lets you edit it.
   - Pasting multiple lines creates one line per row. Lines are parsed in a batch with `POST /parse/ingredients`.
   - A line that fails to parse is still saved, using `raw_text`, and gets a subtle "not scalable" marker.
   - Lines can be reordered by dragging or with Alt+↑/↓. Lines can be dragged between sections.
   - Lines can be marked optional.
4. **Steps:** sections, each a list of steps.
   - Durations are detected automatically as you type ("bake for 25 minutes", "10–12 דקות"). They appear as suggested timer chips, which you accept with a click. You can also add timers manually.
   - Each step can also have its own time, set with a slider, and a kind: hands-on work, cooking or baking, or waiting. The step times add up into the recipe's prep, cook and rest times, unless the author typed a different total. The recipe page and cooking mode show the time under the step.
   - "Link ingredients": a multi-select of this recipe's ingredients. The editor suggests links by matching ingredient names that appear in the step text.
   - Optional photo or short video (up to a minute) per step, to show a harder step. It appears under the step on the recipe page and in cooking mode. Videos never autoplay with sound: they show a poster frame and play when tapped. Optional temperature.
5. **Extras:** equipment, tips, source attribution.
6. **Publish panel:** visibility, a validation checklist, a preview button and a publish button.

### Behavior
- **Autosave:** changes are saved 1.5 s after typing stops, and immediately when the editor loses focus or the user navigates away. A status indicator shows *Saving… / Saved / Offline, will sync*.
- **Concurrency:** saves send `If-Match: <version>`. If the server answers `412`, the editor shows a dialog that compares the server version with the local one, and the user chooses which to keep. This happens when the same recipe is edited in two tabs or on two devices.
- **Drafts** are private until published. Editing a published recipe edits it live. Every publish adds a revision, and the author can view or restore old revisions.
- **Validation before publish:** a title, at least 1 ingredient, at least 1 step, and a cover image (recommended but not required; a warning is shown). The user gets clear inline errors, not only a toast.
- **Undo/redo:** Ctrl/Cmd+Z works within the session.
- **Mobile editor:** the same capabilities in a stacked layout. Drafts work offline (stored in Drift) and sync later.

**AC**
- A 10-ingredient, 6-step recipe can be entered using only the keyboard.
- Closing the tab within 2 s of typing loses no data. This is tested with `beforeunload` + `sendBeacon` or an immediate flush.
- Pasting the test corpus (`docs/fixtures/paste-corpus/*.txt`, added in phase 1) parses at least 90 % of lines into a quantity and unit.

## 3. Recipe viewer

- Layout: hero image, title, author (with a follow button), stats, actions (like, save, share, fork, print, **Start cooking**).
- The meta row shows times, servings, difficulty and dietary badges.
- **Servings scaler:** ± buttons or direct entry. All quantities update at once, without a trip to the server. Quantities are shown as fractions where natural ("1½ cups"). Each unit has its own rounding rules.
- **Units** follow the reader's settings (metric/imperial). There is no toggle on the page. Anonymous readers see the recipe as written. Amounts already in the reader's system are never altered.
- **Sections:** ingredients and steps can be grouped under titles ("לרוטב", "לזיגוג"). Pasting a header line such as `לרוטב:` or `# Glaze` starts a new section.
- **Ingredient checklist:** tick ingredients off. The ticks are kept on the device for the recipe.
- Steps are numbered. Timer chips can be tapped to start a timer without entering cooking mode.
- Comments, ratings and cooked posts appear below the recipe.
- SEO: server-rendered, with schema.org `Recipe` JSON-LD, a canonical URL and an OG image (the cover with the title overlaid).
- Print view: a single column, no chrome, with a QR code linking back to the recipe.

## 4. Cooking mode ("מצב שף" in the UI)

> **Goal:** a phone or tablet leaning on the backsplash is easier to follow than paper, even with flour on your hands.

### Entering and leaving
- The **Start cooking** button appears on the viewer, the feed card's quick actions, and the offline library.
- Entering cooking mode requests fullscreen (web) or immersive mode (mobile), **acquires a screen wake lock**, applies the cooking theme, and keeps the servings currently selected in the viewer.
- Before step 1 there is an optional "Mise en place" screen: the full ingredient checklist plus equipment.
- To leave, use the ✕ button (it asks for confirmation if timers are running) or Esc. Leaving releases the wake lock and saves the session.

### Display
- **One step per screen.** The step text is shown at a large size: at least 28 px or sp by default, adjustable in steps from 24 to 48 with the A−/A+ buttons, or freely from 20 to 72 by pinching the step with two fingers. A pinch never turns the page, and the size is kept for next time. Line length is at most about 60 characters on tablets.
- Under the step: **"You'll need"** lists the linked ingredients with scaled quantities, each tickable.
- Progress: step *n / N*, plus a section title when the recipe has sections.
- Themes: *Light*, *Dark* (default at night), *High contrast*. Every theme meets WCAG AAA contrast for step text.
- Layout adapts: in portrait, the step is above the ingredients. In landscape and on tablets they appear in two columns. A "kitchen display" layout is used at 1024 px or wider.
- RTL is fully supported.

### Navigation (for messy hands)
- Very large **Next** and **Back** hit areas: the right and left thirds of the screen, mirrored in RTL.
- Swipe left and right. Keyboard: ←/→, Space, PgUp/PgDn. Bluetooth page-turner pedals work because they send arrow or page keys.
- The step overview drawer lets the user jump to any step.
- Accidental touches are prevented: scrolling the step text never triggers navigation, and there is a 300 ms debounce.
- *(Later)* Voice commands: "next", "back", "repeat", "start timer", "how much flour?".

### Timers
- Timer chips on a step start the timer with one tap.
- **Several timers can run at the same time.** They appear in a persistent tray showing label, remaining time, and pause/reset/+1 min controls.
- When a timer ends: an alarm sound (choice of sound, volume follows the system), vibration, and a full-width banner.
  - Web: the Web Notifications API is used if permission was granted, and the alarm plays an audio element. The tab title flashes.
  - Mobile: a **local notification is scheduled for the moment the timer ends**, so the alarm fires even if the OS suspends the app. Timers survive app restarts because they are stored as `started_at` + duration, not as countdown state.
- Timers continue running when the user moves between steps.

### Screen awake
- Web: `navigator.wakeLock.request('screen')`, re-requested on `visibilitychange` because browsers release it when the tab is hidden. If the API is not supported, show a dismissible hint: "Your browser may let the screen sleep."
- Mobile: `WakelockPlus.enable()` while cooking mode is active, and disable when leaving it or when the app goes to the background without timers.
- Users can turn keep-awake off in settings. It is on by default.

### Session and offline
- Progress (current step, ticked ingredients, completed steps, timers) is saved locally right away and synced to `PUT /cooking-sessions/{recipe_id}` with a debounce. Opening cooking mode again offers "Resume at step 4?".
- Saved recipes work fully offline on mobile and in the PWA, including images.
- **My book (Android):** a recipe book kept only on the phone, with no account and no network. The Saved tab is now "הספר שלי", with two views: *בטלפון* (the book) and *שמורים* (the cloud Saved list). In the book you can write a recipe (title, language, description, servings, times, ingredients and steps as text, tips, a 4:3 photo), edit or delete it, and open it on the normal recipe page and in chef mode. Quantity scaling and step timers ("20 דקות") work on the device. Any cloud recipe can be saved to the book from its menu: the book keeps a frozen, editable copy with the author's credit and the photo; saving it again opens the existing copy and never overwrites edits. Your own book recipes can be published to קריספי (this opens a draft; the book keeps its copy). Copies of other people's recipes cannot be published. Cooking progress for book recipes stays on the phone.
- Finishing the last step shows a "Done! 🎉" screen with **Rate**, **Post a photo (I cooked this)**, and **Add a note to self**.

**AC**
- The screen does not dim during a 30-minute session on Chrome Android, Safari iOS 16.4+, the iOS app or the Android app.
- A 10-minute timer started on iOS rings on time even if the app is put in the background and the phone is locked.
- Every control is usable at arm's length. Hit targets are at least 64 px or dp in cooking mode.
- Font size, theme and keep-awake preferences persist across sessions and devices.

## 5. Social

| Feature | Rules |
|---|---|
| Follow | One-directional. No approval is needed (there are no private accounts at MVP). Following yourself is not possible |
| Block | Hides both users from each other everywhere, and removes follows in both directions. Takes effect immediately |
| Like | A toggle. Counts are visible. The author is notified (grouped) |
| Save | Saves to the default "Saved" collection with one tap. A long-press saves to a specific collection |
| Collections | Private by default and can be made public. Recipes can be reordered. A collection can be shared by link |
| Comments | Up to 2,000 characters. One level of replies. Can be edited within 15 minutes ("edited" marker). The recipe author can pin one comment and can delete comments on their own recipe. Mentions use @handle |
| Ratings | 1–5 stars. Requires an "I cooked this" post or a completed cooking session (this reduces fake ratings). One rating per user per recipe, and it can be changed |
| Cooked posts | A photo (optional) and a note. Shown on the recipe and on the user's profile |
| Fork | Creates a private draft copy that links to the original ("Remixed from @x"). The original author is notified when the fork is published |
| Share | The native share sheet on mobile. A copy-link button plus share targets on web. The share URL has OG data |
| Report | Available on any recipe, comment, cooked post or user. Requires a reason |

**Feeds**
- *Following:* recipes and cooked posts from people you follow, in reverse-chronological order.
- *Discover:* a ranked mix of trending recipes (likes, saves and cooked posts with time decay, computed every 15 minutes), editor's picks, and new recipes from verified creators. Personalization by liked categories comes later.
- Blocked users and hidden or under-review content never appear in either feed.
- *Activity:* "Sarah cooked yeast cake, from Yeuda's recipe", with the cooked photo when there is one. Events: cooked, published, commented (an author answering on their own recipe is left out). Two tabs: people you follow (plus your own) and everyone.
- Each member picks who sees their activity in Settings: **followers only** (the default: named, and only to followers), **public** (named, to everyone) or **anonymous** (to everyone as "someone", and kept out of followers' following tab, where it would give the name away). You always see your own. The choice applies to past activity too, because the feed is built when read. It covers the feed only: a cooked post or comment still shows its author on the recipe page. The same choice decides who sees the Activity tab on their profile: everyone (public), followers (the default; others see it is locked) or nobody (anonymous, so the tab is not shown). Following someone adds their activity to your feed, not to your notifications.

## 6. Discovery and search

- A single search box with suggestions as you type (recipes, users, tags).
- Filters: category, cuisine, hands-on time (prep time, or cook time when there is no prep time; waiting does not count; ≤ 15, 30, 45 min, 1 h, 2 h), difficulty, dietary flags, "has ingredient" / "without ingredient".
- Sort by relevance, newest, most saved or top rated.
- Hebrew and English are tokenized with the right Postgres FTS configuration, plus trigram matching to handle typos.

## 7. Notifications

- Types: follow, like (grouped), comment, reply, mention, fork, cooked, system or announcement.
- Channels: in-app (bell icon with unread count), push (web browsers and the Android app), and email. Each channel can be turned on or off per type. Defaults: in-app all on; push on except likes; email off. Account emails (verification, password reset) are always sent.
- There are quiet hours for push (off by default). A push due in quiet hours waits until they end.
- Every notification email has a one-click unsubscribe link (RFC 8058) that turns notification emails off without signing in.
- Announcements from the team: in-app on by default; push and email only for users who opt in. Staff (admin and up) send them from the staff area (`/staff/announcements`; the separate admin console comes later) to everyone who opted in, after seeing how many each channel reaches, and can send a test to themselves first.
- After signing up (email or a new Google account), people see a short welcome step (`/welcome`): browser push, emails about replies, team updates, and who sees their activity in the feed. They can skip it and change everything later in settings. The email unsubscribe link opens `/unsubscribe`, which asks before it stops anything, so a mail scanner opening the link changes nothing.

## 8. Admin console

Separate app at `admin.<domain>`, staff only, MFA required.

| Area | Capabilities |
|---|---|
| Dashboard | Signups, DAU/WAU, recipes published, cooking sessions, open reports, error rate (linked from monitoring) |
| Users | Search by email, handle or id. Detail page with profile, content, reports and moderation history. Actions: change role (admin+), verify creator, suspend (with a duration), ban, force logout, resend verification. Personal data is masked by default; revealing it is audited |
| Recipes | Search and filter by status, moderation state or author. Read-only preview. Hide, restore, feature or unfeature, and view revisions |
| Comments and cooked posts | Listing with filters. Hide, restore, delete |
| Moderation queue | Open reports sorted by age and severity. Claim, resolve (action plus note) or dismiss. Duplicate reports are grouped by target. Shows how long each report has been waiting against its SLA |
| Taxonomy | CRUD for categories, cuisines, units, dietary flags, the ingredient catalog and equipment. Tags can be merged, renamed or blocked. Names are edited in Hebrew |
| Feature flags | Toggle, rollout percentage, targeting rules |
| Announcements | Send a message to users who opted in, in-app, by push and by email (admin and up). Shows how many each channel reaches and offers a test to yourself first |
| Audit log | Filter by actor, action, target or date. Shows before and after diffs. Exportable as CSV |

**Rules:** every mutating admin action asks for a reason when it affects a user, writes to the audit log, and is protected by role checks on the server. Moderators cannot change roles or taxonomy.

## 9. Cross-cutting UX

- **Design language:** warm, food-first and clean, continuing the prototype's brown and mint palette. Light and dark modes.
- **Loading:** skeleton screens; avoid spinners. Optimistic updates for likes, saves and follows.
- **Empty states:** every list has a helpful empty state with a call to action.
- **Errors:** error messages are written for people. Show a retry button. Never show raw error codes.
- **Motion:** subtle, and respects `prefers-reduced-motion`.
- **Language:** the UI is Hebrew-only (RTL) for now; there is no language switch. Every recipe has a `language` chosen by its author, and its content is shown in that language and direction. Recipes are not translated (a later idea: authors adding their own translation).
