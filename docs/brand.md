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
Explore, side column included, is 9 % larger than that (`LargerTextScaler`).

Nothing between these sizes. On phones, 32 becomes 24 and 24 becomes 20.
Exceptions: emoji, letters inside avatars, the wordmark, prices and share pictures.

## Posts

Takes, topics and lists in the feed have sizes of their own (`PostLook`), drawn as written
(`PostTextSize`): the two rules above do not change them.

| Part | Size | Weight | Dark colour |
|---|---|---|---|
| Name of the author | 13 | 500 | `#D0D0D0` |
| Time, number of films | 13 | 400 | `#8A8A8A` |
| Film over a topic | 13 | 500 | `#8A8A8A` |
| Title: film of a take, topic, list | 17, line 1.35 | 500 | `#EDEDED` |
| Review | 16, line 1.6 | 400 | `#E4E4E4` |
| Text of a topic | 16, line 1.6 | 400 | `#B8B8B8` |

Poster 120 x 180, corners 8, 20 from the words: on the left in a take, on the right in a topic. Buttons 44 high. 24 above, 28 below,
a `#222222` line between posts. A take shows no title of its own.

## Titles people write

On their own pages, the name of a list, a topic, or the film in a take is 400, never bold: `HomeLook.title`, one or two
sizes above the words under it and in the brightest ink. 600 is for the names of pages and sections.
A button beside a title is `CalmPill(small: true)` in wide windows, 32 high.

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

## Page headers and icons

Code: `PageBar`, `PageBack`, `PageMenu` and `SubpageAppBar` in
`lib/features/home/views/widgets/calm/page_bar.dart`. Do not build a header by hand.

- **Back is always the arrow ←**, 22, title colour. The icon stands exactly over the start of the text below it.
- **‹ ›** only move a row of films or open something. They never mean back.
- **More is always ⋮**, 22, in line with the page's right edge.
- **×** closes what lies over a page: a form, a sheet, a photo.
- Over a picture (profile cover, film wall) back stands in a dark circle.
- Pages in the side bar (Explore, Notifications, Inbox, Collections, Challenges) have no back in wide windows.
- Order: back and ⋮ in the first row, 16 from the top; the title 12 under it.
- Title 32 for the name of a thing (a film, list, person, saga, story); 24 for the name of a page
  (Notifications, Collections, a browse page).
- An empty part of a page says so in 15, detail colour, from the start edge. An empty whole page says it in the middle.
- A person without a photo is their first letter in a circle; `AvatarFrame` picks a dark or light letter for the ground.
- Tabs are words with a sage line under the open one, `CalmTabs`; no line under the whole row.
  Rows that stand on their own, such as Explore's two, are the same size. A row that chooses inside a tab of another
  row (Saved on a profile) is `CalmTabsTone.quiet` (13, the open one on a quiet fill, no line).
  Tabs of another sort in one row (Joined, Completed) stand after a short line, with an icon.
- What a row covers (This Week) is a `PostTag`, never words that look like a tab.
- Each part of a form ends with a thin line, close under it (8) and further from the next part (14); no boxes.
- A free place in a list's row of covers is a shade off the page (`#141413`), with a thin edge.
- Past 7 days a post says its date, "Dec 19", with the year when it is another.
- Icons come from Bootstrap Icons, through `AppIcons` for the common actions.

## Corners

Buttons and search: fully round. Posters: 8 to 12. Cards and panels: 16. Tags: 6 to 8.
Older screens still mix other values; use these when you touch them.
