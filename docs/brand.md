# BFilm brand guide

Rules for text, colour and buttons. In code: `HomeLook` (`lib/core/theme/home_look.dart`),
`AppPalette.calmDark` / `calmLight`, and `CalmPill` / `CalmTabs`
(`lib/features/home/views/widgets/calm/calm_controls.dart`).

**The idea:** the interface is quiet, so posters and feelings bring the colour.

## Font

- **IBM Plex Sans** for everything: titles, reading, buttons.
- **IBM Plex Sans Arabic** for Arabic. Japanese and Korean use the browser's fallback font.
- The BFilm wordmark is a drawing. Never type it in a font.

## Sizes

| Size | Use |
|---|---|
| 32 | The one big title: film name, Our Story, sign in |
| 24 | Page title, the headline of an open post |
| 20 | Post title in the feed, lead paragraph |
| 17 | Section title, and text people read (posts, story of a film) |
| 15 | Buttons, tabs, names, menus, replies |
| 13 | Time, counts, small details |
| 12 | Tags and badges only |

These are the sizes as written in code. In windows with the side bar everything is drawn a tenth
smaller, never under 12 (`WideTextScaler`): 29, 22, 18, 15, 13.5, 12, 12.

Nothing between these sizes. On phones, 32 becomes 24 and 24 becomes 20.
Exceptions: emoji, letters inside avatars, the wordmark, prices and share pictures.

## Weights

| Weight | Use |
|---|---|
| Regular 400 | Everything you read |
| Medium 500 | Names, tabs, menus, buttons, tags (15 and smaller) |
| SemiBold 600 | Titles (17 and larger) |

A title being typed is Regular 24: it stands out by size, not weight.

Never Bold 700 or heavier. To make something stand out, change its colour or size first.
A selected item changes colour or fill, not weight.

## Spacing of lines

Reading text 1.5, titles 1.25 to 1.3. Lines of reading text stay under about 75 letters.
No capitals-only labels, no extra letter spacing.

## Colours

| Role | Dark | Light | Contrast on page (dark / light) |
|---|---|---|---|
| Page | `#000000` | `#FBFAF7` | |
| Quiet fill | `#1C1C1A` | `#F1EFEA` | |
| Title | `#E8E6E1` | `#1F1E1B` | 16.8 / 16.0 |
| Reading | `#C9C6BF` | `#3D3B37` | 12.3 / 10.7 |
| Detail | `#A09D96` | `#6A675F` | 7.8 / 5.4 |
| Sage, the one accent | `#A9C6B1` | `#41604B` | 11.4 / 6.7 |

- Text contrast is never under 4.5.
- Sage means active, linked or main action. It is not decoration.
- Yellow belongs to chosen feelings, red to the heart. Nothing else uses them.

## Buttons

Always fully round, 44 high, text 15 Medium, one line, sentence case for new ones.

| Kind | Look | Use |
|---|---|---|
| Main | Title colour, page-coloured text | Post, Follow |
| Accent | Sage | The step that matters on this page, or a choice that is on |
| Quiet | Quiet fill | Like, share, save |
| Outline | Thin line | Filter |
| Text | No fill | Reply, Show replies |

One main or accent button in a group. Names say what happens: "Write a reply", not "Submit".

## Corners

Buttons and search: fully round. Posters: 8 to 12. Cards and panels: 16. Tags: 6 to 8.
Older screens still mix other values; use these when you touch them.
