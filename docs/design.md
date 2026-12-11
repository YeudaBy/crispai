# Design system v2: "cookbook"

Launch track L1 in [PLAN.md](../PLAN.md). The look of a well-made printed cookbook, not an app
template: paper, ink and one warm accent, an editorial serif for display, generous white space,
and hairline rules instead of cards, borders and shadows.

The visual reference is the design canvas (home, recipe, cooking mode and foundations boards):
<https://claude.ai/artifact/VoJQMwaMtNDWZCWohDVAd2>. The code is the source of truth:
`apps/web/src/app/globals.css` for tokens, `apps/web/src/app/layout.tsx` for fonts.

## Colour

Components use semantic tokens only (`bg-bg`, `text-ink-muted`, `border-line`…).

| Token         | Light             | Dark            | Use                                  |
| ------------- | ----------------- | --------------- | ------------------------------------ |
| `bg`          | `#F6F1E7` paper   | `#15130F` night | page                                 |
| `surface`     | `#FFFDF8`         | `#1E1B16`       | fields, sheets, menus                |
| `surface-2`   | `#EFE7D8`         | `#27231C`       | wells, image placeholders            |
| `ink`         | `#1F1B16`         | `#F2EBDD`       | text                                 |
| `ink-soft`    | `#4A4238`         | `#D8CFBD`       | long body text                       |
| `ink-muted`   | `#6A6157`         | `#B3A893`       | meta, captions                       |
| `line`        | `#E2D8C6`         | `#3A342B`       | hairline rules (decorative)          |
| `line-strong` | `#8C8070`         | `#766C5B`       | field and control borders (≥ 3:1)    |
| `accent`      | `#B5381F` paprika | `#E8704F` ember | links, primary buttons, step numbers |
| `fresh`       | `#4E5B31` olive   | `#A9B97A`       | success, "cooked", diet tags         |
| `danger`      | `#A11B2B`         | `#FF8A80`       | destructive actions, errors          |

Contrast promises are enforced by `apps/web/src/app/tokens.test.ts`. Cooking mode keeps its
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
  panels. `rounded-full` only for chips, timers and avatars.
- Buttons and fields are 44 px tall (48 dp on Android), with medium weight text.
- No browser-default form controls. Text fields, text areas and selects use the `field` utility
  (hairline `line-strong` border, `surface` fill, focus ring, red when `aria-invalid`; selects get
  a chevron at the line's end). Checkboxes and radios are drawn in the base layer and fill with
  the accent when chosen; the file picker's button matches the secondary buttons. All of it lives
  in `apps/web/src/app/globals.css`, with no extra library.
- No shadows, except a single soft one on floating layers (menus, the floating nav, sheets).
- Separate content with space and 1 px `line` rules, not boxes.

## Logo

A chef's hat drawn as one brick-red line (`accent`), a spoon inside it and an olive leaf
(`fresh`) at its corner, on paper (`bg`). Flat: no gradients or shadows. Every file comes from
`docs/brand/build_logo.py`, so the web icon, the Android launcher icons and the Play Store
icon always match:

- Web: `apps/web/src/app/icon.svg` (tab, PWA) and `apple-icon.png`.
- Android: an adaptive icon (`drawable/ic_launcher_foreground.xml` on the paper colour, kept
  inside the 66 dp safe circle), a one-colour `drawable/ic_launcher_monochrome.xml` for
  Android 13+ themed icons (the leaf's paper halo becomes a real gap there), plus legacy
  `mipmap-*/ic_launcher.png`.
- Play Store: `docs/brand/play-icon-512.png`.

## Motion

Short (150–200 ms) colour and opacity transitions only. Nothing changes shape on hover or press.
Everything stops under `prefers-reduced-motion`.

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
