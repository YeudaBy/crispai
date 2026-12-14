# Motion

How things move in Crispi, on the web and in the Android app. It sits next to
[interaction-feedback.md](interaction-feedback.md), which says _which_ feedback each action gets;
this file says _how it moves_. The aim is an app that feels alive and pleasant to use without
being busy: movement confirms what you did, it never decorates.

## Rules

1. **Short.** Most movement takes 150–200 ms. Nothing over 320 ms except the loading animation.
2. **Eases out.** Things arrive fast and settle. A small overshoot ("spring") is kept for one
   thing only: confirming a tap that did something (added, saved, liked).
3. **Only for a reason.** Movement answers an action or shows a change of state. Nothing moves
   by itself except timers, progress and the loading animation.
4. **Never the only signal.** Every animated change also changes colour, an icon or text, so it
   still reads with reduced motion, and a vibration always has a visual twin.
5. **Reduced motion means none.** With the system setting on, animations and transitions are
   turned off (web: one global rule in `globals.css`; Android: `MediaQuery.disableAnimations` /
   the animator duration scale). Colour and icon changes stay.

## Tokens

| Token       | Web                             | Value                               | Use                                                          |
| ----------- | ------------------------------- | ----------------------------------- | ------------------------------------------------------------ |
| instant     | `--duration-instant`            | 100 ms                              | press states                                                 |
| fast        | `--duration-fast`               | 150 ms                              | colour, background and icon changes                          |
| base        | `--duration-base`               | 200 ms                              | fades, things appearing, sheets and popovers                 |
| slow        | `--duration-slow`               | 320 ms                              | the "pop" after a tap, a page-level change                   |
| ease-out    | `ease-out` (`--ease-out`)       | `cubic-bezier(0.22, 1, 0.36, 1)`    | almost everything                                            |
| ease-in-out | `ease-in-out` (`--ease-in-out`) | `cubic-bezier(0.65, 0, 0.35, 1)`    | things that move across and stop, like a slide between steps |
| spring      | `--ease-spring`                 | `cubic-bezier(0.34, 1.56, 0.64, 1)` | the pop only                                                 |

Tailwind: `duration-(--duration-fast) ease-out`, and the animations `animate-pop`,
`animate-fade-in` and `animate-rise-in`. Flutter: the same values as `Duration` and `Cubic`
constants in the theme.

## Patterns

| Pattern             | What happens                                                                                                                                                                  | Web                                                             | Status                        |
| ------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------- | ----------------------------- |
| Press               | The control shrinks a little while pressed (to 0.97, small icon buttons to 0.9)                                                                                               | `active:scale-[0.97] transition-transform`                      | shopping buttons; rolling out |
| Done pop            | After a tap that did something, the control scales to 1.16 and back (320 ms, spring), fills with the primary colour and its icon turns into a tick for 1.6 s; light vibration | `data-added:animate-pop` and the `useAddToShoppingList` pattern | add to shopping list          |
| Toast               | Success and error messages slide in at the bottom; a success can carry an action ("to the list")                                                                              | sonner via `toast.success` / `toast.error`                      | everywhere                    |
| Rise in             | A new row fades in and rises 6 px (200 ms)                                                                                                                                    | `animate-rise-in`                                               | new shopping-list rows        |
| Strike              | A ticked item fades to the muted colour and gets a line through (200 ms colour change)                                                                                        | `transition-colors duration-(--duration-base)`                  | shopping list, ingredients    |
| Popover / sheet     | Fades and zooms from 95 % (popover) or slides in from the edge (sheet), 200 ms                                                                                                | shadcn `animate-in` classes                                     | in place                      |
| Skeleton to content | Placeholders pulse slowly; the content fades in over them                                                                                                                     | `animate-pulse`, `animate-fade-in`                              | rolling out                   |

## Haptics

Web: `haptic()` in `apps/web/src/lib/haptics.ts`. It vibrates on phones that support it (Android
browsers) and does nothing elsewhere. Only meaningful actions vibrate, never every tap.

| `haptic()` | Pattern       | Flutter                                         | Use                                      |
| ---------- | ------------- | ----------------------------------------------- | ---------------------------------------- |
| `tick`     | 12 ms         | `HapticFeedback.selectionClick` / `lightImpact` | added to the list, ticked an item off    |
| `success`  | 10, 40, 14 ms | `mediumImpact`                                  | saved, published, "I cooked this" posted |
| `error`    | 30, 50, 30 ms | `vibrate`                                       | an action failed                         |

## Loading

Lists keep their skeletons. A whole page, or a wait longer than a moment, shows the loading
animation (`components/steam-loader.tsx`, `app/(site)/loading.tsx` for page changes):

- Three thin lines of steam (1.4 px at 64 px, accent colour) rise and fade in a loop, 2.4 s each,
  starting 0.8 s apart.
- Under them a dish, drawn in thin lines in the muted text colour, changes every 1.6 s with a
  0.3 s cross-fade: a pot, a loaf, a cookie, a slice of cake, a pan. Cooking and baking both.
- Sizes: 40, 64 and 96 px. It has `role="status"` and says "רגע, זה על האש…" to screen readers,
  or a label that names what is loading; the large size shows the label under it.
- Reduced motion: a still pot under still steam.
- Android: the same drawing as vector paths, the same timings, `Semantics(liveRegion: true)`.

## Recipe actions

The row under a recipe's title has one labelled action, and the rest is quiet or in a menu. The
page's one filled button is "Start cooking" further down, so this row stays outlined.

| Who    | Row, from the start edge                                                                                     | Menu (⋯, at the end edge)                                                                        |
| ------ | ------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------ |
| Reader | **Save** (outlined pill with label and save count; soft fill when saved) · like (heart and count, no border) | Add to a collection · My own version (with a one-line hint) · Share · Print · _(divider)_ Report |
| Author | **Edit** (outlined pill with label) · like (heart and count) · save (bookmark and count)                     | Add to a collection · My own version · Share · Print                                             |
| Draft  | **Edit**                                                                                                     | Share · Print                                                                                    |

- Like and save pop once when they turn on, with a light vibration. Turning them off does not.
- Each menu item has an icon and a label, 44 px tall (48 dp on Android). Report is last, after a
  divider, in the danger colour.
- Errors show as a toast; a copied link shows "הקישור הועתק" as a toast.
- Android: the same items, in a `PopupMenu` on the floating round ⋮ button at the top of the
  screen, level with the floating back button (see design.md, "Floating top buttons").
