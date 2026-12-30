# Architecture — Flutter client

Audited 2026-11-16 on branch `feature/guest-browsing`. Update this file whenever structure,
state management or data flow changes.

## System overview

```
Flutter app (this repo)  ──HTTPS / JSON, DRF token──►  Django REST API (firemovie-backend)
                                                         ├─ PostgreSQL (hosted) / SQLite (local)
                                                         ├─ S3 (Bucketeer) for uploaded media
                                                         └─ RapidAPI (online-movie-database, imdb232), OMDb,
                                                            Cloudflare Workers AI (translation)
Cloudflare  ──serves──►  Flutter web build (bfilm.app)
```

The app never talks to third-party movie APIs directly; every external call goes through
the backend, which holds the keys.

## Layers

Feature-first folders under `lib/features/<feature>/`:

| Folder | Holds |
|---|---|
| `data/` | Repositories (`Api*Repository` talking HTTP, `Fake*` for tests), parsers, DTOs |
| `domain/` | Plain immutable models and enums (e.g. `film_reviews/domain/take_tag.dart`) |
| `bloc/` or `presentation/state/` | Blocs and Cubits (`flutter_bloc` 9) |
| `views/` or `presentation/` | Screens and widgets |

Naming is not yet uniform: newer features (`film_reviews`, `debate`) use
`domain/` + `presentation/`, older ones (`home`, `find`) use `bloc/` + `views/`.
Follow the pattern already used inside the feature you touch.

## State management

- **flutter_bloc** everywhere. `AuthCubit` (`lib/core/auth/`) is the single source of truth
  for signed-in state; it mirrors the token into the static `Session` that `ApiConfig`
  reads. Only `AuthCubit` may write `Session.token`.
- `HomeBloc` (`lib/features/home/bloc/`) drives the home tabs. It is created per route in
  `main.dart` with `ApiHomeRepository` and `FakePointsGateway`.
- Feature cubits are created where their screen is pushed.

## Networking

- `ApiConfig.baseUrl` (`lib/core/api_config.dart`): `--dart-define=API_BASE_URL` wins;
  debug falls back to `http://127.0.0.1:8000`, release to the Cloudflare Worker in front of Render
  (`https://bfilm-api.chiheb-dhaouadi.workers.dev`; code in `edge/` of the backend).
- `ApiClient` (`lib/features/find/data/api_client.dart`) wraps `package:http`, adds the
  `Authorization: Token <key>` header, and reports HTTP 401 to `Session.reportUnauthorized`
  so `AuthCubit` drops back to guest.
- The app uses two generations of backend endpoints:
  - Legacy `/api/film/get_*` and `add_*` (home lists).
  - New REST `/api/lists/`, `/api/films/`, `/api/takes/`, `/api/social/`, `/api/articles/`,
    `/api/upcoming/`, `/api/account/`.
  The full endpoint list is in the backend repo: `docs/api.md`.

## Realtime

`lib/core/realtime/`, **off by default**: only builds with `--dart-define=REALTIME_ENABLED=true`
connect. The socket is held by a Cloudflare Worker (backend `realtime-worker/`), for
notifications and the inbox only.

- `RealtimeService` runs while signed in (`RealtimeAuthLink`, started in `main.dart`). Each
  connection asks `POST /api/realtime/ticket/` for the address and a 60 s ticket, sent in the
  first frame, never in the URL. It reconnects with backoff (1 s to 30 s) and drops a
  connection that does not answer a ping (every 25 s).
- Events carry ids and counts only; REST stays the source of truth.
- `RealtimeRefresher` re-fetches on matching events and after a reconnect. A screen that
  polls does so at its old interval while the socket is down and once a minute while it is up,
  because the backend drops an event it cannot publish.
- Tests use `FakeRealtime` (`test/core/realtime/fake_realtime.dart`).

## Navigation

Pages are opened with `Navigator.push` and `MaterialPageRoute`, anywhere. `AppRouter`
(`lib/core/routing/app_router.dart`) watches the navigators and keeps the browser's address and
history in step, so Back, Forward, refresh and shared links work on the web:

- Addresses live in `AppAddress`: `/`, `/explore`, `/inbox`, `/collections` (the shell's own
  pages), `/search`, `/challenges`, `/challenge/<key>`, `/notifications`, `/profile`, `/new-here`, `/our-story`, `/privacy`, `/film/<imdb id>`, `/take/<id>`,
  `/list/<id>`, `/person/<id>`, `/user/<id>`.
- **A new page gets an address by implementing `AddressedPage`** and being added to
  `pageForAddress` (`linked_pages.dart`). Nothing changes where it is opened. The widget must be
  what the route's `builder` returns. Pages without one still take one Back to leave.
- Each history entry stores the open pages. Back closes pages, so the one underneath keeps its
  scroll and input; Forward and direct links open them from `pageForAddress`.
- `HomeScreen` is the `PageHost`: it reports its tab and, on wide windows, the centre column's
  pages. Crossing 840 pt reopens the addressed pages in the other navigator.
- Back closes an open dialog or sheet first, and respects `PopScope` (unsaved drafts).

`AuthCubit.restore()` runs before the first frame. Signed-in people start at the address they
opened; on the web guests start on Home or the link they followed (`AppRouter.guestsRead`), and sign in
first only for account pages (`AppAddress.needsAccount`); native apps start at login. Closing login
(X) leaves a guest on Home. `Session.isGuest` is set by `AuthCubit`; an action that needs an
account starts with `if (Session.isGuest && !await signInFirst(context, reason)) return;`. Only login, onboarding and Home are named routes. `AngelBirdHost`
wraps every route through `MaterialApp.builder` so the hold-to-ask bird can appear anywhere.

The web build uses real paths (no `#`), so the host must serve `index.html` for unknown paths
(`wrangler.jsonc` does). Take links use `ApiConfig.webUrl` (`--dart-define=WEB_BASE_URL`).

Phones (`lib/features/home/views/widgets/calm/phone_bars.dart`): `PhoneTopBar` has the wordmark,
notifications and the profile (guests: Sign in); `PhoneNavBar` has Explore, Search, the bee,
Collections and Inbox. The bee opens `showPostSheet`: take (search, then the film's page), topic
(`CalmComposer(page: true)`), list or challenge.

### Adaptive layout (web and wide windows)

There is no Home page at any width: Explore is the front page (`/`; `/explore` still leads
there), and `HomeScreen` never builds the You tab. Every width has the same palette
(`AppPalette.calmLight` / `calmDark`); cards and pages fit themselves to the room they get.

The shell picks its chrome from the window width, never the platform
(`lib/core/layout/window_size.dart`, Material 3 size classes):

| Width | Class | Shell |
|---|---|---|
| < 600 | compact | `PhoneTopBar` (56 pt) and `PhoneNavBar` (62 pt) |
| 600–840 | medium | Same as compact |
| 840–1200 | expanded | Icon rail on the left (`DesktopSideNav`, 76 pt), no bottom bar; signed in, a top bar (`CalmTopBar`, 68 pt: search, light / dark, notifications, Post, profile) spans the window; Home has no wordmark row or tab bar (You / Inbox / Collections are side nav items) |
| ≥ 1200 | large / extra-large | Side nav with labels (244 pt); pages use the rest of the width, and Explore brings its own side column (`ExploreSide`) |

From 840 pt the centre column has its own `Navigator` (`HomeScreen._centerNav`): pages opened
from Home, Explore, the side nav or the rail (film, profile, notifications, search, chats) open
there, between the side nav and the rail. Code outside the column reaches it through
`CenterNavigatorScope.of(context)` (`lib/core/layout/center_navigator.dart`); code inside
uses `Navigator.of(context)` as usual. Named routes (`/`, login) need the root navigator
(`rootNavigator: true`). A `NavigatorObserver` tells the side nav which page is open so it
highlights the right item. Explore fills its column, so the mouse wheel works over the margins, and keeps its posts 798 pt wide (1184 with its side column, like the other pages: `PageWidth`), centred; other content keeps its readable width
(`tokens.maxContentWidth`, the inbox panes). The web build fills the browser window
(`web/index.html`); the old iPhone frame is gone. That page also gives phone browsers the app's
colour for their bars (from the `theme-color` Flutter writes), keeps `#app` inside the safe area,
which Flutter cannot see on the web, and stops iOS zooming in on text fields.

## Persistence on device

`shared_preferences` stores the auth token (`SharedPrefsAuthTokenStore`), the chosen locale
(`AppLocale`) and recent searches. There is no local database.

## Localization

`flutter gen-l10n` with ARB files in `lib/l10n/`: English (template), French,
German, Spanish, Portuguese (Brazil), Russian, Arabic, Japanese and Korean. The first in `l10n.yaml` is
for devices in any other language. Japanese and Korean letters are not in the bundled fonts: they come
from the device, or from Noto on the web. All user-facing strings go through `context.l10n`.

## Theme and design system

The wide signed-in Home and its shell use `HomeLook` (`lib/core/theme/home_look.dart`): warm
white or true black, soft greys, one sage accent, IBM Plex Sans. It is separate from `AppPalette`
until the look is approved for other screens. Its controls (`CalmTap`, `CalmPill` in
`features/home/views/widgets/calm/`) draw hover and keyboard focus. Motion there goes through
`calmMotion`, which runs on the web too and stops when the device asks for reduced motion.

`lib/core/theme/app_theme.dart` defines a single dark theme. Shared "game-like" widgets
live in `lib/core/widgets/` (`game_button`, `luxe_chip`, `avatar_frame`, `sage_nav_bar`).
Type, colour, button and page header rules: [brand.md](brand.md).

Page scale (web on computers): `PageScaleBinding` and `PageScaleQuery` draw the app as if the window
were about 2133 wide, whatever the screen, so everyone sees the same proportions. Text is not scaled
under .9 on ordinary screens or .68 on sharp ones. All sizes and pointer positions in the app are
those of the scaled window.

Font: IBM Plex Sans everywhere (`AppFonts`), for Latin and Cyrillic, with IBM Plex Sans Arabic
behind it for Arabic: four weights each, declared in `pubspec.yaml`. The older font
files in `assets/fonts/` are not declared, so they do not ship.

## Animations

`lottie` for the angel bird (`assets/angel_bird.json`), loading (`film_loading.json`),
`flamefire.json`, header sparkles/XP star/arrow, profile frames (`assets/lottie/frame_*.json`)
and badges (`assets/lottie/badge_*.json`). `header_bell.json`, `header_pulse.json` and
`assets/arrow.json` are bundled but not referenced from current code.

## Google sign-in

`lib/account/data/google_auth.dart` asks Google for an ID token (`google_sign_in`; Firebase Auth
is not used), `LoginBLoc` sends it to `POST /api/account/google`, and the answer is the usual
session token for `AuthCubit`. On the web only Google's own rendered button can start it.
The OAuth clients live in the `firemovies-d3c6b` Google Cloud project:

- **iOS**: client id in `google_auth.dart`, reversed as a URL scheme in `ios/Runner/Info.plist`.
- **Web**: every origin must be listed under the web client's Authorized JavaScript origins
  (`https://bfilm.app`; for local runs `http://localhost` and
  `http://localhost:<port>`, with `flutter run --web-port <port>`).
- **Android**: the SHA-1 of every signing key (debug, release, Play) must be added to the
  Android app in Firebase. Without it Google closes the chooser as if it was cancelled.

## Captcha (Cloudflare Turnstile)

Sign-up and email sign-in send a Turnstile token as `captcha_token` (#48, backend #72). Google
sign-in does not. Code in `lib/account/captcha/`:

- `web/captcha.html` runs the widget and is hosted with the web app. On the web it is an iframe; iOS,
  Android and macOS open `<ApiConfig.webUrl>/captcha.html` in a web view, since Turnstile only runs
  on a page of a site listed for the widget. **Deploy the web app before releasing the others.**
- `Captcha` holds one single-use token for the action being done (`login`, `register`). `LoginBLoc`
  takes it when the form is sent, waits up to 20 seconds if it is not there yet, and starts a new
  check after every refusal. The box only shows when Cloudflare asks for a click.
- Release builds use BFilm's site key, which is public (`captcha.dart`). Debug runs have no captcha.
  `--dart-define=TURNSTILE_SITE_KEY=...` overrides both; empty turns it off. The key only works on
  `bfilm.app`, so a release build served from localhost needs a test key (`.env.example`).
- The backend refuses email sign-in without a token once it has the secret key. Windows and Linux
  have no web view and send no token.
- The widget is in the Cloudflare dashboard under Turnstile (mode Managed, hostname `bfilm.app`). A
  new address for the web app must be added there first.

## Web hosting

`https://bfilm.app` is the Cloudflare Worker `bfilm-web`: static files (`wrangler.jsonc`), so
visits are free and unlimited, and one helper, `cloudflare/web.js`, for `/logos/<file>.png`: streaming
service logos, whose own host blocks web apps. Only `/logos/` counts as Worker requests. Cache rules are in `web/_headers`; unknown addresses open
`index.html`. Limits on the free plan: 25 MiB a file, 20,000 files.
`www.bfilm.app` redirects there through a second small Worker, `bfilm-www` (`tool/www_redirect/`).

```bash
flutter build web --release
npx wrangler deploy        # needs `npx wrangler login` once
```

## BFilm Pro (Paddle)

`features/pro` sells Pro on the web. `GET /api/billing/me` says whether the person has it and, if
not, gives Paddle's client token, the price ids and a signed reference to the account.
`data/paddle_checkout_web.dart` loads Paddle.js on the first upgrade and opens its overlay. The
app never decides who is Pro: it asks the server, which learns it from Paddle's signed webhook.
Outside the web there is no checkout (the app stores require their own purchases).

## Firebase

`firebase_core`, `firebase_auth`, `firebase_database` and `cloud_firestore` are dependencies
and `lib/firebase_options.dart` is generated, but **`Firebase.initializeApp` is never called**.
Firebase used to host the web build. Its old address,
`firemovies-d3c6b.web.app`, only redirects to the same page on `bfilm.app` (`firebase.json`,
`tool/firebase_redirect/`): never publish the app there again, or the redirect is gone. The SDKs add a large Swift Package
graph to iOS builds. Tracked as tech debt.

## Legacy code

`lib/home/` (`HomeBLoc`, `Top_5_moviesState`, old pages) is not imported by anything
outside itself, and is the source of most analyzer warnings. Do not extend it.

## Brand

People see **BFilm**; the code keeps older names (`film_wise_mobile`, `FilmsageHeader`, the
Firebase project). `lib/core/widgets/brand.dart` has the name, the living logo and the bee
loader, drawn from `assets/lottie/bfilm_*.json` (dark and light). `web/index.html` plays the
same loader with `web/brand/lottie.min.js` until Flutter draws its first frame. Tests switch
the motion off in `test/flutter_test_config.dart`, because a loop never settles.

## Choices kept on the device

Device-only choices are `ValueNotifier`s over SharedPreferences, loaded in `main.dart`:
`AppLocale`, `AppThemeMode` and `ShowSpoilers`. A widget that covers spoilers mixes in
`FollowsShowSpoilers`.

## Colours on wide windows

From 840 pt `AppThemeMode.paletteFor(..., wide: true)` picks `AppPalette.calmDark` or
`calmLight`, so everything that paints with `AppColors`, `LuxeColors`, `GameColors` or
`ProfileColors` takes the calm look without knowing about it. `MyApp` swaps the palette when the
window crosses that width. The values match `HomeLook`; change both together
(`test/core/theme/app_palette_test.dart` checks it). `AppPalette.current.font` is the text font.
Use `showAppSheet` instead of `showModalBottomSheet`: a bottom sheet on phones, a centred panel on
wide windows, or with `menu: true` a small menu at the click.

## Sign-in promo

`LoginPromo` draws the words and buttons; `PromoStage` draws the picture and has two versions behind a
conditional import. On the web it is an iframe with `web/promo/index.html` (three.js r160, kept in the
repository, no other host is contacted), which talks to the app with `postMessage`; the messages are
listed at the top of `web/promo/promo.js`. The apps play `assets/promo/login_promo.mp4`, a recording of
one loop of that page at 1200x780 and 24 fps. After changing `promo.js`, run
`node tool/promo_record/record.js` (macOS) so both stay the same. The order and number of `PromoScene`
must match the scenes in `promo.js`, and `_between` in `login_promo.dart` the free width between its
film strips. The picture holds no words, so nothing in it needs translating.

## Bee pictures

`BeeFace` is the flat bee of the logo. `BeePortrait` is the 3D one for profile pictures: transparent
layers from `assets/bee/` (`bee_*`, `mood_*`, `wear_*`, one shared 640 px square) over a gradient that
Flutter paints. `tool/bee_layers/` draws the layers with the same shapes as the promo: run
`python3 tool/bee_layers/serve.py`, open the page and call `save()` in the console. A new outfit needs
its layer, a `BeeProp` value and its name in `beePropName` in every ARB file.
