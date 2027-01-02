# Feature inventory — Flutter client

Audited 2026-11-16. Status was decided from code, the backend's routes, and a live run on the
iPhone 16e simulator against the local backend. "Verified" means seen working in that run;
"Not verified" means code and backend route exist but the flow was not exercised.

Legend: ✅ implemented and verified · 🟡 partial or unverified · 🧪 mock / placeholder · 📝 planned, not implemented

## Accounts and session

| Feature | Status | Notes |
|---|---|---|
| Sign in with email + password | ✅ | `POST /api/account/login` returned 200 in the run. `lib/account/` |
| Forgotten password: a code by email, then a new password | 🟡 | `POST /api/account/password/reset`, `/check`, `/confirm` (backend branch `feature/password-reset`, not deployed). Run against a local backend that prints its mail; no real email sent yet |
| Sign-in promo: 35mm strips of film covers run up and down beside a violet star light; out of it come the BFilm logo and five 3D scenes (a take, Top 5, watchlist to watched, a challenge, a chat); pick a scene, swipe or stop everything | 🟡 | #51. Live 3D on the web (three.js in `web/promo/`), a silent looping video in the apps (not yet seen on a phone). Words are translated. Film covers are studio posters from the films API: check the rights before a public launch |
| Create account | 🟡 | Form and `POST /api/account/register` exist; not exercised |
| About pages: New here? guide, Our story, Privacy (`lib/features/about/`) | ✅ | Four languages. Widget-tested and looked at in the browser. Privacy describes what the app and its server really do: update it, and `PrivacyPage.changed`, with any change to what is stored or sent. No contact address yet (`CONTACT_EMAIL`) |
| Guest browsing | ✅ | On the web guests read Home, Explore, discussions, films, people in films, public lists and film search (backend #36). Hearts, votes, replies, saves, shares, reports, lists and posting ask to sign in (`signInFirst`), then carry on; profiles are for members. Run in the browser |
| Captcha on sign-up and email sign-in (Cloudflare Turnstile) | 🟡 | In release builds. Runs in the background and shows a box only when Cloudflare asks. `lib/account/captcha/`, `docs/architecture.md`. Backend #72 |
| Session restore on launch | ✅ | `AuthCubit.restore()` reads the token from `shared_preferences` before the first frame; signed-in web reloads and direct `/login` opens start at Home |
| Auto sign-out on HTTP 401 | 🟡 | `Session.onUnauthorized` wiring exists; not exercised |
| Continue with Google | 🟡 | iOS, Android and web. `GoogleAuth` gets an ID token, `POST /api/account/google` checks it. An email that already has an account needs its password once. Needs the Google Cloud setup in `docs/architecture.md` |
| Continue with Apple / Reddit | ❌ | Not offered; no server support |
| Language switch (en, fr, de, es, pt, ru, ar, ja, ko) | 🟡 | `AppLocale` + ARB files. Arabic (right to left) looked at on Explore and the film page at desktop width; every main page is widget-tested in it at phone, tablet and desktop sizes |

## Home (`lib/features/home`)

| Feature | Status | Notes |
|---|---|---|
| Phone shell: top bar with bell and profile, bottom bar with names, bee menu to post | ✅ | #41. Run in a phone-size browser at 320, 390 and 768, light and dark, in four languages |
| The glass look on the web and the iPhone: a floating side panel and search capsule over the page, artwork-led pages (films, people, lists, collections, profiles), posts on cards, grouped rows, springs, the bee for empty and failed pages, placeholders in the shape of what comes | ✅ | `docs/brand.md`, `core/widgets/ios_glass.dart` and `calm/`. Run in the browser at 1920, 1440, 1000, 820 and 390 px, dark and light. Android keeps the older look |
| Falling snow in the top bar, every main page and both widths | ✅ | #60. `widgets/calm/snowfall.dart`: 20 frames a second, stops when covered or in the background, off with reduced motion. Tests turn it off with `Snowfall.enabled` |
| Christmas look of the guest card, 1 December to 10 January (`HolidayCard.inSeason`), dark in both modes | ✅ | #67. `widgets/calm/holiday_card.dart`, pictures in `assets/holiday/`; moves on the snow's clock (`SnowTime`) |
| Friends' stories: circles in Messages on wide windows (no longer on Explore, so phones have none); full-screen viewer | ✅ | `/api/takes/friends/stories/` (takes and comments, last 7 days). Watched state saved on the device (`lib/features/stories`) |
| You tab: popular films, upcoming, popular with friends, trending topics, popular takes, friends' latest takes, articles | ✅ | `/api/films/popular/`, `/api/takes/topics/trending/`, `/api/takes/friends/takes/` |
| Discussion page on wide windows: large post, nested replies, Top / Newest, folding, votes, J / K / R keys | ✅ | `wide_discussion.dart`. Run in the browser, light and dark; no new endpoints |
| Web addresses for films, takes, lists, people, profiles and main pages; browser Back / Forward / refresh; links that survive sign-in | ✅ | `lib/core/routing/`. Run in the browser against the local backend. Guests can read links; only account pages ask them to sign in |
| Spoilers out of focus until asked for (`film_reviews/presentation/widgets/spoiler_shield.dart`) | ✅ | #49 |
| A list's covers in Explore scroll to its last film (`calm/cover_reel.dart`), as many side by side as the post has room for, with a soft shade where there is more; holding one pops the film up with its neighbours to scroll (`calm/film_peek.dart`) | ✅ | #53. Title, covers and card open the list on a tap. Rows on small cards (`PosterRow`) have the shade only. The older pop-up (`list_film_popup.dart`) is not reached from the app |
| Curved lines between replies, from photo to photo (`film_reviews/presentation/widgets/thread_lines.dart`) | ✅ | #55. On take and topic pages and in list comments |
| Translate all on a take or topic page (`film_reviews/presentation/page_translation.dart`) | ✅ | #46. `/api/takes/<id>/translate/` (backend #68), 12 texts a request; members only |
| Friends' activity on profiles (`profile/views/widgets/friend_activity.dart`) | ✅ | #43. First tab on a friend's profile, last on your own; absent for people who are not friends. `/api/account/users/<id>/activity` (backend #64) |
| Films shelf: Popular Films, With friends, Upcoming (`calm/films_shelf.dart`) | ✅ | #42. Under the first posts in Explore and on the Search page before typing. `/api/films/popular/`, `/api/films/popular/friends/`, `/api/upcoming/` (backend #58) |
| Explore as the front page at every width: separate Take and Topic cards, filters (All, Takes, Topics and their kinds, Lists), "What's new?" line that opens the one-step Post in the page, spoiler covers, polls, a bookmark that saves takes and topics, side column (lively topics, who to follow, Pro link), side bar with notifications, light / dark, Post and profile | ✅ | Replaces the wide Home (#25); phones keep Home. Run on web against the local backend, light and dark, 1024 and 1440 px. No new endpoints |
| Inbox: direct and group chats in folders (All, Unread, Friends, Groups) with counts, at the side on wide windows and as words on phones; a search that is always there and finds chats, people, last messages and friends without a chat; add friend, new message / group; the chat beside the list, on film-drawn paper (`chat_look.dart`), with bubbles, days, a New messages line, read marks, search in the chat, drafts (`chat_drafts.dart`, kept while the app is open) and menus at the mouse | ✅ | `/api/messaging/conversations/` (`lib/features/messaging`). New messages arrive by polling (chat every 4 s, list every 15 s); no push yet |
| Inbox limits | 🟡 | The server sends the last 100 messages of a chat, so older ones cannot be reached or searched. "Share group" and "Boost group" only showed a message and were removed (#65) |
| Own films on the profile's first tab: Favorite Films without numbers, then Watched, To Watch, Takes and Lists one at a time; search and Pick at random in Watched and To Watch (a wall of tiny covers over the whole window: click, or hold, move and let go, or throw the ball, then the film turns over; `random_pick_screen.dart`, `widgets/film_wall.dart`, `shaders/film_wall.frag`) | ✅ | Loaded through **legacy** `/api/film/get_*` endpoints. Add/remove actions use film-focused toasts with poster, list detail, Undo and a dismissible timer |
| Latest articles section | 🟡 | `/api/articles/` returned `[]` locally (staff articles + imdb232 news feed) |
| Upcoming films section | 🟡 | `/api/upcoming/` returned `[]` locally (staff-entered in Django admin) |
| Points / balance pill | 🧪 | `FakePointsGateway` always returns 0. Backend has no points endpoint |

## Popcorn Bucket (`lib/features/streak`)

| Feature | Status | Notes |
|---|---|---|
| Days in a row on which someone reacted, commented, posted or logged a film; full on day 7, back to 0 after a missed day | ✅ | `GET /api/streak/?offset=` (backend app `streak`, migration `streak.0001`). The server counts what people did; the app only asks when it opens, after an action that can count (`ApiClient.written`), at eight and at midnight. Without the endpoint (404) there is no bucket anywhere |
| The bucket: see-through, seven levels, popcorn that falls, piles up, slides, jumps and spills | ✅ | `views/popcorn/`: `popcorn_pile.dart` is the physics, in heights of the bucket; `popcorn_painter.dart` draws it; `PopcornBucket` answers a new level, a mood (calm, shaky, spilled), taps and pulls. It stops when everything lies still |
| In the phone's bar (`StreakButton`), the wide panel (`StreakTile`) and next to the name on profiles | ✅ | Other people's number is `streak` in `/api/account/users/<id>`, 0 when hidden |
| Its page: number, one line, last seven days, and one next step | ✅ | `streak_page.dart`, one narrow sheet at every width. Until today is in: React opens Explore, Comment its topics, Log the search that adds to Watched. Then: Share. The two choices (next to your name, evening notice) are behind the … button |
| A picture to share, 1080 by 1350 | ✅ | `share/streak_card.dart`, drawn at three times its size. The system's share sheet where there is one; other browsers save it |
| What happens to it is shown over any page: today's popcorn, the evening warning, the spill | ✅ | `StreakHost` and `streak_moment.dart`. The warning and the spill are shown once per day, remembered on the device |
| Evening notice at 20:00 | 🟡 | iPhone: kept by the system (`EveningReminder` in `AppDelegate.swift`), for the next evening only, so someone who stays away gets one. Browsers on computers: only while BFilm is open in a tab. Android and closed browsers have none: that needs push messages from the server |

## Explore and takes (`lib/features/film_reviews`, `home/views/explore_page.dart`)

| Feature | Status | Notes |
|---|---|---|
| Search panel under the top bar on wide windows: browse by category in place, suggestions for films, crew and members | ✅ | `/api/films/suggest`, `/api/social/users/search`, browse endpoints; the search page stays for all results |
| Videos in topics, up to 50 MB; a video can be the topic itself | ✅ | `video` on `/api/takes/topics/`, `video_url` on takes. Posted and played at every width |
| Topics about a film or a person (actor, director, crew), with suggestions while typing | ✅ | `/api/films/suggest`, `person_id` on `/api/takes/topics/` (backend, same release; migrations `films.0005`, `takes.0018`). Uses Watchmode credits, one per new search, cached for a week. Written on wide windows; phones show them |
| Filter Explore by a film or a person (any job), with recent (kept on the device) and popular names (`/api/takes/explore/popular/`) under the field, and Show spoilers without the alert | ✅ | `widgets/calm/explore_filter.dart` over `SubjectSearch`; `?film=`, `?person=`, `?service=` and `?company=` on both explore endpoints (backend #48; older servers ignore them and show everything). A person covers topics about them and films they are known for. `core/show_spoilers.dart` keeps the choice on the device; every spoiler cover follows it |
| Explore feed that loads older posts while scrolling; filters by takes, topics (and kinds of topic) and lists on wide windows | ✅ | `explore_feed.dart` merges `/api/takes/explore/?before=&tag=` and `/api/movie-lists/explore/?before=` (backend #35). The server filters one tag at a time, so "Topics" is picked out in the app. Run in the browser |
| Community movie lists interleaved into the Explore feed by creation time | 🟡 | Dedicated collection-post cards show the creator, time, wide poster collage, title, byline and social actions; `/api/movie-lists/explore/` supplies the 30 newest lists. Tapping a cover opens a film pop-up with its take count and latest takes; comments use the Explore reply sheet. Widget and API tests pass; live end-to-end not exercised |
| Poll voting | ✅ | Seen voted state ("Thanks for voting") |
| Explore post actions: heart, comments, send to friends, save | 🟡 | Same row on every post (`explore_action_row.dart`); widget-tested with fakes. Layout checked in the simulator with exported local data; taps against the live API not exercised. Save hidden on your own posts (backend refuses it) |
| Explore replies | 🟡 | Split post/replies modal on wide screens; full-height replies panel on smaller screens. Supports Top / Newest sorting, nested replies, voting, reply mentions and reduced motion. `/api/takes/takes/<id>/comments/`; live posting not exercised |
| Like / dislike votes on takes and comments | 🟡 | Routes exist |
| Create topic (discussion, question, poll, scene, spoiler) | 🟡 | `create_topic_screen.dart` + `POST /api/takes/topics/` |
| Translate a take or comment | 🟡 | Needs `OPENROUTER_API_KEY` on the backend; disabled when empty |

## Films (`lib/features/find`, `overview`, `popular`)

| Feature | Status | Notes |
|---|---|---|
| Search films ("All films") with recent searches | ✅ | `/api/films/search` (RapidAPI / OMDb via backend) |
| One search for films and people on wide windows, signed in | ✅ | Also uses `/api/social/users/search`. Run in the browser |
| Browse menu on the search page before typing: top 100 takes, most popular films, by year (2 steps), by streaming service, genre, country (streaming there) and original language (each 2 steps), takes by kind (polls, conversations, scenes, questions), BFilm info pages (placeholders) | 🟡 | Theme-aware BFilm SVG category artwork; `/api/films/browse/`, `/providers/`, `/genres/`, `/countries/` (Watchmode, needs `WATCHMODE_API_KEY` on the backend; posters from OMDb), `/api/takes/top/` |
| Film page: poster, facts, story, then boxes of one look (`FilmPanel`): your experience (feelings with counts), cast and crew (closed until tapped), where to watch with every service | ✅ | Run in the browser on *Fight Club*, *The Matrix* and *The Shawshank Redemption*: wide, 900 pt and phone, light and dark, English and Arabic, member and guest. Service logos load on the web through `/logos/` (`cloudflare/web.js`, #63) |
| Film page actions: To Watch / Watched (saved to the lists API, roll back on failure; on a watched film the button opens Watch history and Remove from watched, and Rewatch stands right under it, with undo, `widgets/film/watched_button.dart`, server #106), Recommend to a friend, Trailer | ✅ | `/api/lists/…`; Recommend opens "Recommend a movie" with the film picked. Verified on *The Dark Knight Rises* |
| Film page: directors on the title's line, under it on phones (each opens their page), genres tinted; moving lines for what is still loading, and Retry when it did not come; rows of related films (prequels, sequels, the same series) and then similar films (same themes and genres), `widgets/film/films_like.dart` | ✅ | #56. `GET /api/films/<id>/more/` (backend #75); on a film's first visit the server needs up to a minute and the page asks again |
| Feelings: tap up to 3 in the film page's honeycomb, whose cells are fuller the more people had that feeling; a line says how many others felt the same, and "Say why" leads to a take. A take needs one: its form has them all as small capsules (`widgets/feeling_capsules.dart`) | ✅ | `PUT /api/takes/films/<id>/reaction/` with `reactions`, `GET …/summary/`. Pictures instead of emoji (emoji draw as boxes on the iOS 26 simulator). Run in the browser at phone, 1100 and 1440 wide, light and dark, and on the iPhone 16e simulator |
| Collections: sagas, 22 directors, 15 studios, 22 actors, each with a line from one of its films under the name (`profile/views/widgets/collection_quotes.dart`: only lines that are certain); Challenges: a 3D board for games to come | ✅ | #88, server #100. Films chosen by hand and checked against OMDb (`films/makers.py`) |
| Edit history of a take, watching a film again | ✅ | `GET /api/takes/takes/<id>/history/`, `POST` / `DELETE /api/lists/watched/<film>/again/` |
| Writing takes: one form (`film_reviews/presentation/widgets/take_form.dart`) as a line under "What did you think of …?" on the film page, and in a window for "Say why" and for editing. As many takes on a film as one likes; "Your takes" (`my_takes.dart`) can be edited for 24 hours, then archived or deleted; archived ones are also under Takes on the own profile | 🟡 | Needs the backend branch `feature/takes-again` (`PUT /api/takes/takes/<id>/archive/`, `editable_until`, `archived`, `me/takes/?archived=1`, migration `takes.0021`); with an older server: one take each, no archive. Run in the browser against the local backend, 390 to 1440 wide, light and dark |
| Film page takes: everyone else's, grouped per person on a thread with each person's feelings (up to 3, from `author_reactions`) and tappable take cards (comment count, all 3 vote options) (top take, translate, vote chips, comments, the 3 best liked first, then 10 more with each "Show more takes"), takes up to 1500 characters, folded to 8 lines with "more" / "less"; friends' activity as story bubbles, one per friend (picture and name, what they felt on hovering; friends who shared a take have a small speech bubble on the photo, and a ring until it is opened, remembered on the device) | ✅ | `/api/takes/films/<id>/takes/`, `…/friends/` |
| Add to Watched / Watchlist / Top 5 | 🟡 | Buttons render with state; toggling not exercised |
| Cast and crew set as end credits, six at a time | ✅ | Watchmode via `/api/films/<id>/` (`cast`, `crew`); verified on *The Dark Knight Rises* |
| Where to watch: one row per service with what it asks (stream, free, rent, buy) and a link | ✅ | Watchmode sources (US) via `watch_providers`; verified on *The Dark Knight Rises* |
| Trailer (Play trailer button) | ✅ | Opens the Watchmode trailer link, or a YouTube search for "<title> <year> official trailer" when there is none (common on the free plan) |
| Activity from friends | ✅ | Empty state shown |
| Age rating after the genres (#69) | ✅ | From OMDb, US ratings only; nothing when the film has none. Needs backend #79 |
| Film reactions and takes on the film | 🟡 | `/api/takes/films/<id>/takes/` 200 |

## Movie lists (`lib/features/movie_lists`)

| Feature | Status | Notes |
|---|---|---|
| Make, edit, delete and post a list of films; the glass look has this week's popular films to tap before a search, and shows the list's posters over its name | ✅ | `/api/movie-lists/`, `/api/films/popular/` |
| List page: each film's number in a circle on its cover, comments beside them on wide windows; heart (your own list too), Follow owner, ⋮ menu with Share / Edit / Delete or Save | 🟡 | Follow uses the existing friend-request lifecycle; list owner opens their public profile. Widget-tested; live follow action not exercised |
| List comments like a topic's: the same comments and the same box (`comment_cards.dart`, `reply_bar.dart`; Android has its own) | 🟡 | Comment and reply authors open their profiles. "N comments" slides down until the comments are on screen. Widget-tested; live reply flow not exercised |

## Social (`lib/features/social`)

| Feature | Status | Notes |
|---|---|---|
| Notifications as cards | ✅ | `GET /api/social/notifications?rich=1` (server branch `feature/notifications`). 57 kinds from the server and one from the app itself (the bucket about to spill), each with a picture of its own (`views/notices/notice_picture.dart`), one sentence, one line or the person's own words, and one button (`notice_copy.dart`). Under New, Today, This week and Earlier; capsules for Friends, Answers, Films, Challenges and You, only those with something in them. Spoilers stay covered. Checked by eye on phones and wide windows, light and dark, on the web against a local server; not on a device |
| Answered on the card | ✅ | Follow back, Add to To Watch (the friend who recommended it is told), Join, a vote in a friend's poll, and a reply in a small sheet; what is now true takes the button's place. Other buttons open the film, the race, the stats, the editor of a take in its last hour, or a chat with a few words ready to send |
| Taking cards off | ✅ | Push aside on phones, or hold / right-click: Mark as read, Fewer like this, Remove. Undo on the toast; the server hears once it closes, and does not bring the card back by itself. Cards with a clock go when their time is up |
| What may interrupt | ✅ | The button at the top of the page, and Settings → Notifications: six switches, the popcorn's evening notice, and "When you both want to see it", off until both friends turn it on. What is off still fills the list, without a number or a banner |
| Live banners | ✅ | `views/notices/notice_host.dart`, in builds with `REALTIME_ENABLED`: a loud card, a message, a poll or vote in a group, a reaction or a new group comes down as a glass card over any page; most can be answered on it. Nothing on the page it belongs to, for muted chats, or for what is off. New cards come in on top of an open list, which stays as it is while it is read again, and the bell rings |
| A film came to your streaming service | ⬜ | The card exists (`on_service`), nothing sends it: the server does not know anybody's services |
| User search, friend requests (send/accept/decline/cancel) | 🟡 | Find People has a centered search layout with highlighted username results and profile navigation; live search and friend-request API flows not exercised |
| Suggest a film to friends | 🟡 | `POST /api/social/movie-suggestions`. Without friends the glass look leads to finding people. The page was run in the browser with and without friends; sending is widget-tested |
| Public profiles | ✅ | `/api/account/users/<id>` 200 |

## BFilm Pro (`lib/features/pro`)

| Feature | Status | Notes |
|---|---|---|
| Pricing screen: Free and BFilm Pro, monthly or yearly | ✅ | Prices in `domain/pro_plan.dart` must match Paddle's |
| Checkout (Paddle overlay, web only) | 🟡 | Not yet run against Paddle. Needs the backend `PADDLE_*` settings and webhook |
| No ads for Pro | 📝 | The app shows no ads yet |
| Cancel or change a plan in the app | 📝 | Through the link in Paddle's receipt email |

## Profile and gamification (`lib/features/profile`, `leaderboard`)

| Feature | Status | Notes |
|---|---|---|
| Profile: photo, name, followers / following and bio, with the photo over the cover's edge; Saved, Activity and Stats tabs (#72); one Edit profile window for photo, cover and bio | ✅ | Someone else's shows Collections (their top 5 first) and Takes, with Add friend, or Chat and Suggest a movie for friends. Photos are plain: frames are not worn. Takes read as text with the film's poster beside them; spoilers of others stay covered. Widget-tested and run in the browser against the local backend |
| Activity as a calendar without films to watch later (#69, #71), on your own profile and on friends' | ✅ | Activity needs backend #79; same people may see it as the list |
| Watch Challenges page: invitations, the ones you joined, the app's own 115 film sagas by kind (#70, listed in the backend's `films/sagas.py`), finished ones; filters All, Joined, Completed; search in them | ✅ | Since #69 other people's public challenges are not shown and the page has no button to make one; those already joined stay |
| Challenge page race of your friends or of everyone (#76) | ✅ | `challenge_screen.dart`, `challenge_track.dart`; the switch shows when both are in it |
| Follow, Follow back, Unfollow (#75) | ✅ | Two people who follow each other are friends; unfollowing a friend asks first |
| Account settings: photo, cover, name, bio, email, password (#75) | ✅ | Email and password need the current password; people who only use Google set a password first. New emails are not verified: the server sends no mail |
| Challenge your friend: choose films, actors, directors or studios (or search them all), pick one or more, then friends; they get a chat card and a notification, then a reminder every 3 days until they finish, leave or say No thanks | ✅ | Needs backend #79. Reminders are made when the friend's app loads notifications; there is no push or email |
| One challenge (`/challenge/<key>`): a strip of film with everyone standing at the films they have watched, films with a check to mark them watched (with Undo), people and activity | ✅ | Join and leave; joining puts its films on the watchlist.  A won frame shows here only |
| Make a challenge: name, text, public or private, 2 to 30 films; edit and delete your own | ⚠️ | No way in since #69; `ChallengeEditorScreen` stays for editing one you already made from its ⋮ menu |
| Send a challenge to friends as a chat card | ✅ | For a private one this is the invitation, so only its maker can |
| Own profile Stats tab (#76): films and hours watched, genres, directors, decades, longest / shortest / oldest / newest, and one row of totals for takes and lists | ✅ | `watching_summary.dart` over `/api/lists/stats/`; films without details on the server are left out and the page says how many |
| Profile cover: one of 12 gradients or 10 plain colours, or an uploaded photo; preview before saving, remove (`PATCH /api/account/profile`, field `cover`, null to remove) | ✅ | `widgets/cover_sheet.dart`, `cover_ground.dart`: the app draws a 1500 × 500 PNG and uploads it like a photo. Widget-tested; a gradient and a colour saved in the browser against a local backend. Uploading a photo in the browser not run by an automated check |
| XP, levels, achievements, badges and profile frames | ➖ | Removed 2027-01-02, with their notifications. Challenges end with "Challenge complete!"; the weekly leaderboard stays |
| Edit your own comments on takes, topics and lists, at any time; they say "Edited" | ✅ | In the glass look in their place (`CommentEditor`; Esc leaves, Ctrl / Cmd + Enter saves, Undo after leaving), on Android in a window (`showEditCommentSheet`); `PATCH /api/takes/comments/<id>/`, `PATCH /api/movie-lists/<id>/comments/<id>/`. Topics can change their title too; takes stay editable for 24 hours. Tried on the web against a local server |
| Delete your own comments on takes, topics and lists, with the replies under them | ✅ | `confirmDeleteComment`, which shows the words (`askFirst`); `DELETE /api/takes/comments/<id>/`, `DELETE /api/movie-lists/<id>/comments/<id>/` |
| Takes, topics and comments up to 15,000 characters | ✅ | `maxWords` in `film_reviews/domain/take.dart`, the server's `MAX_WORDS`; comments fold after 12 lines |
| Leaderboard + "how it works" | 🟡 | `/api/takes/leaderboard/` |

## Experimental

| Feature | Status | Notes |
|---|---|---|
| Angel bird: hold 3 s anywhere to ask the bird; it offers pages | 🟡 | `lib/features/angel_bird`, widget-tested; not exercised |
| Debate: invite a friend, waiting room, quiz | 🧪 | Client only. Calls `/api/debates/…`, which **does not exist** on the backend |
| Onboarding after sign-up: a face, genres, top 5, people to follow | ✅ | Run in the browser, wide and phone, light and dark, English and Arabic. Follow sends a friend request (`POST /api/social/friend-requests`) On iPhone its own layout; when the film source refuses, genres are known in the app and films come from `/api/challenges/` |
| Bee maker for the profile picture: 8 bees, 7 expressions, 15 outfits, 12 gradient backgrounds, Surprise me | 🟡 | `BeePortrait` stacks 3D layers from `assets/bee/` and uploads one PNG. Widget-tested and looked at in rendered pictures; the upload with the new picture not tried against the live API. Only in onboarding: the profile page changes the picture by photo |
| News ticker | 🟡 | Depends on `/api/articles/` news feed |

## Planned, not implemented

| Feature | Notes |
|---|---|
| Reddit integration and synchronization | No code in either repo beyond a non-functional "Continue with Reddit" button |
| Apple sign-in | No OAuth on client or backend. The App Store asks for an equivalent option next to Google (guideline 4.8) |
| Points economy | `User.balance` exists on the backend, no API or client logic |
| Push notifications | None: nothing reaches a phone or browser while BFilm is closed, except the popcorn's evening notice on iPhone (see Social for what shows inside the app) |
| Firebase Auth / Firestore / Realtime DB | Packages installed, never initialised |
| Guided tour (web), only for people who arrive by `/?tour=invite`: the logo's bee head, drawn with depth, asks the language, explains the app beside a glowing spotlight, and sets five tasks it checks (add to To watch, open Challenges, join one, mark a film watched, send `TOUR_FRIEND` a request, default `camper`); guests get explanations only; ends with three questions | 🟡 | `lib/features/tour/`. Tasks change the real account. Task checks only read the existing endpoints; tested with fakes, not yet done live. Answers go to `POST /api/feedback/tour-reviews` (read them in Django admin); copy and retry if it fails |
