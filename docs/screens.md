# Screens and user flows

Audited 2026-11-16 on iPhone 16e (debug build, local backend). Screenshots live in Notion
(FilmSage HQ → Flutter Documentation). They are kept out of this public repo because they
show real account data.

## Main flow

```
Launch ──no saved session──► Login ──sign in──► Home (You tab)
       └──saved session──────────────────────► Home
            Login ──X (close)──► Home as guest
Home ─ bottom nav ─► Explore │ SAGE menu (Explore, Films) │ Search ("All films") │ Profile
(wide windows ≥ 840 pt: side nav ─► Home │ Explore │ Search │ Inbox │ Collections │ Notifications │ Add film │ Profile)
Any poster ─► Film detail ─► takes, where to watch, add to lists
Any take ─► Take / topic detail ─► comments, votes, translate
```

## Screen reference

| Screen | File | Entry | Key interactions | Loading / empty / error |
|---|---|---|---|---|
| Login / Sign up | `account/views/pages/login.dart` | App start, sign-in prompts | Sign in, switch to sign up, show/hide password, social buttons (no-op), close (X) | Submit shows a spinner; field validation; server error message |
| Home | `features/home/views/home_screen.dart` | `/`, `/home` | Tabs You / Friends / Films, + (create topic), bell (notifications); story circles fold into a stack on scroll on phones and phone-width web, while wider web stays static | Shimmer placeholders; guests see a "Sign in to see your films and friends" card |
| Home, wide (signed in) | `features/home/views/tabs/you_tab_wide.dart` | Side nav Home, ≥ 840 pt | Banner (film most friends took, See their takes), For you / Friends / Trending grid of take cards, side column (trending topics, friends' lists, articles) | Banner hidden until friends post; loading bar, empty and retry messages in the grid |
| Inbox | `features/messaging/views/inbox_tab.dart` | Home → Friends tab; desktop Inbox nav | Filter All / Friends / Groups / Topics, search and unread-only, add friend, create chat/group/topic; on desktop the group rail, chat list and conversation fill the window, with scrolling confined to chats and messages | Loading, retry, empty and no-results states |
| Explore | `features/home/views/explore_page.dart` (collection posts: `widgets/explore_movie_list_card.dart`; takes: `widgets/explore_take_card.dart`, action row: `widgets/explore_action_row.dart`, replies: `widgets/explore_thread_sheet.dart`) | Nav bar compass, SAGE menu | One newest-first timeline interleaves community movie lists with takes by creation time. Collection posts show the creator and time, a wide poster collage, title, byline, heart, comments, share and save; tapping a cover dims the page and opens a film pop-up (backdrop, poster, name, details, short description; the latest two takes and "See all N takes", or "Be the first" with "Write a take"), the "+N" cover and title open the collection, and comments open the same reply sheet as takes (`widgets/list_film_popup.dart`). Takes are threads: avatar on the left, name · type chip · time, text with "See more", then a film pill (questions, conversations, polls, hot takes) or a rounded poster with title and reaction badge (takes, scenes), actions, and the first reply joined to the avatar by a rail. Polls: vote, bars fill by share, your vote outlined. Replies open in a split post/thread modal on wide screens and a full-height thread panel on smaller screens; sorting, nested replies, votes, backdrop/keyboard dismissal and reduced motion are supported. + create | Feed spinner; "You are all caught up" when empty; failed list fetch shows retry; take-thread error with retry Wide windows put the FilmSage Pro banner at the top of the right column (Upgrade says Pro is coming soon). |
| Feed list | `features/home/views/feed_list_screen.dart` | "Popular takes" list toggle | Scroll, open take | |
| Create post | `features/create_topic/views/create_topic_screen.dart` | Explore composer bar (field, Take / Poll / Photo shortcuts), Header +, Explore + | One page: who is posting, type chips (Take, Question, Discussion, Hot take, Poll, Scene), then that type's sections together (text, film or photo, feeling, poll choices, scene details, spoiler, skin) and a pinned Post button. From 980 pt a live preview of the Explore card sits beside the form. | Post stays disabled until every section is filled; post errors as a snack bar |
| All films (search) | `features/find/views/find_film_screen.dart` | Nav bar search, `/find` | Type a title, open result, recent searches; browse menu (`features/browse/views/browse_menu.dart`) while the field is empty, with FilmSage SVG category icons matched to the active theme; adding/removing a film shows a poster toast with collection details and Undo | "No recent searches yet." |
| Browse films | `features/browse/views/browse_films_screen.dart` | Browse menu: Most popular films, a year, a streaming service, a genre, a country, a language | Poster grid, infinite scroll, open film detail | "No films here yet."; error with retry |
| Pick a year / Pick a streaming service | `features/browse/views/browse_years_screen.dart`, `streaming_services_screen.dart` | Browse menu | Step 1 of browse by year / service | "No streaming services available." |
| Pick a genre / country / language | `features/browse/views/browse_pick_screen.dart` | Browse menu | Step 1 of browse by genre, country (films streaming there) or language | "Nothing to pick from right now." |
| Browse takes | `features/browse/views/browse_takes_screen.dart` | Browse menu: Top 100 takes, Polls, Conversations, Scenes, Questions, Hot takes | Take cards | "Nothing posted here yet." |
| Info page | `features/browse/views/info_page_screen.dart` | Browse menu: New here?, Social media, Follow us, Gifts, Contact, Terms | Placeholder | "Coming soon" |
| Film detail | `features/find/views/film_detail_screen.dart` | Any poster | Collapsing header (backdrop shrinks to a bar with the back arrow and title), Overview / Cast & crew / Where to watch tabs pinned under it and slightly smaller once at the top; Watched, Watchlist, Suggest, trailer (in-app pop-up player), feelings (up to 3, picked in a sheet of animated tiles), audience bar, friends' activity, "What people said" (takes grouped per person) with a "Share your take" sheet; tabs Overview / Cast & crew / Where to watch (Articles tab removed) | Backdrop/poster placeholders; "No cast and crew information yet."; "No streaming providers found"; "No activity from your friends yet." |
| Movie overview | `features/overview/views/movie_overview_screen.dart` | Angel bird, overview panel | Read synopsis panels | |
| Take detail | `features/film_reviews/presentation/review_detail_screen.dart` | Take card | Comment, reply, vote, translate | |
| Topic detail | `features/film_reviews/presentation/topic_detail_screen.dart` | Trending topic card | Heart, comment, reply; ⋯ options: Share, Edit, Delete (yours) or Save, Report | |
| Movie list | `features/movie_lists/presentation/movie_list_screen.dart` | List card | Collection title, owner and film-count chip; Follow uses friend requests; owner and comment/reply authors open profiles; heart, comments, save and share pills; numbered poster grid opens films; ⋮ Edit / Delete for yours | Pinned film row and comment heading; first reply preview with View all; fixed composer; replies and photos |
| Profile | `features/profile/views/profile_screen.dart` | Nav bar avatar | One layout for every profile: photo in its equipped frame, name, takes / followers / following, bio. Own profile adds the settings gear, photo and bio editing, and Takes / Saved / Rewards tabs; Rewards lists the frames you have collected and equips one on tap. Other profiles add a back bar with the block menu, Add friend or the friendship row, and Collections / Takes / Rewards tabs, all read only. | Responsive layouts follow the FilmSage HTML references. |
| Challenges | `features/profile/views/challenges_screen.dart` | Side bar (840 pt and up) or the SAGE menu (600–840 pt), signed in | Title and intro with the search field (titles, blurbs, rewards, film names) and quiet filter pills: All, In progress, Completed, Not started, Trending. Challenges are grouped: the first one in progress is a featured card, then Continue, Start something new and Completed; Trending is one flat list by joins this week. Each shows your photo in a ring that fills as you watch (lock until won), "N of M watched · K to go", the set's posters (watched in colour with a tick; tap to mark watched or not, with Undo) and one button: Start challenge, Continue with the next film (opens it), Equip the frame, or Equipped. Tapping the title opens the full sheet. | Shows how many people joined. Narrow windows move the button under the text and scroll the filters sideways. |
| Leaderboard | `features/leaderboard/views/leaderboard_screen.dart` | Profile trophy | View ranks, "how it works" | |
| Notifications | `features/social/views/notifications_screen.dart` | Bell | Filter by tab, open a take or profile, Accept / Decline (with Undo), Mark all read | Empty state; "Nothing here yet." per tab |
| Sign-in (wide) | `account/views/pages/login.dart` (`_DesktopAuthLayout`), `account/views/widgets/cinema_slideshow.dart` | App start, sign-in gates, ≥ 840 pt | Photo slideshow (`assets/login_slides/`), pause / play, headline, forms in a card | Same validation and errors as the phone layout |
| User search | `features/social/views/user_search_screen.dart` | Inbox search | Search by username, clear query, open a matching profile | Minimum-character prompt, loading, empty and failure states |
| Suggest a film | `features/social/views/movie_suggestion_screen.dart` | Film detail | Pick friends, add comment, send | |
| Debate waiting / quiz | `features/debate/presentation/` | Take card "debate" action | Invite, wait, answer questions | Fails against the real backend (no `/api/debates/`) |
| Onboarding | `features/onboarding/views/onboarding_screen.dart` | Named route | | |
| Angel bird overlay | `features/angel_bird/angel_bird_host.dart` | Hold 3 s anywhere | Question bubble, options, loading, empty, failed stages | Has explicit `loading`, `empty`, `failed` stages |

## Visual issues seen in the run

- Home You tab: the "Popular Films" heading and posters under the tab bar render blurred
  while the page is at rest (scroll-exit effect looks applied at offset 0).
- Profile header shows two identical trophy buttons side by side.
- SAGE radial menu labels ("Films") overlap the content underneath; there is no scrim
  behind the labels, only a dim.
- Film detail: the floating poster overlaps the right side of the title block; long
  director lines wrap under it.
- Mixed typefaces in one screen (Space Mono for badge names and the trailer button, Space
  Grotesk and Inter elsewhere) without a clear rule.
