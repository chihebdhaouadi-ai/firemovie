# UI/UX audit (ui-ux-pro-max rules)

Date: 2026-12-15. Stack: Flutter (`pubspec.yaml`). Product: social film app (entertainment).
Rules: the `ui-ux-pro-max` skill's priority table, `references/pro-rules.md` pre-delivery
checklist, and its `--domain ux` / `--stack flutter` searches.

How it was checked: a static scan of `lib/features`, `lib/core` and `lib/account`
(228 Dart files), WCAG contrast maths on `AppPalette`, a semantics probe test, and the
simulator (iPhone 16e). Screens changed by the fixes below were **not** re-checked in the
simulator; widget tests cover the shared controls.

## Fixed

| Priority | Rule | Finding | Fix |
|---|---|---|---|
| 1 Accessibility (critical) | Icon controls need an accessible name **and** action | 29 controls (28 widgets plus the nav-bar tab) wrapped their tap area in `ExcludeSemantics` / `excludeSemantics: true`, which also removes the tap action. The node is announced as a button but exposes no tap action (TalkBack, Switch Control and Voice Control rely on it; VoiceOver may fall back to a simulated touch). Includes every bottom-nav tab, story rings, the Explore action row, hearts, list cards, browse tiles, reaction picker and inbox rail. | The `Semantics` now carries the same `onTap`. Regression test: `test/core/widgets/a11y_tap_actions_test.dart`. |
| 1 Accessibility | Controls announce role and state | `GameButton` was not a button and had no disabled state; a disabled one still exposed a tap. Podium entries, chat reply quotes, chat photos, GIF tiles, frame tiles and the replies toggle had no button role. | `Semantics(button, enabled / selected / expanded)`; chat photos are labelled "Photo". |
| 1 Accessibility | Control boundaries ≥ 3:1 | Light `outline` (text-field and search borders) was 2.64:1 on the page, 2.17:1 on raised surfaces. | `0xFF9A9385` → `0xFF807969`: 3.74 / 3.41 / 3.08:1. Dark palette unchanged. |
| 2 Touch | Targets ≥ 44 pt | `GameButton` 42 pt tall; inbox rail pill 38 pt; replies toggle about 28 pt. | 44 pt minimum height; 48 pt rail cell; 44 pt toggle. |
| 6 Typography | No text below 11–12 pt | Shelf and upcoming poster titles were 8 pt; chips and badges 10–10.5 pt. | Poster titles 11 pt (shelf row 106 → 116 pt); chips and badges 11 pt. |
| 7 Animation | Respect reduced motion | The angel-bird flight (700 ms) and `GameButton` press ignored the OS setting. | Both use `motionDuration`. |

## Passed

- Text contrast: primary and muted text are 4.8–17:1 in both themes (`luxeMuted` light
  4.79:1 on the raised surface is the lowest).
- Icon buttons: all 34 `IconButton`s have tooltips.
- Dark mode: `darkTheme` and a persisted light/dark/system choice exist.
- No text-scaling clamps (`TextScaler.noScaling`, `withClampedTextScaling`) anywhere.
- Lists use builders; the story timer pauses on long press.

## Not fixed (needs a decision or a bigger change)

1. **Hardcoded colours.** 256 `Color(0x…)` and 97 `Colors.*` literals outside
   `lib/core/theme` (most in the game kit, challenge theme, emoji panel, reaction labels,
   sign-in prompt). The rule is semantic theme tokens. This is a refactor of its own.
2. **Dark `reactionCount` (`0xFF2F6FD6`) is 3.98:1 on the page.** Fine today because it is
   only a poll bar fill and outline; it would fail if used for text. The dark palette is
   marked "must not change", so it is left as is.
3. **Light `star` (`0xFF9A6D00`) is 3.98:1.** Only used for non-text marks today; same caveat.
4. **Hairlines are about 1.2:1 in both themes.** Fine as decoration; do not use them as the
   only boundary of a control.
5. **"See more" links in trending and summary cards are small**, but each sits inside a card
   that opens the same page, so the card is the real target.
6. **Not verified:** largest Dynamic Type size, 375 pt width, landscape and tablet, and a
   VoiceOver pass on device.
