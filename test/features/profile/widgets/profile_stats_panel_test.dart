import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/topic_vote.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list_repository.dart';
import 'package:film_wise_mobile/features/profile/data/watching_summary.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/profile_stats_panel.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../profile_stats_test.dart' show listOf, takeOn;

final _en = lookupAppLocalizations(const Locale('en'));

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

class _Watching implements WatchingSummaryRepository {
  bool fail = true;

  @override
  Future<WatchingSummary> fetch() async =>
      fail ? throw Exception('offline') : _summary;
}

/// As the server sends it.
final _summary = WatchingSummary.fromJson({
  'watched': 48,
  'known': 46,
  'minutes': 5820,
  'waiting': 58,
  'genres': [
    {'name': 'Drama', 'films': 20},
    {'name': 'Crime', 'films': 11},
  ],
  'directors': [
    {'name': 'Michael Mann', 'films': 4},
    {'name': 'Someone With A Very Long Name Indeed', 'films': 1},
  ],
  'decades': [
    for (var decade = 1920; decade <= 2020; decade += 10)
      {'decade': decade, 'films': decade == 1930 ? 0 : (decade - 1900) ~/ 10},
  ],
  'longest': {
    'film_id': 'tt1',
    'title': 'The Longest Film With A Long Name',
    'year': 1995,
    'runtime': 240,
    'poster_url': null,
  },
  'shortest': null,
  'oldest': {'film_id': 'tt2', 'title': 'The Oldest', 'year': 1921},
  'newest': {'film_id': 'tt3', 'title': 'The Newest', 'year': 2025},
});

Future<void> _pump(
  WidgetTester tester, {
  WatchingSummaryRepository? watching,
  bool failPosts = false,
  double width = 1000,
  Locale? locale,
}) async {
  tester.view.physicalSize = Size(width, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.dark(),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ProfileStatsPanel(
          reviews: _Reviews([
            takeOn(1, DateTime(2026), topicVotes: {TopicVote.like: 5}),
            takeOn(2, DateTime(2026), comments: 2),
          ], fail: failPosts),
          movieLists: FakeMovieListRepository(mine: [
            listOf(1, 'Sci-fi night', ['tt1', 'tt7'])
          ]),
          watching: watching ?? FakeWatchingSummaryRepository(_summary),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('says what the films add up to', (tester) async {
    await _pump(tester);
    expect(find.text('${_en.statsSeen(48)} ${_en.statsHours(97)}'),
        findsOneWidget);
    expect(find.text(_en.statsWaiting(58)), findsOneWidget);
    // Two films have no details yet, and it says so.
    expect(find.text(_en.statsKnown(46, 48)), findsOneWidget);
    expect(find.text('Michael Mann'), findsOneWidget);
    expect(find.text('240 min'), findsOneWidget);
    expect(find.text('1921'), findsOneWidget);
    expect(find.text(_en.statsShortest), findsNothing);
  });

  testWidgets('longer bars for more films', (tester) async {
    await _pump(tester);
    double bar(String name) => tester
        .getSize(find.descendant(
            of: find
                .ancestor(of: find.text(name), matching: find.byType(Row))
                .first,
            matching: find.byType(FractionallySizedBox)))
        .width;
    expect(bar('Drama'), greaterThan(bar('Crime')));
  });

  testWidgets('without the posts the films still show', (tester) async {
    await _pump(tester, failPosts: true);
    expect(find.byKey(const ValueKey('stats-genres')), findsOneWidget);
    expect(find.text(_en.profileStatReviews), findsNothing);
    expect(find.text(_en.profileStatsCollections), findsOneWidget);
  });

  testWidgets('nothing watched yet', (tester) async {
    await _pump(tester, watching: FakeWatchingSummaryRepository());
    expect(find.text(_en.profileStatsNoWatching), findsOneWidget);
    expect(find.byKey(const ValueKey('stats-genres')), findsNothing);
  });

  testWidgets('can be tried again', (tester) async {
    final watching = _Watching();
    await _pump(tester, watching: watching);
    expect(find.text(_en.profileStatsLoadFailed), findsOneWidget);
    watching.fail = false;
    await tester.tap(find.text(_en.findErrorRetry));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('profile-stats')), findsOneWidget);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    for (final width in [340.0, 800.0, 1200.0]) {
      testWidgets('fits $width wide in $locale', (tester) async {
        await _pump(tester, width: width, locale: locale);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
