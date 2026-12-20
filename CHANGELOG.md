# Changelog

All notable changes to the FilmSage Flutter client. Format:
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), versions follow
[Semantic Versioning](https://semver.org).

## [Unreleased]

### Changed
- Challenges page redesign: grouped Continue / Start something new / Completed with a featured in-progress card, a progress ring around your photo per challenge, tap-a-poster to mark films watched (with Undo, and a "frame unlocked" notice on the last one), one clear next-step button (Start, Continue with the next film, Equip the frame), quieter filter pills and an underline search.
- Release builds now default to the Render backend (`https://firemovie-backend-mpg1.onrender.com`) instead of the retired Heroku app; Firebase Hosting serves the page and app scripts with `Cache-Control: no-cache` so a new deploy loads on the next reload.
- The create flow is one page instead of steps: type chips, every section for the type, a pinned Post button, and a live preview of the Explore card on wide windows.
- Redesigned own and public profiles around the FilmSage HTML references, with circular highlights, responsive tabs and poster grids.
- Profile Rewards tab shows only the frames you have collected; stats, badges, achievements and challenges left it (challenges have their own page).
- Sharper posters: large slots fetch IMDb posters at 700/1000/1400 px instead of the stored 380 px and decode at the size the crop needs; the Explore feed is capped at 680 pt on wide windows and collection collages at 520 pt high.
- Profiles: the photo wears the equipped frame. Your own profile drops Collections (tabs: Takes / Saved / Rewards). Other people's profiles use the same layout as yours (no cover) with Collections / Takes / Rewards, read only: no gear, no photo or bio editing, and their frames can't be equipped.
- Own profile header: the settings gear now sits 10 px after the username, the avatar no longer touches the tab bar, and the takes count reads "1 take" / "N takes".

### Added
- FilmSage Pro banner at the top of Explore's right column on wide windows (1200 pt and up): film still, PRO badge, headline, three perks and an Upgrade button. There is no Pro purchase yet, so Upgrade says it is coming soon.
- Explore composer bar: your avatar, "What's on your mind about a film?" and Take / Poll / Photo shortcuts open the composer on that type.
- Explore collections: tapping a cover dims the page and shows that film's backdrop, poster, name, year / genres / runtime / rating and a short description, then either its latest takes with "See all N takes" (opens the film at its takes) or "Be the first" with "Write a take" (opens the film with the composer); the comment button opens the same reply sheet as takes (collection beside its comments on wide windows).
- Challenges page: every watch challenge with a search field and All / In progress / Completed / Not started / Trending filters, in the side bar (840 pt and up) and the SAGE menu (600–840 pt).
- Web restores the saved sign-in session on reload and opens Home instead of
  the login page when a signed-in user visits `/login`.
- Explore interleaves the 30 newest community movie lists with takes in one
  chronological feed. Collection posts have a dedicated creator/time header,
  wide poster collage, title and byline, plus heart, comment, share and save actions.

### Changed
- Explore replies now open in an animated, responsive post-and-thread modal on
  wide screens and a full-height thread panel on smaller screens, with Top /
  Newest sorting, nested reply mentions, and reduced-motion support.
- Inbox: added All / Friends / Groups / Topics filters, a compact category row
  and a full-height desktop layout with internal chat/message scrolling, aligned
  48 px group avatars, 68 px chat rows and a flush conversation pane. Shared
  cards now have distinct sent/received surfaces, larger thumbnails and hover
  feedback; the Inbox hides the film rail.
- Find People: refreshed the search header, field, empty states and user result rows;
  username matching is highlighted and existing profile navigation is preserved.
- Find's browse menu now uses the supplied FilmSage category SVGs, switching
  between the light and dark asset sets with the active app theme.
- Take card skin backgrounds loop their Lottie scenes on web too, while
  respecting browser/device reduced-motion and keeping picker swatches still.
- Home header: story circles now fold into a stack while scrolling on
  phone-width web; wider web layouts keep the header still.
- Collection action toasts now show the film poster, collection details, Undo,
  dismiss control and timed progress; hovering or pressing pauses the timer.
- Movie-list detail: clearer title and owner intro, film-count chip, action pills,
  numbered poster tiles and a wider responsive grid; posting a comment brings the
  thread into view.
- Movie-list social actions: Follow reuses friend requests; tapping the owner or
  comment/reply authors opens their profile; threads preview the first reply with
  a View all replies action.
- Friends' list cards in the wide Home side column are clipped to their
  horizontal viewport, preventing them from painting over the feed while
  preserving sideways scrolling.
- Web / wide Home (signed in): a banner for the film most friends took lately
  (their quote, faces and fanned posters, "See their takes"), For you / Friends /
  Trending tabs over a two-column grid of take cards, and a side column with
  trending topics, friends' lists and latest articles. The app's right rail steps
  aside on this page. Phones and guests keep the previous layout.
- Wide Home: the For you / Friends / Trending switch sticks to the top of the
  page once you scroll past it; switching tabs while it is stuck starts the new
  list at the top.
- Authors wear their equipped profile frame wherever their take shows: Explore
  posts and reply previews, take cards on Home and the profile, and the topic and
  review pages (which drop their plain accent ring).
- Explore: an author's photo or name (on a post or a reply preview) opens their
  profile, or yours for your own posts.
- Web and wide windows: the app fills the browser instead of sitting in a phone
  frame. From 840 pt a side navigation (Instagram-style) replaces the bottom bar:
  icons only up to 1200 pt, with names above. Home's header keeps just its tabs
  there, and Explore gets a right rail (popular this week, upcoming) from 1200 pt.
- Sign-in on wide windows, after Instagram's web login: film photos across the
  window change every 7 s (slow push-in, light blur, dark wash, pause button;
  still with the system's reduce-motion setting), a large headline on the left
  and the sign-in / sign-up forms in a card on the right. Phones are unchanged.
- Sign-in and sign-up: the FILMSAGE wordmark replaces the FilmWise logo, titles
  and subtitles use the app's own heading styles, and "Sign up" / "Sign in" switch
  pages again on the web (they did nothing with animations off).
- Wide windows: pages (film, profile, notifications, search, chats) open in the
  middle column, keeping the side nav and right rail; the right rail shows beside
  every page; Home is just the You page (no You / Inbox / Collections bar) and
  Explore's feed takes 65% of its column, centred, with posters capped at 300 pt.
  The browser tab is titled "FilmSage".
- Profile: a cover across the top (your avatar, blurred; a warm gradient without
  one) with a wave edge the avatar sits on; name and "followers · following"
  beside it, bio below. The bar floats on the cover and turns solid once it
  scrolls away. The level and XP bar are gone.
- Profile: a compact five-metric row now shows takes, reactions, comments,
  followers and following; your profile separates collections, authored takes
  and rewards into tabs.
- Profile: change your cover with "Edit cover" (uses the backend's existing
  `cover` field) and your avatar by tapping it or its camera button; both show a
  spinner while uploading.
- Profile cover photos are always softened: a light blur over the photo and a
  stronger one behind the top bar, so back and settings stay readable.
- Profile top bar: search and notifications removed (they live in the Inbox and on
  Home); back and settings are plain 24 pt icons with no tile behind them.
- Explore posts use a thread layout: avatar rail, rounded poster in the text column,
  film pill and "See more".
- Accessibility pass against the ui-ux-pro-max rules (see `docs/ux-audit.md`): 29
  controls now expose their tap action to screen readers (nav tabs, story rings,
  hearts, list cards, browse tiles and more); `GameButton` is a real button with a
  disabled state and a 44 pt minimum; light-mode control borders reach 3:1; poster
  titles and small chips are 11 pt instead of 8–10.5 pt; the angel bird and button
  presses honour reduced motion.

### Added
- List page: comments look and work like a topic's, with replies, photos, the
  writer badge and the same comment box at the bottom; the heart works on your
  own list too.
- Topic page: Share, Edit, Delete, Save and Report moved into one ⋯ options menu.
- Notifications redesigned: All / Takes / Mentions / Requests tabs with unread
  counts, Friend requests / New / Earlier sections, a badge for each kind, how
  long ago, unread dots, Mark all read, and Accept ("You're now friends") or
  Decline with Undo. Opening the screen no longer marks everything read.
- Inbox: chat with friends one-to-one, in groups and in private topics, with a
  group rail, search, unread filter and a chat screen (polling, no push yet).
- Friends' stories on Home: each friend's recent takes and comments as story circles,
  with a full-screen viewer; the row folds into a small stack as you scroll.
- Project documentation: README, AGENTS.md, CONTRIBUTING.md, `docs/` (architecture,
  features, screens, testing, tech debt).
- GitHub issue and pull request templates; CI runs analyze and tests on pushes and PRs.
- Debate flow (client only), angel bird helper, create topic screen, review and topic
  detail screens, comment threads, take translation, avatar frames, Lottie badges.
- Latest articles and upcoming films sections on Home; guest browsing.
- Search page browse menu (before typing): top 100 takes, most popular films, browse by
  year, streaming service, genre, country and language, takes by kind, and placeholder FilmSage info pages.
- Bundled fonts (Space Grotesk, Inter, Space Mono, Pangram Sans, Bebas Neue).
- Film page: real Watched / Watchlist, Suggest to a friend, up to 3 feelings with live
  audience counts, sharing a take, real takes and friends' activity (demo content removed).
- Film detail: working Cast & crew tab, Where to watch grouped by Stream / Rent / Buy with
  logos and prices, and a play button that opens the trailer.

### Changed
- List cards (My lists, Friends' lists, Saved lists): rounded surfaces with a
  tiled poster collage, title and owner / film-count metadata, heart and comments
  in the footer, and a floating save button with its count. The heart and save
  work from the card; on your own list the save count shows but cannot be tapped.
  Needs the backend's new `saves`.
- Explore redesign: the card carousel is now a flat, full-width feed with hairline
  dividers and no card shadows; the top bar is plain (back arrow top left, + top
  right, no circles), filter chips unchanged. Takes show the
  full-bleed poster with the film title and reaction badge first, then the author,
  text, actions and first reply; every post says its kind and age ("Question · 3d
  ago") and names its film; replies preview on a thread rail;
  polls keep share-filled bars with your vote outlined. Every post has the same
  action row: heart, comments, send to friends and save (no up/down votes). The
  replies sheet uses the palette surface and hairlines.
- Film page reactions and takes redesign (#14): every feeling has its own colour and animated
  icon, feelings are picked in a sheet of tiles (animated bars when empty), the audience is a bar of each feeling's share, and
  "What people said" groups takes per person on a thread, shows each person's
  feelings (up to 3) and opens the take page from each card, with a "Share your take" button.
  Sections share one look (title outside a rounded card) and fill the width.
- Login screen redesign with social auth buttons (buttons not wired yet).
- Film pages share a hero header.
- Clearing the search field returns to recent searches and the browse menu instead of
  the "Keep typing" prompt.
- Film detail back button sits below the status bar instead of over the clock.
- Home lists and Angel Bird open the same film page as search and browse; the Articles
  tab on the film page is gone.

## [0.1.0] — baseline

First tracked state of the app, as published on `main` before this changelog existed.
