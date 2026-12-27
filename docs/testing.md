# Testing

## How to run

```bash
flutter analyze
flutter test                         # all tests, about 11 minutes locally
flutter test test/features/find      # one folder
```

Tests mirror `lib/` under `test/`. Use the `Fake*` repositories or `mocktail`; never hit
the network.

## Baseline (2026-11-21, Flutter 3.47.1, macOS)

Do not make these numbers worse. When you fix tests, update this table in the same PR.

| Check | Result |
|---|---|
| `flutter analyze` | 511 issues: **0 errors** (2026-12-24) |
| `flutter test` | **1110 passed, 22 failed** on 2026-12-27 (one more, the grouping test in `social_screens_test.dart`, fails when run between 00:00 and 03:00: it expects "3h" ago to be today) without `zz_probe_home_gated_test.dart`, which hangs at "loading shows poster-shaped skeletons" (it did before #18 too). The same 22 fail without the #18 to #42 changes. A full disk leaves empty fonts in `build/unit_test_assets` ("Unable to load asset"): free space and delete that folder. Run one `flutter test` at a time per checkout: parallel runs corrupt `build/unit_test_assets` (per-file table below not yet refreshed) |

### Failing tests by file

| File | Failures |
|---|---|
| `test/features/home/zz_probe_home_gated_test.dart` | 19 (includes golden at 360x800) |
| `test/features/profile/profile_screen_test.dart` | 11 |
| `test/features/film_reviews/review_section_test.dart` | 9 |
| `test/features/social/social_screens_test.dart` | 3 (movie suggestions) |
| `test/features/angel_bird/angel_bird_host_test.dart` | 3 |
| `test/features/debate/debate_flow_test.dart` | 2 |
| `test/features/angel_bird/review_hold_test.dart` | 2 |
| `test/features/home/home_screen_test.dart` | 1 |
| `test/features/find/film_detail_screen_test.dart` | 1 (new: "sharing a take posts it and hides the box" — the POST to `/takes/` is not seen) |

### Causes found

- **`pumpAndSettle timed out`** (28 occurrences): screens now run looping Lottie or
  repeating animations, so the tree never settles. Use `pump(duration)` or disable
  animations in tests.
- **Stale finders** after the redesigns: e.g. `FilledButton` ancestors of "Tap to …" and
  "Yes, …", "react" and "let's debate" buttons, duplicate "FILMSAGE" / "Changed my mind"
  texts.
- **`UnimplementedError` in `TrendingTopicsSection`**: a test fake does not implement a
  method the section now calls.
- **`RenderFlex overflowed by 27 pixels on the right`** (5 occurrences): a real layout
  overflow on small screens. Worth fixing in the app, not only the test.
- **Golden** at 360x800 differs; goldens are platform-dependent and will also differ on the
  Linux CI runner.

## Backend

See the backend repo: 240 tests, all passing on 2026-11-16.

## CI

`.github/workflows/tests.yml` runs `flutter analyze --no-fatal-infos --no-fatal-warnings`
and `flutter test` on Ubuntu for every push to `main` and every pull request. It is red
until the baseline above is fixed, so it is not yet a required check on `main`.
