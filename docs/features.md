# Feature inventory — Flutter client

Audited 2026-11-16. Status was decided from code, the backend's routes, and a live run on the
iPhone 16e simulator against the local backend. "Verified" means seen working in that run;
"Not verified" means code and backend route exist but the flow was not exercised.

Legend: ✅ implemented and verified · 🟡 partial or unverified · 🧪 mock / placeholder · 📝 planned, not implemented

## Accounts and session

| Feature | Status | Notes |
|---|---|---|
| Sign in with email + password | ✅ | `POST /api/account/login` returned 200 in the run. `lib/account/` |
| Create account | 🟡 | Form and `POST /api/account/register` exist; not exercised |
| Guest browsing | ✅ | Closing login (X) opens Home as a guest; signed-in sections show a sign-in prompt |
| Session restore on launch | ✅ | `AuthCubit.restore()` reads the token from `shared_preferences` before the first frame; signed-in web reloads and direct `/login` opens start at Home |
| Auto sign-out on HTTP 401 | 🟡 | `Session.onUnauthorized` wiring exists; not exercised |
| Continue with Google / Apple / Reddit | 🧪 | Buttons render, `onPressed: () {}` (`login.dart:864-868`). No OAuth anywhere |
| Language switch (en, fr, ar, ru) | 🟡 | `AppLocale` + ARB files; RTL for Arabic not reviewed |

## Home (`lib/features/home`)

| Feature | Status | Notes |
|---|---|---|
| FILMSAGE header with + and notifications bell | ✅ | |
| Friends' stories: circles under the header, folding into a stack beside + on scroll (including phone-width web; wider web stays still); full-screen viewer | ✅ | `/api/takes/friends/stories/` (takes and comments, last 7 days). Watched state saved on the device (`lib/features/stories`) |
| You tab: popular films, upcoming, popular with friends, trending topics, popular takes, friends' latest takes, articles | ✅ | `/api/films/popular/`, `/api/takes/topics/trending/`, `/api/takes/friends/takes/` |
| Inbox tab: direct, group and private-topic chats; full-height desktop columns with internal chat/message scrolling, group rail, All / Friends / Groups / Topics filters, search, unread filter, add friend, + menu, side-by-side chat | ✅ | `/api/messaging/conversations/` (`lib/features/messaging`). New messages arrive by polling (chat every 4 s, list every 15 s); no push yet |
| Collections tab: Top 5, Watched, Watchlist collections | ✅ | Loaded through **legacy** `/api/film/get_*` endpoints. Add/remove actions use film-focused toasts with poster, list detail, Undo and a dismissible timer |
| Latest articles section | 🟡 | `/api/articles/` returned `[]` locally (staff articles + imdb232 news feed) |
| Upcoming films section | 🟡 | `/api/upcoming/` returned `[]` locally (staff-entered in Django admin) |
| Points / balance pill | 🧪 | `FakePointsGateway` always returns 0. Backend has no points endpoint |

## Explore and takes (`lib/features/film_reviews`, `home/views/explore_page.dart`)

| Feature | Status | Notes |
|---|---|---|
| Explore feed with filters (All, Conversations, Polls, Scenes, …) | ✅ | `/api/takes/explore/` |
| Community movie lists interleaved into the Explore feed by creation time | 🟡 | Dedicated collection-post cards show the creator, time, wide poster collage, title, byline and social actions; `/api/movie-lists/explore/` supplies the 30 newest lists. Tapping a cover opens a film pop-up with its take count and latest takes; comments use the Explore reply sheet. Widget and API tests pass; live end-to-end not exercised |
| Poll voting | ✅ | Seen voted state ("Thanks for voting") |
| Explore post actions: heart, comments, send to friends, save | 🟡 | Same row on every post (`explore_action_row.dart`); widget-tested with fakes. Layout checked in the simulator with exported local data; taps against the live API not exercised. Save hidden on your own posts (backend refuses it) |
| Explore replies | 🟡 | Split post/replies modal on wide screens; full-height replies panel on smaller screens. Supports Top / Newest sorting, nested replies, voting, reply mentions and reduced motion. `/api/takes/takes/<id>/comments/`; live posting not exercised |
| Take card skins | 🟡 | Electric Thunder and Wizard Express Lottie scenes loop on cards and live previews, including web; browser/device reduced-motion uses a still frame and picker swatches stay still |
| Like / dislike votes on takes and comments | 🟡 | Routes exist |
| Create topic (discussion, question, poll, scene, spoiler) | 🟡 | `create_topic_screen.dart` + `POST /api/takes/topics/` |
| Translate a take or comment | 🟡 | Needs `OPENROUTER_API_KEY` on the backend; disabled when empty |

## Films (`lib/features/find`, `overview`, `popular`)

| Feature | Status | Notes |
|---|---|---|
| Search films ("All films") with recent searches | ✅ | `/api/films/search` (RapidAPI / OMDb via backend) |
| Browse menu on the search page before typing: top 100 takes, most popular films, by year (2 steps), by streaming service, genre, country (streaming there) and original language (each 2 steps), takes by kind (polls, conversations, scenes, questions, hot takes), FilmSage info pages (placeholders) | 🟡 | Theme-aware FilmSage SVG category artwork; `/api/films/browse/`, `/providers/`, `/genres/`, `/countries/` (Watchmode, needs `WATCHMODE_API_KEY` on the backend; posters from OMDb), `/api/takes/top/` |
| Film detail: hero header, overview, genres, runtime, director | ✅ | Verified on *Joker*; one film page for every entry point (home lists and Angel Bird now open it too) |
| Film page actions: Watched / Watchlist (saved to the lists API, roll back on failure), Suggest to a friend | ✅ | `/api/lists/…`; Suggest opens "Suggest a movie" with the film picked. Verified on *The Dark Knight Rises* |
| Feelings: pick up to 3 ("How did it make you feel?") in a sheet of animated tiles (each feeling has its own gradient and icon motion; empty state is a Lottie smiley with a "+" over a button-style pill), the audience as a colour bar of every feeling's share (count of people in the header) | ✅ | `PUT /api/takes/films/<id>/reaction/` with `reactions`, `GET …/summary/`. Icons instead of emoji (emoji draw as boxes on the iOS 26 simulator) |
| Film page takes: "What people said" grouped per person on a thread with each person's feelings (up to 3, from `author_reactions`) and tappable take cards (comment count, all 3 vote options) (top take, translate, vote chips, comments, two takes then "Show more"), takes up to 1500 characters, folded to 8 lines with "more" / "less"; "Share your take" button that floats at the bottom while the section is on screen and opens a sheet (one review each), friends' activity as story bubbles, one per friend (picture, up to 3 feeling badges, name; friends who shared a take get a blue ring until opened, remembered on the device, and a Lottie typing bubble) | ✅ | `/api/takes/films/<id>/takes/`, `…/friends/` |
| Add to Watched / Watchlist / Top 5 | 🟡 | Buttons render with state; toggling not exercised |
| Cast & crew tab: main cast (billing order) and key crew | ✅ | Watchmode via `/api/films/<id>/` (`cast`, `crew`); verified on *The Dark Knight Rises* |
| Where to watch, grouped Stream / Free / TV provider / Rent / Buy with logos and prices | ✅ | Watchmode sources (US) via `watch_providers`; verified on *The Dark Knight Rises* |
| Trailer (play button on the hero) | ✅ | Opens the Watchmode trailer link, or a YouTube search for "<title> <year> official trailer" when there is none (common on the free plan) |
| Activity from friends | ✅ | Empty state shown |
| Film reactions and takes on the film | 🟡 | `/api/takes/films/<id>/takes/` 200 |

## Movie lists (`lib/features/movie_lists`)

| Feature | Status | Notes |
|---|---|---|
| Make, edit, delete and post a list of films | ✅ | `/api/movie-lists/` |
| List page: heart (your own list too), Follow owner, ⋮ menu with Share / Edit / Delete or Save | 🟡 | Follow uses the existing friend-request lifecycle; list owner opens their public profile. Widget-tested; live follow action not exercised |
| List comments like a topic's: first-reply preview with View all, photos, writer badge, @mentions, same comment box | 🟡 | Comment and reply authors open their profiles. "N comments" slides down until the comments are on screen. Widget-tested; live reply flow not exercised |

## Social (`lib/features/social`)

| Feature | Status | Notes |
|---|---|---|
| Notifications list | ✅ | `/api/social/notifications`. Tabs All / Takes / Mentions / Requests with unread counts; sections Friend requests / New / Earlier; kind badge, short time, unread dot. Opening a row marks it read (`notifications/<id>/read`); Mark all read. Verified on iPhone 16e |
| Friend requests from notifications | ✅ | Accept shows "You're now friends"; Decline removes the row with Undo and is sent when the toast closes. Answered requests come back without buttons |
| Notification freshness | 🟡 | No push or polling: the bell count refreshes when Home loads and after leaving the screen |
| User search, friend requests (send/accept/decline/cancel) | 🟡 | Find People has a centered search layout with highlighted username results and profile navigation; live search and friend-request API flows not exercised |
| Suggest a film to friends | 🟡 | `POST /api/social/movie-suggestions` |
| Public profiles | ✅ | `/api/account/users/<id>` 200 |

## Profile and gamification (`lib/features/profile`, `leaderboard`)

| Feature | Status | Notes |
|---|---|---|
| Profile: avatar upload, bio and stats (no level or XP bar since 2026-12-15) | ✅ | Compact takes / reactions / comments / followers / following metrics; own profile separates Collections, authored Takes and Rewards. Collections retain saved takes and lists and include your movie lists; own takes use `/api/takes/me/takes/`. Widget-tested |
| Watch challenges page with search and filters (All, In progress, Completed, Not started, Trending) | ✅ | From the side bar on wide windows and the SAGE menu from 600 pt; Trending uses the backend's `participants` / `recent_joins`. Profile Rewards now shows only collected frames. Widget-tested |
| Own profile Stats tab: this week (takes per day, reactions on them); sections for Watching (watched totals by period, watched vs waiting, added to watchlist this week, last watched, waiting longest), Takes (totals, most reacted), Favourites and collections (top 5, collection totals, trending in your collections, most collected, most liked and biggest collection) and Inbox (early-access request) | 🟡 | Computed on the device; reads every page of watched/watchlist and opens up to 12 collections. "Watched from watchlist" needs a backend change (watching removes the watchlist entry). Inbox request is stored on the device only. Widget- and unit-tested; checked in the macOS app |
| Profile cover: upload a cover picture (`PATCH /api/account/profile`, field `cover`) | 🟡 | Widget and repository tests; button checked in the simulator; a real upload not yet tried |
| Badges (Well argued, Changed my mind, Disagree but fair, Top critic, …) | ✅ | Lottie badges |
| Avatar frames unlocked by achievements, tap to equip | 🟡 | Rendered; equip not exercised |
| Leaderboard + "how it works" | 🟡 | `/api/takes/leaderboard/` |

## Experimental

| Feature | Status | Notes |
|---|---|---|
| Angel bird: hold 3 s anywhere to ask the bird; it offers pages | 🟡 | `lib/features/angel_bird`, widget-tested; not exercised |
| Debate: invite a friend, waiting room, quiz | 🧪 | Client only. Calls `/api/debates/…`, which **does not exist** on the backend |
| Onboarding screen | 🟡 | Route exists |
| News ticker | 🟡 | Depends on `/api/articles/` news feed |

## Planned, not implemented

| Feature | Notes |
|---|---|
| Reddit integration and synchronization | No code in either repo beyond a non-functional "Continue with Reddit" button |
| Social sign-in (Google, Apple) | No OAuth on client or backend |
| Points economy | `User.balance` exists on the backend, no API or client logic |
| Push notifications | None (notifications are fetched, never pushed; see Social) |
| Firebase Auth / Firestore / Realtime DB | Packages installed, never initialised |
