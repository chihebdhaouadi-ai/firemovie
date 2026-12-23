import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/profile/data/challenge_repository.dart';
import 'package:film_wise_mobile/features/profile/views/challenges_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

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

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  late MockChallenges repository;

  setUp(() {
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
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ChallengesScreen(repository: repository, home: FakeHome()),
    ));
    await tester.pumpAndSettle();
  }

  Finder card(String key) => find.byKey(ValueKey('challenge-$key'));
  Finder cards() => find.byWidgetPredicate((w) =>
      w.key is ValueKey<String> &&
      RegExp(r'^challenge-(c\d|batman|hunger_games)$')
          .hasMatch((w.key! as ValueKey<String>).value));

  testWidgets('invitations, yours, frames, people, then finished',
      (tester) async {
    await pump(tester);
    double top(String key) => tester.getTopLeft(card(key)).dy;
    expect(top('c3'), lessThan(top('c1')));
    expect(top('c1'), lessThan(top('hunger_games')));
    expect(top('hunger_games'), lessThan(top('c4')));
    expect(top('c4'), lessThan(top('batman')));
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

    await choose(ChallengeFilter.joined);
    expect(cards(), findsNWidgets(2));
    await choose(ChallengeFilter.mine);
    expect(cards(), findsOneWidget);
    expect(card('c2'), findsOneWidget);
    await choose(ChallengeFilter.completed);
    expect(cards(), findsOneWidget);
    expect(card('batman'), findsOneWidget);
  });

  testWidgets('search looks in yours, the curated and everyone\'s',
      (tester) async {
    when(() => repository.browse('dark'))
        .thenAnswer((_) async => [_public.withMatch('Dark City')]);
    await pump(tester);
    await tester.enterText(find.byKey(const Key('challenges-search')), 'dark');
    await tester.pump();
    // Known ones at once, with the film that matched.
    expect(card('batman'), findsOneWidget);
    expect(
        find.text(l10n.challengeIncludes('The Dark Knight')), findsOneWidget);
    expect(card('c4'), findsNothing);

    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(card('c4'), findsOneWidget);
    expect(find.text(l10n.challengeIncludes('Dark City')), findsOneWidget);
  });

  testWidgets('search that finds nothing offers to make one', (tester) async {
    when(() => repository.browse('zzz')).thenAnswer((_) async => const []);
    await pump(tester);
    await tester.enterText(find.byKey(const Key('challenges-search')), 'zzz');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text(l10n.challengesNothingFound('zzz')), findsOneWidget);
    expect(find.byKey(const ValueKey('calm-empty-action')), findsOneWidget);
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
      });
    }
  }
}
