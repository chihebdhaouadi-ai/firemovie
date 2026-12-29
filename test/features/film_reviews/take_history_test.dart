import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/take_actions_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/widgets/take_history.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

class _Actions implements TakeActionsRepository {
  _Actions(this.versions);

  /// Null: the server is away.
  List<TakeVersion>? versions;

  @override
  Future<List<TakeVersion>> history(int takeId) async =>
      versions ?? (throw Exception('offline'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Take _take({bool edited = true}) => Take(
      id: 7,
      authorId: 1,
      authorName: 'ana',
      isMine: false,
      reaction: null,
      body: 'What it says now',
      votes: const {},
      myVotes: const {},
      commentCount: 0,
      isMostHelpful: false,
      edited: edited,
    );

Future<void> _pump(WidgetTester tester, _Actions actions,
        {bool edited = true}) =>
    tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: TakeEditedMark(take: _take(edited: edited), actions: actions),
        ),
      ),
    ));

void main() {
  testWidgets('every version, the words of now first', (tester) async {
    await _pump(
        tester,
        _Actions([
          (body: 'Second thoughts', writtenAt: DateTime(2026, 2)),
          (body: 'First words', writtenAt: DateTime(2026)),
        ]));
    await tester.tap(find.text(_en.takeEditedMark));
    await tester.pumpAndSettle();
    final tops = [
      for (final words in [
        'What it says now',
        'Second thoughts',
        'First words'
      ])
        tester.getTopLeft(find.text(words)).dy,
    ];
    expect(tops, [...tops]..sort());
  });

  testWidgets('says so when earlier words were not kept, or cannot be read',
      (tester) async {
    final actions = _Actions(null);
    await _pump(tester, actions);
    await tester.tap(find.text(_en.takeEditedMark));
    await tester.pumpAndSettle();
    expect(find.text(_en.takeHistoryFailed), findsOneWidget);
    actions.versions = const [];
    await tester.tap(find.text(_en.homeSectionErrorRetry));
    await tester.pumpAndSettle();
    expect(find.text(_en.takeHistoryNone), findsOneWidget);
  });

  testWidgets('a take that never changed says nothing', (tester) async {
    await _pump(tester, _Actions(const []), edited: false);
    expect(find.text(_en.takeEditedMark), findsNothing);
  });
}
