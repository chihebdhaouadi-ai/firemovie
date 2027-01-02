import 'package:film_wise_mobile/features/film_reviews/data/take_actions_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/widgets/my_takes.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Actions extends Mock implements TakeActionsRepository {}

Take _take(int id, String body,
        {Duration age = const Duration(hours: 1), bool? archived = false}) =>
    Take(
      id: id,
      authorId: 8,
      authorName: 'ana',
      isMine: true,
      reaction: null,
      body: body,
      votes: const {},
      myVotes: const {},
      commentCount: 0,
      isMostHelpful: false,
      createdAt: DateTime.now().subtract(age),
      archived: archived,
    );

final _en = lookupAppLocalizations(const Locale('en'));

/// The list on a page that keeps what it is told.
class _Page extends StatefulWidget {
  const _Page(this.takes, this.actions);

  final List<Take> takes;
  final TakeActionsRepository actions;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  late List<Take> takes = widget.takes;
  int reloads = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SingleChildScrollView(
          child: MyTakes(
            takes: takes,
            film: const Film(imdbId: 'tt1', title: 'Arrival'),
            actions: widget.actions,
            onChanged: (changed) => setState(() => takes = [
                  for (final take in takes)
                    take.id == changed.id ? changed : take,
                ]),
            onReload: () => reloads++,
          ),
        ),
      );
}

Future<_PageState> _pump(
  WidgetTester tester,
  List<Take> takes, {
  _Actions? actions,
  Size size = const Size(900, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: _Page(takes, actions ?? _Actions()),
  ));
  await tester.pumpAndSettle();
  return tester.state<_PageState>(find.byType(_Page));
}

/// Long enough for a message to come, not for it to go again.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 500));
}

Finder _button(String what, int id) =>
    find.byKey(ValueKey('my-take-$what-$id'));

void main() {
  testWidgets('the words can change for a day, and it says how long still',
      (tester) async {
    await _pump(tester, [
      _take(1, 'Old', age: const Duration(hours: 24, minutes: 1)),
      _take(2, 'Late', age: const Duration(hours: 23, minutes: 30)),
      _take(3, 'New', age: const Duration(minutes: 1)),
    ]);
    expect(_button('edit', 1), findsNothing);
    expect(_button('edit', 2), findsOneWidget);
    expect(_button('edit', 3), findsOneWidget);
    expect(find.text(_en.takeEditLeftMinutes(30)), findsOneWidget);
    expect(find.text(_en.takeEditLeftHours(24)), findsOneWidget);
    // All of them can be put away and deleted.
    for (final id in [1, 2, 3]) {
      expect(_button('archive', id), findsOneWidget);
      expect(_button('delete', id), findsOneWidget);
    }
    // The newest first.
    double top(String words) =>
        tester.getTopLeft(find.textContaining(words)).dy;
    expect(top('New'), lessThan(top('Late')));
    expect(top('Late'), lessThan(top('Old')));
  });

  testWidgets('putting one away folds it up; it can come back', (tester) async {
    final actions = _Actions();
    when(() => actions.setArchived(1, archived: true))
        .thenAnswer((_) async => _take(1, 'First', archived: true));
    when(() => actions.setArchived(1, archived: false))
        .thenAnswer((_) async => _take(1, 'First'));
    await _pump(tester, [_take(1, 'First'), _take(2, 'Second')],
        actions: actions);
    final folded = find.byKey(const ValueKey('my-takes-archived'));
    expect(folded, findsNothing);

    await tester.tap(_button('archive', 1));
    await _settle(tester);
    expect(find.text(_en.takeArchived), findsOneWidget);
    expect(find.textContaining('First'), findsNothing);
    expect(find.text(_en.takesArchived(1)), findsOneWidget);

    await tester.tap(folded);
    await tester.pumpAndSettle();
    expect(find.textContaining('First'), findsOneWidget);
    expect(find.text(_en.takesArchivedNote), findsOneWidget);
    // Nobody else reads it, so its words need no change.
    expect(_button('edit', 1), findsNothing);
    await tester.tap(_button('archive', 1));
    await _settle(tester);
    expect(folded, findsNothing);
    expect(find.textContaining('First'), findsOneWidget);
    expect(find.text(_en.takeBroughtBack), findsOneWidget);
  });

  testWidgets('a server that refuses leaves it where it was', (tester) async {
    final actions = _Actions();
    when(() => actions.setArchived(1, archived: true)).thenThrow(Exception());
    await _pump(tester, [_take(1, 'First')], actions: actions);
    await tester.tap(_button('archive', 1));
    await tester.pumpAndSettle();
    expect(find.text(_en.takeArchiveFailed), findsOneWidget);
    expect(find.textContaining('First'), findsOneWidget);
  });

  testWidgets('deleting asks first', (tester) async {
    final actions = _Actions();
    when(() => actions.deleteTake(1)).thenAnswer((_) async {});
    final page = await _pump(tester, [_take(1, 'First')], actions: actions);
    await tester.tap(_button('delete', 1));
    await tester.pumpAndSettle();
    verifyNever(() => actions.deleteTake(1));
    await tester.tap(find.widgetWithText(TextButton, _en.takeActionDelete));
    await tester.pumpAndSettle();
    verify(() => actions.deleteTake(1)).called(1);
    expect(page.reloads, 1);
  });

  testWidgets('a server without an archive has no button for it',
      (tester) async {
    await _pump(tester, [_take(1, 'First', archived: null)]);
    expect(_button('archive', 1), findsNothing);
    expect(_button('delete', 1), findsOneWidget);
  });

  testWidgets('on a phone the buttons are icons with names', (tester) async {
    await _pump(tester, [_take(1, 'First')], size: const Size(360, 800));
    expect(tester.takeException(), isNull);
    expect(find.text(_en.takeActionArchive), findsNothing);
    expect(find.byTooltip(_en.takeActionArchive), findsOneWidget);
  });
}
