import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/profile/data/challenge_repository.dart';
import 'package:film_wise_mobile/features/profile/views/challenges_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/challenge_search.dart';
import 'package:film_wise_mobile/features/social/data/social_models.dart';
import 'package:film_wise_mobile/features/social/data/social_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'challenge_fakes.dart';

final _going = challenge('c1', name: 'Heist month', watched: 1, joined: true);
final _mine = challenge('c2',
    name: 'My noir',
    mine: true,
    joined: true,
    private: true,
    films: const [
      'Laura',
      'Gilda',
    ]);
final _invited = challenge('c3', name: 'Sunday films', invited: true);
final _done = challenge('batman',
    watched: 1, frame: 'gotham', films: const ['The Dark Knight']);
final _frame =
    challenge('hunger_games', frame: 'tribute', films: const ['Mockingjay']);
final _public = challenge('c4', name: 'Minds that bend');

class _Social extends Mock implements SocialRepository {}

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  late MockChallenges repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repository = MockChallenges();
    when(repository.fetchAll).thenAnswer((_) async => [_done, _frame]);
    when(repository.fetchMine)
        .thenAnswer((_) async => [_going, _mine, _invited]);
    when(() => repository.browse(any())).thenAnswer((_) async => [_public]);
    when(repository.browse).thenAnswer((_) async => [_public]);
    when(repository.activity).thenAnswer((_) async => [
          ChallengeEvent(
            kind: ChallengeEventKind.watched,
            user: bo,
            challenge: 'c1',
            challengeName: 'Heist month',
            film: 'Ronin',
            at: DateTime.now().subtract(const Duration(hours: 2)),
          ),
        ]);
    when(() => repository.fetch(any())).thenAnswer((_) async => _going);
    when(() => repository.members(any())).thenAnswer((_) async => const []);
    when(() => repository.activity(any())).thenAnswer((_) async => const []);
    when(repository.activity).thenAnswer((_) async => [
          const ChallengeEvent(
            kind: ChallengeEventKind.watched,
            user: bo,
            challenge: 'c1',
            challengeName: 'Heist month',
            film: 'Ronin',
          ),
        ]);
  });

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(1200, 3000),
    Locale locale = const Locale('en'),
    SocialRepository? social,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ChallengesScreen(
          repository: repository, home: FakeHome(), social: social),
    ));
    await tester.pumpAndSettle();
  }

  Finder card(String key) => find.byKey(ValueKey('challenge-$key'));
  Finder cards() => find.byWidgetPredicate((w) =>
      w.key is ValueKey<String> &&
      RegExp(r'^challenge-(c\d|batman|hunger_games)$')
          .hasMatch((w.key! as ValueKey<String>).value));

  testWidgets('invitations, yours, the other sagas, then finished',
      (tester) async {
    await pump(tester);
    double top(String key) => tester.getTopLeft(card(key)).dy;
    expect(top('c3'), lessThan(top('c1')));
    expect(top('c1'), lessThan(top('hunger_games')));
    expect(top('hunger_games'), lessThan(top('batman')));
    // Other people's stay out, and no card names a frame.
    expect(card('c4'), findsNothing);
    verifyNever(() => repository.browse(any()));
    expect(find.text(l10n.challengeWins(l10n.frameTributeTitle)), findsNothing);
    // The next film of one you are in.
    expect(find.text(l10n.challengeNext('Ronin')), findsOneWidget);
    // What others did.
    expect(find.text(l10n.challengeEventWatched('bo_films', 'Ronin')),
        findsOneWidget);
  });

  testWidgets('the filters', (tester) async {
    await pump(tester);
    Future<void> choose(ChallengeFilter filter) async {
      await tester
          .tap(find.byKey(ValueKey('challenges-filter-${filter.name}')));
      await tester.pumpAndSettle();
    }

    // No tab for a kind the server does not have.
    expect(
        find.byKey(const ValueKey('challenges-filter-actors')), findsNothing);
    await choose(ChallengeFilter.joined);
    expect(cards(), findsNWidgets(2));
    await choose(ChallengeFilter.completed);
    expect(cards(), findsOneWidget);
    expect(card('batman'), findsOneWidget);
  });

  testWidgets('actors, directors, studios and films apart', (tester) async {
    WatchChallenge of(String key, String group) => WatchChallenge(
        key: key,
        name: key,
        group: group,
        total: 3,
        watched: 0,
        joined: false,
        completed: false);
    when(repository.fetchAll).thenAnswer((_) async => [
          of('saw', 'horror'),
          of('tarantino', 'directors'),
          of('hanks', 'actors'),
          of('a24', 'studios'),
        ]);
    when(repository.fetchMine).thenAnswer((_) async => const []);
    await pump(tester);
    // Directors do not wait at the end of the page.
    expect(tester.getRect(card('tarantino')).top,
        lessThan(tester.getRect(card('saw')).top));
    for (final (filter, key) in const [
      (ChallengeFilter.films, 'saw'),
      (ChallengeFilter.actors, 'hanks'),
      (ChallengeFilter.directors, 'tarantino'),
      (ChallengeFilter.studios, 'a24'),
    ]) {
      await tester
          .tap(find.byKey(ValueKey('challenges-filter-${filter.name}')));
      await tester.pumpAndSettle();
      for (final other in ['saw', 'hanks', 'tarantino', 'a24']) {
        expect(card(other), other == key ? findsOneWidget : findsNothing,
            reason: '${filter.name} $other');
      }
    }
  });

  final field = find.byKey(const Key('challenges-search'));
  final panel = find.byKey(const Key('challenge-suggestions'));
  Finder offer(String key) => find.byKey(ValueKey('challenge-suggest-$key'));

  Future<void> type(WidgetTester tester, String words) async {
    await tester.tap(field);
    await tester.pump();
    await tester.enterText(field, words);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  testWidgets('search looks in yours and the sagas', (tester) async {
    await pump(tester);
    await type(tester, 'dark');
    // The page waits until something is chosen.
    expect(card('c1'), findsOneWidget);

    await press(tester, LogicalKeyboardKey.enter);
    expect(panel, findsNothing);
    expect(card('c1'), findsNothing);
    expect(card('batman'), findsOneWidget);
    expect(
        find.text(l10n.challengeIncludes('The Dark Knight')), findsOneWidget);
    expect(card('c4'), findsNothing);

    await tester.tap(find.byKey(const Key('challenges-search-clear')));
    await tester.pumpAndSettle();
    expect(card('c1'), findsOneWidget);
  });

  testWidgets('search that finds nothing says so', (tester) async {
    await pump(tester);
    await type(tester, 'zzz');
    expect(find.byKey(const Key('challenge-suggest-nothing')), findsOneWidget);
    await press(tester, LogicalKeyboardKey.enter);
    expect(find.text(l10n.challengesNothingFound('zzz')), findsOneWidget);
  });

  testWidgets('before typing: popular ones, and what was searched before',
      (tester) async {
    await pump(tester);
    await tester.tap(field);
    await tester.pumpAndSettle();
    expect(find.text(l10n.challengeSuggestPopular), findsOneWidget);
    expect(find.text(l10n.searchRecent), findsNothing);

    await type(tester, 'heist');
    await press(tester, LogicalKeyboardKey.enter);
    await tester.tap(find.byKey(const Key('challenges-search-clear')));
    await tester.pumpAndSettle();
    final recent = find.byKey(const ValueKey('challenge-recent-heist'));
    expect(recent, findsOneWidget);
    await tester.tap(recent);
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
    expect(cards(), findsWidgets);
    expect(card('c2'), findsNothing);
  });

  testWidgets('offers challenges, films and people', (tester) async {
    await pump(tester);
    await type(tester, 'ronin');
    // In three of the known ones, once in the list.
    expect(offer('film-c1-1'), findsOneWidget);

    await type(tester, 'ana');
    expect(offer('person-${ana.id}'), findsOneWidget);
    await tester.tap(offer('person-${ana.id}'));
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
    expect(find.text('ana_films'), findsOneWidget);
    expect(card('c1'), findsOneWidget);
    expect(card('c2'), findsNothing);
  });

  testWidgets('Tab takes the rest of the word', (tester) async {
    await pump(tester);
    await type(tester, 'hei');
    expect(find.byKey(const Key('challenges-completion')), findsOneWidget);
    await press(tester, LogicalKeyboardKey.tab);
    expect(tester.widget<TextField>(field).controller!.text, 'Heist month');
    // Nothing left to take: Tab moves on as usual.
    expect(find.byKey(const Key('challenges-completion')), findsNothing);
  });

  testWidgets('arrows move, Enter opens, Escape clears then closes',
      (tester) async {
    await pump(tester);
    await type(tester, 'heist');
    await press(tester, LogicalKeyboardKey.escape);
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
    expect(panel, findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    expect(panel, findsNothing);

    await type(tester, 'heist');
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    verify(() => repository.fetch('c1')).called(1);
    expect(find.byType(ChallengesScreen), findsNothing);
  });

  testWidgets('the rest of the word stands right after the typed part',
      variant: const TargetPlatformVariant(
          {TargetPlatform.android, TargetPlatform.macOS}), (tester) async {
    await pump(tester);
    await type(tester, 'hei');
    final typed = tester.getRect(
        find.descendant(of: field, matching: find.byType(EditableText)));
    final whole =
        tester.getRect(find.byKey(const Key('challenges-completion')));
    expect(whole.left, typed.left);
    expect(whole.center.dy, closeTo(typed.center.dy, .6));
  });

  test('two letters only match where words start', () {
    final offered = ChallengeSuggestions.of(
      [
        challenge('c1', name: 'Rainy days', films: const ['Inception']),
        challenge('c2', name: 'Tarantino in order'),
      ],
      l10n: l10n,
      query: 'in',
    );
    expect([for (final c in offered.challenges) c.key], ['c2']);
    // The other one is reached by its film.
    expect(offered.films.single.film.title, 'Inception');
    expect(offered.completion, 'Inception');
  });

  test('names that start with the words come first', () {
    final offered = ChallengeSuggestions.of(
      [
        challenge('c1', name: 'A quiet heist'),
        challenge('c2', name: 'Heist month'),
        challenge('c3', name: 'Other', films: const ['Heist', 'Heat']),
      ],
      l10n: l10n,
      query: 'hei',
    );
    expect([for (final c in offered.challenges) c.key], ['c2', 'c1', 'c3']);
    expect(offered.films.single.film.title, 'Heist');
    expect(offered.completion, 'Heist month');
  });

  test('every word must be found somewhere', () {
    List<String> find(String query) => [
          for (final c
              in searchChallenges([_going, _frame], l10n: l10n, query: query))
            c.key,
        ];
    expect(find('HEIST'), ['c1']);
    expect(find('heist ronin'), ['c1']);
    expect(find('ana_films'), ['c1']);
    expect(find('heist mockingjay'), isEmpty);
  });

  final sagas = [
    for (var i = 1; i <= 5; i++)
      challenge('horror_$i', name: 'Scary $i', group: 'horror', watched: i % 2),
    challenge('bond', name: 'Bond', group: 'action', films: const ['Dr. No']),
  ];

  testWidgets('sagas stand by kind, the best known first', (tester) async {
    when(repository.fetchAll).thenAnswer((_) async => sagas);
    when(repository.fetchMine).thenAnswer((_) async => const []);
    await pump(tester);
    expect(find.text('Horror'), findsOneWidget);
    expect(find.text(l10n.sagaGroupAction), findsOneWidget);
    // One film seen does not make it one you take part in.
    expect(find.text(l10n.challengesGroupContinue), findsNothing);
    expect(card('horror_5'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('sagas-more-horror')));
    await tester.pumpAndSettle();
    expect(card('horror_5'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sagas-more-horror')));
    await tester.pumpAndSettle();
    expect(card('horror_5'), findsNothing);
  });

  testWidgets('choosing a saga: found by its name or a film', (tester) async {
    when(repository.fetchAll).thenAnswer((_) async => sagas);
    await pump(tester);
    await tester.tap(find.text(l10n.challengeFriend));
    await tester.pumpAndSettle();
    Finder offered(String key) => find.byKey(ValueKey('challenge-saga-$key'));
    final search = find.byKey(const ValueKey('saga-search'));
    await tester.enterText(search, 'dr. no');
    await tester.pumpAndSettle();
    expect(offered('bond'), findsOneWidget);
    expect(offered('horror_1'), findsNothing);
    await tester.enterText(search, 'zzz');
    await tester.pumpAndSettle();
    expect(find.text(l10n.challengesNothingFound('zzz')), findsOneWidget);
  });

  testWidgets('challenging a friend starts with the kinds', (tester) async {
    when(repository.fetchAll).thenAnswer((_) async => [
          challenge('saw', name: 'Saw', group: 'horror'),
          challenge('tarantino', name: 'Tarantino', group: 'directors'),
          challenge('hanks', name: 'Tom Hanks', group: 'actors'),
          challenge('a24', name: 'A24', group: 'studios'),
        ]);
    await pump(tester);
    await tester.tap(find.text(l10n.challengeFriend));
    await tester.pumpAndSettle();
    Finder offered(String key) => find.byKey(ValueKey('challenge-saga-$key'));
    Finder kind(String key) => find.byKey(ValueKey('saga-kind-$key'));
    double top(String key) => tester.getTopLeft(kind(key)).dy;
    expect(find.text(l10n.challengePickTitle), findsOneWidget);
    expect(offered('saw'), findsNothing);
    expect(top('films'), lessThan(top('actors')));
    expect(top('actors'), lessThan(top('directors')));
    expect(top('directors'), lessThan(top('studios')));

    await tester.tap(kind('actors'));
    await tester.pumpAndSettle();
    expect(offered('hanks'), findsOneWidget);
    expect(offered('saw'), findsNothing);
    await tester.tap(offered('hanks'));
    await tester.pumpAndSettle();
    // The pick stays while another kind is opened.
    await tester.tap(find.byKey(const ValueKey('saga-kinds-back')));
    await tester.pumpAndSettle();
    await tester.tap(kind('films'));
    await tester.pumpAndSettle();
    await tester.tap(offered('saw'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.challengePickNext(2)), findsOneWidget);
    // From the start, the search covers every kind.
    await tester.tap(find.byKey(const ValueKey('saga-kinds-back')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('saga-search')), 'a24');
    await tester.pumpAndSettle();
    expect(offered('a24'), findsOneWidget);
  });

  testWidgets('challenging a friend: a saga, then who', (tester) async {
    final social = _Social();
    when(social.connections).thenAnswer((_) async => const Connections(
          following: [],
          followers: [],
          friends: [bo],
        ));
    when(() => repository.share(any(),
        recipientIds: any(named: 'recipientIds'),
        title: any(named: 'title'),
        message: any(named: 'message'))).thenAnswer((_) async => 1);
    await pump(tester, social: social);
    await tester.tap(find.text(l10n.challengeFriend));
    await tester.pumpAndSettle();
    // Nothing to go on with until one is picked.
    final next = find.byKey(const ValueKey('sagas-next'));
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text(l10n.challengeRemindNote), findsNothing);
    await tester.tap(find.byKey(const ValueKey('challenge-saga-hunger_games')));
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text(l10n.challengeRemindNote), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('share-list-friend-${bo.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('share-list-send')));
    await tester.pumpAndSettle();
    verify(() => repository.share('hunger_games',
        recipientIds: [bo.id],
        title: l10n.challengeHungerGamesTitle,
        message: '')).called(1);
    expect(find.byType(ChallengesScreen), findsOneWidget);
  });

  testWidgets('several sagas go out together; a retry sends no saga twice',
      (tester) async {
    when(repository.fetchAll).thenAnswer((_) async => sagas);
    final social = _Social();
    when(social.connections).thenAnswer((_) async =>
        const Connections(following: [], followers: [], friends: [bo]));
    final sent = <(String, String)>[];
    var fail = true;
    when(() => repository.share(any(),
        recipientIds: any(named: 'recipientIds'),
        title: any(named: 'title'),
        message: any(named: 'message'))).thenAnswer((call) async {
      final key = call.positionalArguments.single as String;
      if (key == 'horror_2' && fail) {
        fail = false;
        throw Exception('offline');
      }
      sent.add((key, call.namedArguments[#message] as String));
      return 1;
    });
    await pump(tester, social: social);
    await tester.tap(find.text(l10n.challengeFriend));
    await tester.pumpAndSettle();
    final search = find.byKey(const ValueKey('saga-search'));
    // Picks stay when the search moves on; tapping again lets one go.
    for (final (words, key) in [
      ('dr. no', 'bond'),
      ('scary 1', 'horror_1'),
      ('scary 1', 'horror_1'),
      ('scary 2', 'horror_2'),
    ]) {
      await tester.enterText(search, words);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('challenge-saga-$key')));
      await tester.pumpAndSettle();
    }
    expect(find.text(l10n.challengePickNext(2)), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sagas-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('share-list-friend-${bo.id}')));
    await tester.enterText(find.byKey(const Key('share-list-message')), 'Go');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('share-list-send')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.takeShareFailed), findsOneWidget);
    await tester.tap(find.byKey(const Key('share-list-send')));
    await tester.pumpAndSettle();
    expect(sent, [('bond', 'Go'), ('horror_2', '')]);
  });

  testWidgets('an invitation can be accepted or turned down', (tester) async {
    when(() => repository.decline('c3')).thenAnswer((_) async {});
    when(() => repository.join('c3')).thenAnswer((_) async => _invited);
    await pump(tester);

    await tester.tap(find.byKey(const ValueKey('challenge-decline-c3')));
    await tester.pumpAndSettle();
    verify(() => repository.decline('c3')).called(1);

    await tester.tap(find.byKey(const ValueKey('challenge-accept-c3')));
    await tester.pumpAndSettle();
    verify(() => repository.join('c3')).called(1);
    expect(find.byType(ChallengesScreen), findsNothing);
  });

  testWidgets('a failed load can be tried again', (tester) async {
    when(repository.fetchMine).thenThrow(Exception('down'));
    await pump(tester);
    expect(find.text(l10n.challengesLoadFailed), findsOneWidget);
    when(repository.fetchMine).thenAnswer((_) async => [_going]);
    await tester.tap(find.byKey(const ValueKey('calm-empty-action')));
    await tester.pumpAndSettle();
    expect(card('c1'), findsOneWidget);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    for (final width in [340.0, 700.0, 1200.0]) {
      testWidgets('fits $width wide in $locale', (tester) async {
        await pump(tester, size: Size(width, 3000), locale: locale);
        expect(tester.takeException(), isNull);
        expect(card('c1'), findsOneWidget);
        await type(tester, 'heist');
        expect(panel, findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
