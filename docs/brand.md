# BFilm brand guide

Rules for text, colour and buttons. In code: `HomeLook` (`lib/core/theme/home_look.dart`),
`AppPalette.calmDark` / `calmLight`, and `CalmPill` / `CalmTabs`
(`lib/features/home/views/widgets/calm/calm_controls.dart`).

**The idea:** the interface is quiet, so posters and feelings bring the colour.

There are two looks. The **glass look** is the iPhone app's, the web app's (every width) and the
Mac app's: ask `isGlassLook`. The **Android** app keeps the older one. Where a rule below names both,
the glass look comes first. Phones of the glass look ask `isGlassPhone` (under 640 wide), its larger
pages `isGlassRoomy`.

## The glass look

- **A film's own colours lead.** The pages of a film, a post, a list, a collection and a person open
  over the colours of their picture (`PageArt`, through `UnderTopBar(art:)`), which run on behind the
  side panel and the top bar and thin out into the page. Words on them are at
  least `HomeLook.body`, never `muted`, and the brightest posters are dimmed. A profile has its cover there, sharp
  (`ProfileBackdrop`). Pages without a picture have a light of the accent (`AccentLight`) or nothing.
- **The frame floats.** The side panel is a rounded, see-through panel 16 from the window's edges
  (28 round); one ground slides under its rows to the open one. The top bar has no ground: search is a
  glass capsule in the middle, and what scrolls up fades out behind it (`TopVeil`). On phones the tab
  bar floats the same way.
- **Everything lies on something.** Posts, takes, replies, facts and lists are cards; rows that belong
  together share one ground (`IosGroup`). No lines between cards.
- **Large names.** 52 to 60 for the film, person, list, collection or profile a wide page is about, 36
  for the name of a page, 23 over a section, 18 on a card. On phones 28 to 30, 19 and 16.
- **Rows go sideways** and thin out where they go on; a mouse brings up round glass buttons at their
  ends (`RowEnds`). The first films of a list or a collection are held like cards (`PosterFan`).
- **Things move like on the system**, and stand still for those who asked for less motion
  (`motionEnabled`): a poster under the mouse comes closer, leans towards it and catches light
  (`GlassLift`), pages rise into place, sheets grow a little, and a poster grows into its film's page.
- **No underlines on hover.** What can be opened lifts, lights up or turns to the accent.
- **Waiting and failing look like the rest.** A page on its way has the shape it will have
  (`ShimmerLoading`, one `LoadingShape` for each kind of page), so nothing jumps when it arrives. A
  page with nothing to show, or that could not be read, has the bee, a line and a button
  (`CalmEmpty`); a part of a page has a line with the button beside it (`RetryNote`).
- **Feelings are a honeycomb** (`FeelingComb`), because the bee lives here. A cell each, always in the
  same place: 3 beside each other on phones, 4 in the film's column, 6 from 620 of room. Faces are the
  largest thing in it, names come second, numbers last. How full a cell is says how many people had
  the feeling; full and bright means it is the viewer's. Nothing else in the app is a hexagon.
- **Messages are small and say what they are.** After an action, one glass capsule as wide as its
  words (`AppToasts`): sage with a check for done, quiet for removed or good to know, soft red for
  failed. A film's has its poster (`collectionActionSnackBar`). Undo empties while there is time left.
  A new message takes the place of the last.
- **No dead ends.** An empty place offers the way on: finding friends, films to tap, another try.

## Writing in the glass look

Posts, takes, comments and replies are written in the same few parts
(`composer_parts.dart`, `glass_alert.dart`, `glass_menu.dart`, `reply_bar.dart`, `comment_tile.dart`).

- **A form looks like what it becomes.** The words on the left, the cover on the right, and the
  colours of the film behind them as soon as one is chosen (`TopicForm`, `TakeForm`). Choosing it is a
  wall of covers, one's own watched films first (`SubjectPicker`), not a list of names.
- **No lines and no boxes round words.** What belongs together lies on a ground of its own
  (`FormGround`, corners 16 to 20). A round × at the start leaves (`FormBar`), tools are round buttons
  (`FormButton`), Spoilers is a capsule that turns sage (`SpoilersChip`), and there is one ink button.
- **Post is never dead.** It is quieter while something is missing, and pressed it goes there, shakes
  it and says what it needs. Only a text that is too long switches it off.
- **The cursor stays.** Buttons of a form belong to its field (`TextFieldTapRegion`): another kind, a
  feeling or a friend's name does not close the keyboard.
- **One comment everywhere** (`CommentTile`): face 36 (28 for an answer), name 15 Medium, time 13,
  words 16 in the title colour, then heart, Reply and Translate in one quiet row. Edit, Delete and
  Copy are in its menu. Each first comment and its answers share a card.
- **Menus come from what they belong to** (`showGlassMenu`). On phones and tablets a comment that is
  held comes forward while the page behind goes out of focus, its choices under it; with a mouse a
  small menu opens at the pointer. What cannot be taken back is red, last, and apart.
- **Words change where they stand.** A comment turns into a field with × and ✓ in its own place, one at
  a time; × puts the old words back at once, with Undo. Takes and posts open in a window, for their
  title, feelings and film.
- **Deleting asks once, and shows what goes** (`askFirst` with an `AlertQuote`): the words, the cover,
  and whether replies go with them. So does leaving a form with something in it. Nothing else asks.
- **A reply is written in one capsule** (`ReplyBar`) that floats over the page: who and what is
  answered, friends to name, a photo and the reason it failed all stand inside it. Its send button
  comes up once there is something to send. Enter sends where there is a keyboard, and starts a line on
  phones.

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

Poster 120 x 180, corners 12, 20 from the words: on the left in a take, on the right in a topic. Buttons 44 high (36 on phones). In the glass look
every post is a card (`PostGround`): corners 28, 22 above and below, 16 between two; on phones 24, 16 and 12. Android keeps 24 above, 28 below and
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
- Yellow is honey (`Honey`): bright for the viewer's own, darker for what other people left, never
  flat. Words on it are `Honey.ink`.

## Buttons

Always fully round, 44 high, text 15 Medium, one line, sentence case for new ones.

| Kind | Look | Use |
|---|---|---|
| Main | Title colour, page-coloured text | Post, Follow |
| Accent | Sage | The step that matters on this page, or a choice that is on |
| Quiet | Quiet fill | Like, share, save |
| Outline | Thin line | Android's Filter; the glass look uses Quiet |
| Text | No fill | Reply, Show replies |

One main or accent button in a group. Names say what happens: "Write a reply", not "Submit".

## Page headers and icons

Code: `PageBar`, `PageBack`, `PageMenu` and `SubpageAppBar` in
`lib/features/home/views/widgets/calm/page_bar.dart`. Do not build a header by hand.

- **Back is always the same button**: a chevron in a round quiet button of 44, whose edge stands on the page's. On Android the arrow ←, 22, whose icon stands exactly over the start of the text below it.
- **‹ ›** only move a row of films or open something. They never mean back.
- **More is always ···** in the same round button at the other end; ⋮ on Android.
- **×** closes what lies over a page: a form, a sheet, a photo.
- Over a picture (profile cover, film wall) back stands in a dark circle.
- Pages in the side bar (Explore, Notifications, Inbox, Collections, Challenges) have no back in wide windows.
- Order: back and more in the first row, 16 from the top; the title 18 under it. A page that is a title and what it lists is a `TitledPage`.
- Titles of the glass look are under "Large names". Android: 32 for the name of a thing (a film, list, person, saga, story), 24 for the
  name of a page (Notifications, Collections, a browse page).
- An empty part of a page says so in 15, detail colour, from the start edge. An empty whole page says it in the middle.
- A person without a photo is their first letter in a circle; `AvatarFrame` picks a dark or light letter for the ground.
- Tabs are capsules, the open one filled with ink (`CalmTabs`, `IosChips` on phones); on Android words with a sage line under the open one.
  An order or a view of the same things is one capsule with a sliding thumb (`GlassSegments`).
  Rows that stand on their own, such as Explore's two, are the same size. A row that chooses inside a tab of another
  row (Saved on a profile) is `CalmTabsTone.quiet` (13, the open one on a quiet fill, no line).
  Tabs of another sort in one row (Joined, Completed) stand after a short line, with an icon.
- What a row covers (This Week) is a `PostTag`, never words that look like a tab.
- On Android each part of a form ends with a thin line, close under it (8) and further from the next part (14); no boxes. The glass look has grounds instead ("Writing in the glass look").
- A free place in a list's row of covers is a shade off the page (`#141413`), with a thin edge.
- Past 7 days a post says its date, "Dec 19", with the year when it is another.
- Icons come from Bootstrap Icons, through `AppIcons` for the common actions.

## Corners

| Part | Glass look | Android |
|---|---|---|
| Buttons, tabs, search | Fully round | Fully round |
| Posters | 12 in posts, 14 in rows, 20 on a film's page | 8 to 12 |
| Cards | 28 for posts, 24 for the rest | 16 |
| Side panel, inbox panels | 28 | |
| Sheets over a page, menus | 30, 20 | 24, 16 |
| Tags | 6 to 8 | 6 to 8 |

Older screens still mix other values; use these when you touch them.
