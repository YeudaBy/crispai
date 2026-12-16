# Design system v2: "cookbook"

Launch track L1 in [PLAN.md](../PLAN.md). The look of a well-made printed cookbook, not an app
template: near-white or near-black pages, ink and one warm accent, generous white space, and
hairline rules instead of heavy cards and shadows. Controls come from shadcn/ui (web) and
shadcn_ui (Flutter), themed with the tokens below.

The visual reference is the design canvas (home, recipe, cooking mode and foundations boards):
<https://claude.ai/artifact/VoJQMwaMtNDWZCWohDVAd2>. The code is the source of truth:
`apps/web/src/app/globals.css` for tokens, `apps/web/src/app/layout.tsx` for fonts.

## Colour

Components use semantic tokens only (`bg-bg`, `text-ink-muted`, `border-line`…).

| Token         | Light             | Dark            | Use                                  |
| ------------- | ----------------- | --------------- | ------------------------------------ |
| `bg`          | `#FBFBFA`         | `#0A0A0A`       | page                                 |
| `surface`     | `#FFFFFF`         | `#141414`       | fields, sheets, menus                |
| `surface-2`   | `#F2F1EF`         | `#1F1F1F`       | wells, image placeholders, hover     |
| `ink`         | `#171615`         | `#F4F4F3`       | text                                 |
| `ink-soft`    | `#3F3C39`         | `#D6D4D1`       | long body text                       |
| `ink-muted`   | `#68645F`         | `#A8A49F`       | meta, captions                       |
| `line`        | `#E6E4E1`         | `#2B2B2A`       | hairline rules (decorative)          |
| `line-strong` | `#8A8580`         | `#77736E`       | field and control borders (≥ 3:1)    |
| `accent`      | `#B5381F` paprika | `#E8704F` ember | links, primary buttons, step numbers |
| `fresh`       | `#55702E` leaf    | `#8FAE5E`       | success, "cooked", diet tags         |
| `danger`      | `#A11B2B`         | `#FF8A80`       | destructive actions, errors          |

People pick light, dark or the device's setting with a small segmented picker: in the header's
menu on phones and tablets, in the footer on desktop. It is a `theme` cookie kept for a year, so
the server renders the right one with no flash; it is per browser, not synced to the account. The
Android app has the same three choices in Settings (gear icon on the profile), kept on the
device; its palette lives in `apps/mobile/lib/app/palette.dart`. shadcn's token names (`primary`, `muted-foreground`, `border`, `input`,
`ring`…) are mapped onto these in `globals.css`. `fresh` is the logo's leaf green (the `leaf` token), so the app has one green; use it sparingly,
for small touches. Android's `palette.dart` should take the same two values. Contrast promises are enforced by
`apps/web/src/app/tokens.test.ts`. Cooking mode keeps its
three themes (light, dark, high contrast), all AAA for step text.

## Type

- **One family:** Heebo (variable, OFL-1.1) for display, UI and body. It is light and modern,
  and its Latin letters follow Roboto, so mixed Hebrew and English reads evenly.
- **Weights:** 400 for text, 500 for headings, buttons and labels, 600 only for the wordmark.
  Nothing heavier.
- **Scale (compact):** body 15 px with 1.55 line height; `h1` 24 px, `h2` 17–20 px. Form fields
  stay at 16 px so iOS does not zoom on focus.
- Self-hosted at build time by `next/font`; the browser never calls Google. The Android app
  bundles the same Heebo files.
- Quantities use `tabular-nums`. Recipe content keeps its own `lang`/`dir`.

## Shape and depth

- Radius: `rounded-tile` (6 px) for photos, `rounded-card` (10 px) for fields, buttons and
  panels. `rounded-full` only for chips, timers, avatars and the floating
  nav.
- Buttons and fields are 44 px tall (48 dp on Android), with medium weight text.
- No browser-default controls. Buttons, fields, selects, checkboxes, radios, switches, menus,
  dialogs and toasts come from shadcn/ui in `apps/web/src/components/ui` (Radix underneath),
  and from shadcn_ui in the Flutter app. Long fixed lists in forms (the editor's difficulty,
  cuisine and units) use `NativeSelect`, the phone's own picker in the same frame; short filters
  use the Radix `Select`. Nothing asks through `window.prompt` or `window.confirm`.
- Form-level errors and confirmations show as a toast (Sonner) that can be swiped away; a
  field's own error stays under the field.
- No shadows, except a single soft one on floating layers (menus, the floating nav, sheets).
- Separate content with space and 1 px `line` rules, not boxes.
- Phones and tablets get the same floating nav on the web and in the Android app: a centered
  pill above the safe area. Inactive destinations show only their outline icon; the active one
  fills its icon and grows an `accent-soft` pill with its label.
- On phones and tablets the header's menu is a Sheet that slides in from the inline end and
  closes when a link is followed.
- The site footer is compact: one centered row of small muted links (one line with the
  copyright from `sm`), underlined only on hover or focus. Short pages push it to the bottom of
  the screen, and it leaves just enough room for the floating nav.
- Multi-select filters and tags are toggle chips (`ChipSelect`): pills with `aria-pressed`, a
  check and the `accent-soft` fill when picked. No checkboxes inside chips.
- Search picks a category from a sideways-scrolling row of monochrome icon tiles (a radio
  group, like a food-ordering app's category row) and difficulty from a four-stop slider.
- Password fields show or hide with an eye icon button inside the field, at the inline end.
- Destructive or irreversible actions confirm in an AlertDialog (`useConfirm()`), never
  `window.confirm`.
- Fields with `dir="auto"` follow the page (RTL) while the placeholder shows, then the text's
  own direction once someone types.

## Logo

A chef's hat drawn as one brick-red line (`accent`), a spoon inside it and a green leaf
(`fresh`) at its corner, on paper (`bg`). Flat: no gradients or shadows. Every file comes from
`docs/brand/build_logo.py`, so the web icon, the Android launcher icons and the Play Store
icon always match:

- Web: `apps/web/src/app/icon.svg` (tab, PWA) and `apple-icon.png`.
- Android: an adaptive icon (`drawable/ic_launcher_foreground.xml` on the paper colour, kept
  inside the 66 dp safe circle), a one-colour `drawable/ic_launcher_monochrome.xml` for
  Android 13+ themed icons (the leaf's paper halo becomes a real gap there), plus legacy
  `mipmap-*/ic_launcher.png`.
- Play Store: `docs/brand/play-icon-512.png`.

The wordmark is "Crispi" in Shrikhand (SIL Open Font License), drawn as outlines so no font is
loaded. The dot of the first i is the logo's chef's hat in `accent`, and the dot of the last i
is a basil leaf in `leaf`; the letters take the text colour. It lives in
`apps/web/src/components/wordmark.tsx` and is built from the font by
`docs/brand/build_wordmark.py`. On a photo, set `--wordmark-hat` and `--wordmark-leaf` to the
dark theme's accent and leaf.

## Default avatars

People with no photo get one of ten kitchen things in a chef hat (pot, whisk, rolling pin…), picked
from their user id. The drawings and the picking rule are in `packages/default-avatars`
(`avatars.json`, built by `build.py`); the web draws them in `kitchen-avatar.tsx`.

- Colours: lines and eyes in `ink` (`#171615` light, `#F4F4F3` dark), the hat band in `accent`
  (`#B5381F` light, `#E8704F` dark), on a `surface-2` circle (`#F2F1EF` light, `#1F1F1F` dark).
  Never draw the lines in a colour close to the circle, or the face disappears.
- Lines stay 1.25 px at every size (non-scaling), so the drawing doesn't get heavy when large.
- The face is kept apart in the data (`face.strokes`, `face.eyes`, `face.center`). Under about
  40 px, draw it 1.7× larger around `face.center` with a 1.5 px smile; up to about 64 px, 1.25×.
  Give each eye a 1 px outline so it stays visible at 24 px. At 24–32 px the face as drawn is
  only a few pixels wide and reads as no face.
- Android should follow the same colours and face sizes when it draws them.

## Taxonomy icons

Every category, cuisine, dietary flag and difficulty has a small drawing in the same line as the
default avatars. They replace stock icons wherever a category, cuisine or diet is shown next to
its name: the category tiles and circles, the diet chips in search and the editor, and the
category, cuisine and diet pills on a recipe. The drawings are in `packages/taxonomy-icons`
(`icons.json` and `svg/`, built by `build.py`); the web draws them in `taxonomy-icon.tsx`.

- Keys are the API's codes: category and cuisine slugs, dietary flag codes, difficulty values,
  plus `all` for "every category". A code with no drawing falls back to the chef hat.
- On a 32 grid: `ink` paths in the text colour, `accent` paths in `accent`, `fill` shapes filled
  in `accent` (only difficulty uses them, filling one, two or three bars).
- Diets that leave something out (gluten, dairy, nuts, eggs) cross the thing with an accent
  slash. Meat, dairy and parve carry a small accent seal with a check.
- Lines stay 1.5 px at every size. Show them at 20–28 px, always next to the name.
- On a coloured pill (the green diet pills) draw the accent parts in the text colour too.
- Android should use the same drawings and keys.

## Motion

Short (150–200 ms), easing out. Controls shrink a little while pressed, and a tap that did
something gets a small pop and a tick. Everything stops under `prefers-reduced-motion`; colour and
icon changes stay. Tokens, patterns and haptics are in [motion.md](motion.md).

## Input

Prefer gestures over typing. Pick a time with a dial or a range picker, an amount or a level with a
slider, a choice with chips. Keep a typed field as the fallback for exact values, not the first
way in. This guides new screens on the web and on Android; existing screens change as we touch
them.

- Recipe editor (web): prep, cook and rest times are `MinutesSlider`s over stops a cook would
  pick (5-minute steps up to 50, then wider, up to two days), read out as people say them. A time
  from an older recipe that is not a stop keeps a stop of its own. Servings use the same −/+
  stepper as the recipe page, and difficulty is a row of chips with their icons.

## Profile

A cook's page (`/@handle`, and the profile tab on Android) uses the recipe page's layout: a photo
across the top that fades and drifts as you scroll, and the page on a round-cornered sheet that
slides up over it.

- The photo is the cook's banner. Without one it is a mosaic of up to three of their recipe
  covers, and with no covers either, a soft gradient with the chef's hat.
- The avatar (92 dp, 132 px wide) sits half over the sheet's top edge, ringed in the page colour.
  Under it: the name with the verified mark, `@handle` and a "follows you" chip, the bio, the
  social links as quiet round icons, and "on Crispi since" the month joined.
- One row of actions: Follow (filled; outlined with a check once following), a round Share, and a
  round ⋯ menu with Block (asks first) and Report. On your own page: Edit profile and Share profile.
  Following pops and vibrates like a like. On Android the row holds only Follow (or Edit profile
  and Share); Report and Block are in the floating ⋮ menu at the top.
- The counts (recipes, followers, following) sit in one card, each with its icon, the number large
  and the word under it.
- Once the photo has scrolled away, a bar with the cook's name fades in at the top.
- Tabs as a segmented control: Recipes (with the count), Collections (only when there are public
  ones) and Activity. On the web tabs are links (`?tab=collections`), so each has an address.
- Recipes: with four or more recipes, the most liked one (with at least one like and a cover)
  leads as a wide card marked "most loved". Then a grid of cards: a square cover with the total
  time on it, the title, the star rating and how many times people cooked it.
- Activity: the same bubbles as the cooking chat (cooked posts, published recipes, comments), only
  this cook's, newest first, without the name on each bubble. Who sees it follows the cook's own
  setting: everyone when public; followers only by default, so anyone else sees a locked card
  that asks them to follow; and no tab at all when the cook posts anonymously, since listing it
  under their name would give them away. Blocked either way, there is no tab. On your own page a
  line says who sees your activity, with a link to change it.
- No recipes yet: one line, and on your own page a button to start the first one.
- Android mirrors this order and these sizes. Share opens the phone's share sheet, and a social
  link opens in the browser (copied, with a toast, when no browser takes it). The profile tab has
  the settings, drafts and cooking chat buttons floating over the photo.

## Floating top buttons

Android screens whose top bar would hold only a back arrow (someone's profile, a recipe) have no
top bar. A round back button floats at the start and, when the screen has a menu, a round ⋮ button
floats level with it at the end.

- 48 dp circles on the surface colour at 88% with a hairline and a soft shadow, so they read on a
  photo and on the page. They sit 8 dp below the status bar and 12 dp from the sides (on a profile
  banner, inside its corners).
- With no photo at the top, the content starts below them. A strip the page colour sits behind
  the status bar once content scrolls under it; over a cover photo a soft shade does that job and
  the status-bar icons turn light.
- The ⋮ menu holds the screen's actions: on a profile, Share and (someone else's) Report and Block;
  on a recipe, the recipe menu (see motion.md, "Recipe actions").
- Screens with a real title (settings, search, the cooking chat) keep their top bar.

## Edit profile photos

On the edit profile screen (web and Android) the banner and the round photo carry their own
controls: a small round edit button (pencil) and, only when a photo is set, a round delete button
(trash, in the danger colour). On the banner they sit together at the bottom end corner; on the
round photo, edit at the bottom end and delete at the top end. 44 px on the web, 40 dp on Android,
on a see-through surface with a hairline and soft shadow. Each has a tooltip and a spoken label
("החלפת הבאנר", "הסרת התמונה"), and edit shows a spinner while the photo saves.

## Navigation

- The phone menu pins the person's avatar, name and @handle to its bottom edge, opening their
  profile, with a settings icon beside it. The desktop header shows the same pair: avatar and name,
  then a settings icon.
- There is no separate "edit profile" entry: it is in the profile's own actions and in the
  settings' profile tab.
- Links are never underlined. Inline links take the accent colour; a link that is an action is a
  small button or a call to action.

## Home

The home page is sectioned, the same order on the web and on Android:

- A muted greeting by the part of the day in Israel ("ערב טוב, יהודה", the first name when signed
  in), then a question as the heading, picked at random from a short list ("מה מבשלים או אופים
  היום?" and friends). It types itself in letter by letter, about 45 ms a letter; screen readers
  get the whole question at once, and with reduced motion it simply appears. Signed-out visitors
  also get one line on what Crispi does.
- On Android, home has no top row with the app name or the profile picture: the greeting comes
  first. The profile is in the bottom bar, and settings and "מה מבשלים" (the flame) are buttons
  at the top of the profile tab.
- Search (placeholder "מתכון, מצרך או שף") with a small search icon inside the field at its
  start, no "חיפוש" word and no separate button. On Android the notifications bell, with its
  unread count, sits beside the field (a sign-in button when signed out). Then the categories as round icons with the name under
  each: "הכל" first, scrolling sideways on a phone and wrapping on wider screens.
- "מהיר לאמצע השבוע": popular recipes of 30 minutes or less hands-on, as a carousel of tall
  cards (photo filling the card, title and time · difficulty over a dark fade at the bottom).
  Android uses Material 3's multi-browse carousel (big, medium and small cards that narrow as they
  scroll off); the web snaps card by card and, where the browser can, shrinks a card at the edges.
- Every section title has a small accent icon (quick: clock-bolt, following: users, trending:
  trending-up, new: sparkles, recipe of the week: award, "מה מבשלים": flame). "See all" is a thin
  arrow at the end of the title line pointing the way the page reads, never the word "הכל"; its
  spoken name is "כל המתכונים: <title>".
- "המתכון של השבוע": the top trending recipe, given the whole width, with a big photo and its
  author.
- Then the feeds as grids: from people you follow, trending (without the recipe of the week) and
  new.
- Section headings are small (18 px on a phone) with the "see all" link at the end of the line.
- Under the categories, quick filters as plain pills in everyday words ("חצי שעה וזהו",
  "קל להכנה", "צמחוני", "בלי גלוטן"), each opening search with that filter. Android has them; they
  suit the web too, above the quick row.
- Android shows the feeds as sideways rows of tiles rather than grids, so home stays short on a
  phone; "הכל" opens each feed in full as a grid.
- Cards and pills shrink to 97 % while pressed (docs/motion.md), and loading rows show quiet grey
  placeholders in the tiles' shape; the steam loader is for the first load only.
- A brand-new site with no recipes shows a drawing from packages/empty-states and a "מתכון חדש"
  button instead of empty sections.

## Recipe page

- A recipe with a cover photo shows it full width behind the recipe. The recipe sits on a sheet
  that starts 40 px over the bottom of the photo with round top corners (28 px). As the page
  scrolls, the sheet slides up over the photo; the photo drifts up at a third of the speed and
  fades out, and the corners straighten with it. Android shows a bar with the title once the
  photo is gone, between the floating back and ⋮ buttons. With reduced motion the photo
  only fades. On paper the photo sits above the recipe as a plain picture.
- From the top: categories and cuisine, the title, the description, then the author row (avatar,
  name, and "מתכון מקורי · N גרסאות" when others forked it). A rating chip ("★ 4.6 (12)") sits at
  the end of that row and jumps to the rating card.
- Under the author, the actions as one row of equal tiles (52 px, soft fill): like and save with
  their counts, edit for the author, and ⋯ for the rest.
- Then the facts card: total time, difficulty and servings in equal columns with an icon, a
  thin bar that splits the total into prep, waiting (striped) and cooking when at least two of
  them are known, and two pills that lead to the comments and to "הכינו את זה".
- At the end of a published recipe that is not yours, a soft card asks "הכנתם? איך יצא?" with the
  stars in the middle.
- Phones show one column at a time: a segmented pill switches between "מצרכים" and
  "שלבים · N". Wide screens and print show both side by side.
- Above the title, the recipe's categories and cuisine as small pills; dietary flags and tags as
  pills under the actions. Each is a link: a category, cuisine or flag opens its browse page, a tag
  a search for it. Android does the same.
- A fork says whose recipe it came from ("גרסה של שקשוקה מאת דנה", a link to it), or that the
  original is no longer available. A recipe that others forked shows how many versions it has.
- On paper: no menus, popovers or dialogs, and a line at the end with the recipe's address on
  Crispi.
- Phones get a fixed bar at the bottom in place of the main navigation: "מתחילים להכין" filling
  the width, and a round button that adds the missing ingredients to the shopping list. Wide
  screens keep the start button above the ingredients.
- Android has the same layout, the same segmented pill and the fixed "מתחילים להכין" bar. It has
  no shopping list yet, so the bar holds only the start button. It has no top bar: the back
  button and the ⋮ menu float as round buttons over the photo (see "Floating top buttons"),
  so its row of action tiles has no ⋯ tile.
- The ingredient count ("2 מתוך 8 מוכנים") turns the fresh green once something is checked, with
  "ניקוי סימונים" beside it. Suggested for the web too.
- Tips sit on a soft card with a small kitchen drawing (the spoon) at the start. Suggested for
  the web, where the tips card is plain.
- Changing the servings keeps the page as it is while the new amounts load; only the number
  dims. Nothing jumps back to a loader.
- Someone else's recipe, comment or "הכנתי את זה" post can be reported: the recipe from its "more"
  menu, the others with a quiet "דיווח" under each. Your own show edit and delete instead, and so
  does anything a moderator can delete.

## Shopping list

- One list, things still to buy first and ticked ones last. No heading per recipe: tapping an
  item from a recipe opens a small card about that recipe (photo, title, author, time, when it was
  added, a button to the recipe).
- While that card is open the rest of the page dims (black at 25%, 45% in dark mode, no blur) and
  the card sits on the lighter surface with a deep soft shadow. A tap on the dimmed page closes it.
  Use the same scrim for any small panel that should hold the eye (`PopoverContent scrim`).

## Writing

Product text (UI strings in `messages/he.json` and `app_he.arb`, empty states, emails, the
landing page) is reviewed with the humanizer skill (`npx skills add blader/humanizer`). In
short:

- Say the fact. No "not just X, but Y", no one-line closers that repeat the line before, no
  "here's the thing" run-ups.
- No sales words ("smart", "seamless", "powerful", "magic") and no inflated claims. Name what
  the feature does: "שינוי מספר המנות מעדכן את הכמויות", not "התאמת כמויות חכמה".
- Lists of three only when there are three things. Dashes and bold only where they carry
  meaning.
- Buttons are verbs ("שמירה", "פרסום"). Errors say what happened and what to do next.
- Cooking and baking both. Where a line speaks about making food, it fits a cake as well as a
  stew: "מכינים", "בישול/אפייה", "מה מבשלים או אופים היום?".

### Names

| Thing | Hebrew | Not |
|---|---|---|
| The full-screen, step-by-step screen (cooking mode in code) | מצב שף | מצב בישול |
| Its button on the recipe page | מתחילים להכין | מתחילים לבשל |
| Cook time on a recipe | בישול/אפייה | בישול |
| An "I made this" post | הכנה (count: "# הכנות") | בישול |

### Times

Never show more than 59 minutes as minutes. From 60 on, show hours and minutes:
"45 דק׳", "שעה", "שעה ו-30 דק׳", "2 ש׳", "2 ש׳ 15 דק׳". This holds on cards, the recipe
header, filters and the cooking screen (`formatMinutes` in `apps/web/src/lib/format.ts`).
Timer countdowns keep their clock form (1:05:30).

The time filter ("עד X דק׳") counts hands-on time only: the prep time, not waiting, rising,
chilling or time in the oven.
