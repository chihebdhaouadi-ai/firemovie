import 'dart:convert';

import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/find/data/api_client.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/home/data/home_repository.dart';
import 'package:film_wise_mobile/features/profile/data/challenge_repository.dart';
import 'package:film_wise_mobile/features/profile/data/profile_repository.dart';
import 'package:film_wise_mobile/features/profile/views/challenges_screen.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/watch_challenge_card.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

WatchChallenge _challenge(
  String key, {
  int watched = 0,
  int total = 3,
  bool joined = false,
  int participants = 0,
  int recentJoins = 0,
  List<String> films = const [],
}) =>
    WatchChallenge(
      key: key,
      frame: '${key}_frame',
      total: total,
      watched: watched,
      joined: joined,
      completed: watched == total,
      participants: participants,
      recentJoins: recentJoins,
      films: [
        for (final (i, title) in films.indexed)
          ChallengeFilm(filmId: '$key$i', title: title),
      ],
    );

final _batman = _challenge(
  'batman',
  watched: 3,
  participants: 5,
  recentJoins: 1,
  films: ['The Dark Knight'],
);
final _wizarding = _challenge(
  'wizarding',
  watched: 1,
  joined: true,
  participants: 2,
  recentJoins: 2,
  films: ['Chamber of Secrets'],
);
final _hunger = _challenge('hunger_games', films: ['Mockingjay']);
final _all = [_batman, _wizarding, _hunger];

Map<String, dynamic> _json(WatchChallenge c) => {
      'key': c.key,
      'frame': c.frame,
      'total': c.total,
      'watched': c.watched,
      'joined': c.joined,
      'completed': c.completed,
      'participants': c.participants,
      'recent_joins': c.recentJoins,
      'films': [
        for (final f in c.films) {'film_id': f.filmId, 'title': f.title},
      ],
    };

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  List<String> keys(ChallengeFilter filter, [String query = '']) => [
        for (final c
            in filterChallenges(_all, l10n: l10n, filter: filter, query: query))
          c.key,
      ];

  group('filterChallenges', () {
    test('splits by progress', () {
      expect(
          keys(ChallengeFilter.all), ['batman', 'wizarding', 'hunger_games']);
      expect(keys(ChallengeFilter.completed), ['batman']);
      expect(keys(ChallengeFilter.inProgress), ['wizarding']);
      expect(keys(ChallengeFilter.notStarted), ['hunger_games']);
    });

    test('trending sorts by joins this week, then all time', () {
      expect(keys(ChallengeFilter.trending),
          ['wizarding', 'batman', 'hunger_games']);
    });

    test('search matches titles and films, ignoring case', () {
      expect(keys(ChallengeFilter.all, 'MOCKING'), ['hunger_games']);
      expect(
        keys(ChallengeFilter.all,
            challengeCopy(l10n, 'batman').title.substring(0, 4)),
        contains('batman'),
      );
      expect(keys(ChallengeFilter.completed, 'mockingjay'), isEmpty);
    });

    test('reads participant counts from the API', () {
      final parsed = WatchChallenge.fromJson(_json(_wizarding));
      expect((parsed.participants, parsed.recentJoins), (2, 2));
      expect(parsed.inProgress, isTrue);
    });
  });

  Future<List<String>> pumpPage(
    WidgetTester tester, {
    Size size = const Size(1200, 2400),
    _FakeHome? home,
    Map<String, dynamic> Function(String key)? challengeAfter,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final paths = <String>[];
    final client = MockClient((request) async {
      paths.add(request.url.path);
      final path = request.url.path;
      final Object body;
      if (path == '/api/challenges/') {
        body = {
          'data': [for (final c in _all) _json(c)],
        };
      } else if (path.startsWith('/api/challenges/')) {
        final key = path.split('/')[3];
        body = challengeAfter?.call(key) ??
            _json(_all.firstWhere((c) => c.key == key));
      } else {
        body = {'id': 1, 'username': 'sam', 'equipped_frame': 'bronze'};
      }
      return http.Response(jsonEncode(body), 200,
          headers: {'content-type': 'application/json'});
    });

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ChallengesScreen(
        repository: ChallengeRepository(client: ApiClient(httpClient: client)),
        profiles: ProfileRepository(client: ApiClient(httpClient: client)),
        home: home ?? _FakeHome(),
      ),
    ));
    await tester.pumpAndSettle();
    return paths;
  }

  testWidgets('groups: featured in-progress card, new, then completed',
      (tester) async {
    await pumpPage(tester);

    expect(
        find.byKey(const ValueKey('challenge-hero-wizarding')), findsOneWidget);
    expect(find.byKey(const ValueKey('challenge-row-hunger_games')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('challenge-row-batman')), findsOneWidget);
    expect(find.text(l10n.challengesGroupNew), findsOneWidget);
    // "Completed" is both a filter and a group title.
    expect(find.text(l10n.challengesFilterCompleted), findsNWidgets(2));

    // The hero sits above the other groups.
    final hero = tester
        .getTopLeft(find.byKey(const ValueKey('challenge-hero-wizarding')));
    final fresh = tester
        .getTopLeft(find.byKey(const ValueKey('challenge-row-hunger_games')));
    final done =
        tester.getTopLeft(find.byKey(const ValueKey('challenge-row-batman')));
    expect(hero.dy, lessThan(fresh.dy));
    expect(fresh.dy, lessThan(done.dy));

    // Each step has its own button.
    expect(find.text(l10n.challengesContinueWith('Chamber of Secrets')),
        findsOneWidget);
    expect(find.text(l10n.challengeStart), findsOneWidget);
    expect(find.text(l10n.challengesEquipNamed(l10n.frameGothamTitle)),
        findsOneWidget);
  });

  testWidgets('search and filters narrow the list', (tester) async {
    await pumpPage(tester);
    Finder items() => find.byWidgetPredicate((w) =>
        w.key is ValueKey<String> &&
        RegExp(r'^challenge-(hero|row)-')
            .hasMatch((w.key! as ValueKey<String>).value));

    expect(items(), findsNWidgets(3));

    await tester.tap(find.byKey(const ValueKey('challenges-filter-completed')));
    await tester.pump();
    expect(items(), findsOneWidget);

    await tester.enterText(
        find.byKey(const Key('challenges-search')), 'mockingjay');
    await tester.pump();
    expect(items(), findsNothing);
    expect(find.byKey(const Key('challenges-empty')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('challenges-filter-all')));
    await tester.pump();
    expect(items(), findsOneWidget);

    // Trending: one flat list, most joined this week first, no groups.
    await tester.enterText(find.byKey(const Key('challenges-search')), '');
    await tester.tap(find.byKey(const ValueKey('challenges-filter-trending')));
    await tester.pump();
    expect(find.text(l10n.challengesGroupNew), findsNothing);
    expect(find.text(l10n.challengesJoinedThisWeek(2)), findsOneWidget);
  });

  testWidgets('tapping a poster marks it watched, and Undo takes it back',
      (tester) async {
    final home = _FakeHome();
    await pumpPage(tester, home: home);

    await tester
        .tap(find.byKey(const ValueKey('challenge-poster-hunger_games0')));
    await tester.pumpAndSettle();

    expect(home.calls, ['add watched hunger_games0']);
    expect(
        find.text(l10n.challengesMarkedWatched('Mockingjay')), findsOneWidget);

    await tester.tap(find.text(l10n.challengesUndo));
    await tester.pumpAndSettle();
    expect(home.calls,
        ['add watched hunger_games0', 'remove watched hunger_games0']);
  });

  testWidgets('a failed save puts the poster back and says so', (tester) async {
    final home = _FakeHome(fail: true);
    await pumpPage(tester, home: home);

    await tester
        .tap(find.byKey(const ValueKey('challenge-poster-hunger_games0')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.challengesMarkFailed), findsOneWidget);
    // Still not started: Start stays.
    expect(find.byKey(const ValueKey('challenge-row-hunger_games')),
        findsOneWidget);
    expect(find.text(l10n.challengeStart), findsOneWidget);
  });

  testWidgets('watching the last film says the frame is unlocked',
      (tester) async {
    await pumpPage(
      tester,
      challengeAfter: (key) => {
        ..._json(_wizarding),
        'watched': 3,
        'completed': true,
        'films': [
          {
            'film_id': 'wizarding0',
            'title': 'Chamber of Secrets',
            'watched': true
          },
        ],
      },
    );

    await tester.tap(find.byKey(const ValueKey('challenge-poster-wizarding0')));
    await tester.pumpAndSettle();
    expect(
        find.text(l10n.challengesFrameUnlockedNamed(l10n.frameWizardingTitle)),
        findsOneWidget);
  });

  testWidgets('phone width: no overflow, the button drops under the text',
      (tester) async {
    await pumpPage(tester, size: const Size(375, 1600));
    expect(tester.takeException(), isNull);
    final start = tester.getRect(find.text(l10n.challengeStart));
    final title = tester.getRect(find.text(l10n.challengeHungerGamesTitle));
    expect(start.top, greaterThan(title.bottom));
  });
}

class _FakeHome implements HomeRepository {
  _FakeHome({this.fail = false});

  final bool fail;
  final calls = <String>[];

  @override
  Future<void> add(HomeList list, Film film) async {
    if (fail) throw const HomeDataException('down');
    calls.add('add ${list.name} ${film.imdbId}');
  }

  @override
  Future<void> remove(HomeList list, Film film) async {
    if (fail) throw const HomeDataException('down');
    calls.add('remove ${list.name} ${film.imdbId}');
  }

  @override
  Future<List<Film>> fetch(HomeList list) async => const [];

  @override
  Future<List<FeedItem>> fetchFeed(List<Film> films) async => const [];
}
