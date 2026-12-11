# Interaction feedback

How CrispAI answers the user: touch, sound, motion and text. The goal is a calm app that always
confirms what happened, never startles, and works for people who cook with wet hands, glasses
off, or a hearing or vision difficulty.

## Principles

1. **Every action gets an answer within 100 ms.** A pressed state, a check, a count that changes.
   Network work never blocks that first answer (optimistic UI, rolled back with a message on
   failure).
2. **One channel is never the only channel.** A vibration always has a visual twin; a colour
   change always has an icon or text change; a sound always has a banner.
3. **Quiet by default, louder when it matters.** Light feedback for routine taps, strong feedback
   only for things that need attention (a timer ending, an error that lost work).
4. **Respect the system.** Follow "reduce motion", system haptic settings, silent mode and the
   ringer volume. An in-app switch (Settings → feedback) can turn haptics and sounds off.
5. **Elder-friendly.** Large targets (48 dp, 64 dp in cooking mode), slow and short motion,
   messages in plain words that stay on screen long enough to read (at least 6 s, or until
   dismissed for errors).

## Levels

| Level         | Haptic (mobile)                 | Sound                              | Visual                                                 | Used for                                                          |
| ------------- | ------------------------------- | ---------------------------------- | ------------------------------------------------------ | ----------------------------------------------------------------- |
| **Tick**      | `selectionClick`                | none                               | pressed state, 120 ms                                  | Chips, checkboxes, steppers, tabs, swipe between steps            |
| **Confirm**   | `lightImpact`                   | none                               | icon fills, count animates, small toast                | Like, save, follow, rating, comment posted, copied link           |
| **Success**   | `mediumImpact`                  | soft chime (optional)              | check animation, toast                                 | Recipe published, "I cooked this" posted, all ingredients checked |
| **Attention** | `heavyImpact` × 3, 400 ms apart | timer alarm, repeats until stopped | full-width banner, pulsing timer chip                  | Timer finished                                                    |
| **Warning**   | `mediumImpact`                  | none                               | inline message next to the control                     | Validation problems, "screen may sleep"                           |
| **Error**     | `vibrate` pattern (200 ms)      | none                               | banner that stays until dismissed, with a retry button | Save failed, offline, conflict                                    |

Web: `navigator.vibrate` on Android browsers for Confirm, Success, Attention and Error (see
[motion.md](motion.md#haptics)). Every level has the visual form on every platform.

## By screen

**Recipe page**

- Ingredient checkbox: Tick; text gets a line through and fades to the secondary colour.
- Servings stepper: Tick per step; quantities cross-fade (150 ms), no layout jump.
- Like / save: Confirm; heart or bookmark fills with a 180 ms scale (0.9 → 1.0), count rolls.
- Add to shopping list: Confirm; the button pops and shows a tick, and a toast "נוסף לרשימת
  הקניות" offers "לרשימת הקניות".
- Timer chip: Tick on start; the chip turns into a live countdown.

**Cooking mode**

- Swipe or tap to next step: Tick; content slides 24 px and fades (200 ms; instant with reduce
  motion).
- Last step done: Success; "בתיאבון" screen.
- Timer ends: Attention, even when the app is in the background (scheduled local notification
  with sound). The banner offers "עצירה" and "+1 דק׳". Alarm stops after 60 s if untouched, and the
  chip keeps blinking slowly.
- Screen kept awake: a small, quiet icon in the top bar; if the wake lock fails, a Warning banner
  once ("המסך עלול לכבות").

**Editor**

- Autosave: no haptic; status text "נשמר" / "שומר…" in the bar. Failure: Error banner, the draft
  is kept locally.
- Publish: Success, then the recipe page opens.
- Timers detected while typing: a chip appears with a 150 ms fade; no haptic.

**Lists and navigation**

- Pull to refresh: Tick when the threshold is crossed.
- Load more: skeleton cards, never a spinner over content.
- Tab change: Tick.

## Motion

Tokens and patterns are in [motion.md](motion.md). In short: 150–200 ms, easing out, a small
overshoot only to confirm a tap that did something; with "reduce motion", no movement, only colour
and icon changes; nothing moves on its own except timers, progress and the loading animation.

## Sound

- Only two sounds: the timer alarm (warm, low, repeating) and an optional soft chime for Success.
- Volume follows the system; muted in silent mode except the timer alarm, which uses the alarm
  channel on Android and a critical-style local notification sound on iOS.

## Implementation

- **Flutter:** one `Feedback` service (`tick()`, `confirm()`, `success()`, `attention()`,
  `warning()`, `error()`) wrapping `HapticFeedback`, `SystemSound` and the in-app setting;
  widgets call the service, never `HapticFeedback` directly. Timer alarms use
  `flutter_local_notifications` scheduled at `started_at + duration`.
- **Web:** `lib/feedback.ts` with the same names; visual-only on desktop, `navigator.vibrate` for
  Attention and Error on Android. Toasts in one `aria-live="polite"` region; errors in
  `role="alert"`.
- **Tests:** unit tests assert that each action calls the right level; widget tests check the
  visual twin exists (for example, a toast after `confirm()`).
