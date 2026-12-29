import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/find/data/find_repository.dart';
import 'package:film_wise_mobile/features/find/data/movie.dart';
import 'package:film_wise_mobile/features/find/data/suggestion.dart';
import 'package:film_wise_mobile/features/profile/data/challenge_repository.dart';
import 'package:film_wise_mobile/features/profile/views/challenge_editor_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'challenge_fakes.dart';

class _Find extends Mock implements FindRepository {}

const _heat = Movie(id: 'tt0113277', title: 'Heat', year: 1995);
const _ronin = Movie(id: 'tt0122690', title: 'Ronin', year: 1998);

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  late MockChallenges repository;
  late _Find find_;

  setUpAll(
      () => registerFallbackValue(const ChallengeDraft(name: '', films: [])));

  setUp(() {
    repository = MockChallenges();
    find_ = _Find();
    when(() => find_.suggest('heat', kind: SuggestionKind.film))
        .thenAnswer((_) async => const [FilmSuggestion(_heat)]);
    when(() => find_.suggest('ronin', kind: SuggestionKind.film))
        .thenAnswer((_) async => const [FilmSuggestion(_ronin)]);
  });

  Future<List<WatchChallenge?>> pump(
    WidgetTester tester, {
    Size size = const Size(1200, 1000),
    Locale locale = const Locale('en'),
    WatchChallenge? editing,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final popped = <WatchChallenge?>[];
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            child: const Text('open'),
            onPressed: () async => popped.add(
              await Navigator.of(context).push<WatchChallenge>(
                MaterialPageRoute(
                  builder: (_) => ChallengeEditorScreen(
                    repository: repository,
                    find: find_,
                    editing: editing,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return popped;
  }

  Future<void> add(WidgetTester tester, String query, Movie film) async {
    await tester.enterText(
        find.byKey(const Key('challenge-film-search')), query);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    final row = find.byKey(ValueKey('challenge-result-${film.id}'));
    await tester.ensureVisible(row);
    await tester.tap(row);
    await tester.pumpAndSettle();
  }

  testWidgets('a name and two films make a challenge', (tester) async {
    final made = challenge('c7', name: 'Heists', mine: true);
    when(() => repository.create(any())).thenAnswer((_) async => made);
    final popped = await pump(tester);

    expect(find.text(l10n.challengeFormNeedsName), findsOneWidget);
    await tester.enterText(find.byKey(const Key('challenge-name')), 'Heists');
    await tester.pump();
    expect(find.text(l10n.challengeFormNeedsFilms), findsOneWidget);
    await tester.tap(find.byKey(const Key('challenge-private')));
    await add(tester, 'heat', _heat);
    await add(tester, 'ronin', _ronin);

    await tester.tap(find.byKey(const Key('challenge-save')));
    await tester.pumpAndSettle();
    final draft = verify(() => repository.create(captureAny())).captured.single
        as ChallengeDraft;
    expect(draft.toJson(), {
      'name': 'Heists',
      'description': '',
      'visibility': 'private',
      'films': [
        {'film_id': 'tt0113277', 'title': 'Heat'},
        {'film_id': 'tt0122690', 'title': 'Ronin'},
      ],
    });
    expect(popped, [made]);
  });

  testWidgets('what was written stays when saving fails', (tester) async {
    final editing = challenge('c1', name: 'Noir', mine: true);
    when(() => repository.update('c1', any())).thenThrow(Exception('down'));
    await pump(tester, editing: editing);
    await tester.enterText(find.byKey(const Key('challenge-name')), 'Noirs');
    await tester.pump();
    await tester.tap(find.byKey(const Key('challenge-save')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.challengeFailed), findsOneWidget);
    expect(find.text('Noirs'), findsWidgets);
  });

  testWidgets('closing asks only when something changed', (tester) async {
    final popped = await pump(tester);
    await tester.tap(find.byKey(const Key('challenge-close')));
    await tester.pumpAndSettle();
    expect(popped, [null]);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('challenge-name')), 'Heists');
    await tester.pump();
    await tester.tap(find.byKey(const Key('challenge-close')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.challengeFormDiscard), findsOneWidget);
    await tester.tap(find.byKey(const Key('challenge-discard')));
    await tester.pumpAndSettle();
    expect(popped, [null, null]);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    for (final width in [340.0, 1200.0]) {
      testWidgets('fits $width wide in $locale', (tester) async {
        await pump(tester,
            size: Size(width, 800),
            locale: locale,
            editing: challenge('c1', name: 'Noir', mine: true));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
