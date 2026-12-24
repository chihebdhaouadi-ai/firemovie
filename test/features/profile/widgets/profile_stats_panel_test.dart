import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/topic_vote.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list_repository.dart';
import 'package:film_wise_mobile/features/popular/data/popular_film.dart';
import 'package:film_wise_mobile/features/popular/data/popular_repository.dart';
import 'package:film_wise_mobile/features/profile/data/film_history_repository.dart';
import 'package:film_wise_mobile/features/profile/data/inbox_insights_waitlist.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/profile_stats_panel.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../profile_stats_test.dart' show listOf, takeOn;

final _en = lookupAppLocalizations(const Locale('en'));
final _now = DateTime(2026, 12, 20, 18);

class _Reviews implements ReviewRepository {
  _Reviews(this.items, {this.fail = false});

  final List<FeedItem> items;
  final bool fail;

  @override
  Future<List<FeedItem>> fetchMyTakes() async {
    if (fail) throw Exception('offline');
    return items;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Popular implements PopularRepository {
  @override
  Future<List<PopularFilm>> fetchWithFriends() async => const [];

  _Popular(this.films, {this.fail = false});

  final List<PopularFilm> films;
  final bool fail;

  @override
  Future<List<PopularFilm>> fetchThisWeek() async {
    if (fail) throw Exception('offline');
    return films;
  }
}

/// The list endpoint carries no films; only the detail does.
class _Lists extends FakeMovieListRepository {
  _Lists(this.full)
      : super(mine: [
          for (final list in full)
            MovieList(
              id: list.id,
              name: list.name,
              owner: list.owner,
              isMine: true,
              filmCount: list.filmCount,
              likes: list.likes,
              saves: list.saves,
            ),
        ]);

  final List<MovieList> full;

  @override
  Future<MovieList> fetchList(int id) async =>
      full.firstWhere((list) => list.id == id);
}

Future<void> _pump(
  WidgetTester tester, {
  required ReviewRepository reviews,
  PopularRepository? popular,
  InboxInsightsWaitlist? waitlist,
  List<MovieList> lists = const [],
  FilmHistory history = const FilmHistory(),
  double width = 800,
  Locale? locale,
}) async {
  tester.view.physicalSize = Size(width, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: ProfileStatsPanel(
            reviews: reviews,
            movieLists: _Lists(lists),
            popular: popular ?? _Popular(const []),
            history: FakeFilmHistoryRepository(history),
            waitlist: waitlist ?? FakeInboxInsightsWaitlist(),
            now: () => _now,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the week, takes and what is trending in collections',
      (tester) async {
    await _pump(
      tester,
      reviews: _Reviews([
        takeOn(1, _now, topicVotes: {TopicVote.like: 5}),
        takeOn(2, _now.subtract(const Duration(days: 2)),
            topicVotes: {TopicVote.like: 1, TopicVote.dislike: 1}, comments: 2),
      ]),
      lists: [
        listOf(1, 'Sci-fi night', ['tt1', 'tt7']),
      ],
      popular: _Popular(const [
        PopularFilm(filmId: 'tt7', title: 'Film tt7', adds: 12),
      ]),
    );

    expect(
      find.text('${_en.profileStatsWeekTakes(2)} '
          '${_en.profileStatsWeekReactions(7)}'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('profile-stats-most-reacted')),
        findsOneWidget);
    expect(find.text(_en.profileStatsReactionCount(5)), findsOneWidget);
    // The film came from the collection's detail, not the list endpoint.
    expect(find.text(_en.profileStatsTrendingTop), findsOneWidget);
    expect(find.text(_en.profileStatsAddsThisWeek(12)), findsOneWidget);
    expect(find.text(_en.profileStatsInCollection('Sci-fi night')),
        findsOneWidget);
  });

  testWidgets('every part is its own section, with watching', (tester) async {
    await _pump(
      tester,
      reviews: _Reviews([takeOn(1, _now)]),
      history: FilmHistory(
        watched: [
          DatedFilm(
              film: const Film(imdbId: 'tt1', title: 'Heat'),
              addedAt: _now.subtract(const Duration(days: 1))),
          DatedFilm(
              film: const Film(imdbId: 'tt2', title: 'Alien'),
              addedAt: _now.subtract(const Duration(days: 60))),
        ],
        watchlist: [
          DatedFilm(
              film: const Film(imdbId: 'tt3', title: 'Dune'),
              addedAt: _now.subtract(const Duration(days: 200))),
        ],
        top5: const [
          Film(imdbId: 'tt1', title: 'Heat'),
          Film(imdbId: 'tt2', title: 'Alien'),
        ],
      ),
    );

    for (final key in ['watching', 'takes', 'favourites', 'inbox']) {
      expect(find.byKey(ValueKey('profile-stats-$key')), findsOneWidget,
          reason: key);
    }
    expect(find.text(_en.profileStatsWatchingTitle), findsOneWidget);
    expect(find.text(_en.profileStatsWatchlistBalance(2, 1)), findsOneWidget);
    expect(
        find.text(_en.profileStatsWatchlistAddedThisWeek(0)), findsOneWidget);
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('profile-stats-last-watched')),
            matching: find.text('Heat')),
        findsOneWidget);
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('profile-stats-waiting-longest')),
            matching: find.text('Dune')),
        findsOneWidget);
  });

  testWidgets('empty profile explains what will show', (tester) async {
    await _pump(tester, reviews: _Reviews(const []));

    expect(
        find.text('${_en.profileStatsWeekTakes(0)} '
            '${_en.profileStatsWeekEmpty}'),
        findsOneWidget);
    expect(find.text(_en.profileStatsNoTakes), findsOneWidget);
    expect(find.text(_en.profileStatsNoCollections), findsOneWidget);
    expect(find.text(_en.profileStatsNoWatching), findsOneWidget);
  });

  testWidgets('popular films failing still shows the rest', (tester) async {
    await _pump(
      tester,
      reviews: _Reviews([takeOn(1, _now)]),
      lists: [
        listOf(1, 'A', ['tt1'])
      ],
      popular: _Popular(const [], fail: true),
    );

    expect(find.text(_en.profileStatsTrendingNone), findsOneWidget);
    expect(find.text(_en.profileStatsLoadFailed), findsNothing);
  });

  testWidgets('a failed load says so and retries', (tester) async {
    await _pump(tester, reviews: _Reviews(const [], fail: true));

    expect(find.text(_en.profileStatsLoadFailed), findsOneWidget);
    expect(find.text(_en.findErrorRetry), findsOneWidget);
  });

  testWidgets('requesting inbox insights early access is remembered',
      (tester) async {
    final waitlist = FakeInboxInsightsWaitlist();
    await _pump(tester, reviews: _Reviews(const []), waitlist: waitlist);

    expect(find.text(_en.profileStatsInboxSoon), findsOneWidget);
    await tester.tap(find.text(_en.profileStatsInboxRequest));
    await tester.pumpAndSettle();

    expect(waitlist.requested, isTrue);
    expect(find.text(_en.profileStatsInboxRequested), findsOneWidget);
    expect(find.text(_en.profileStatsInboxRequest), findsNothing);
  });

  testWidgets('already on the list shows that straight away', (tester) async {
    await _pump(
      tester,
      reviews: _Reviews(const []),
      waitlist: FakeInboxInsightsWaitlist(requested: true),
    );

    expect(find.text(_en.profileStatsInboxRequested), findsOneWidget);
  });

  for (final (width, language) in [
    (320.0, 'fr'),
    (390.0, 'ar'),
    (1100.0, 'ru')
  ]) {
    testWidgets('fits $width in $language', (tester) async {
      await _pump(
        tester,
        width: width,
        locale: Locale(language),
        reviews: _Reviews([
          takeOn(1, _now, topicVotes: {TopicVote.like: 5}, comments: 2),
        ]),
        lists: [
          listOf(1, 'Sci-fi night with a long name', ['tt1', 'tt7', 'tt8']),
          listOf(2, 'Short', ['tt1']),
        ],
        popular: _Popular(const [
          PopularFilm(filmId: 'tt7', title: 'Film tt7', adds: 12),
          PopularFilm(filmId: 'tt8', title: 'Film tt8', adds: 3),
        ]),
        history: FilmHistory(
          watched: [
            DatedFilm(
                film: const Film(imdbId: 'tt1', title: 'Heat'), addedAt: _now),
          ],
          watchlist: [
            DatedFilm(
                film: const Film(imdbId: 'tt3', title: 'Dune'), addedAt: _now),
          ],
        ),
      );
      expect(tester.takeException(), isNull);

      // And with nothing to show yet.
      await tester.pumpWidget(const SizedBox());
      await _pump(tester,
          width: width, locale: Locale(language), reviews: _Reviews(const []));
      expect(tester.takeException(), isNull);
    });
  }
}
