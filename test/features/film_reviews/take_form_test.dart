import 'package:film_wise_mobile/features/film_reviews/domain/film_reaction.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/widgets/take_form.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the page around the form keeps and is told.
class _Page extends StatefulWidget {
  const _Page({
    this.feelings = const [],
    this.asks = true,
    this.answer,
    this.above = 40,
  });

  final List<FilmReaction> feelings;
  final bool asks;

  /// What went wrong with a take; null when it is saved.
  final String? answer;
  final double above;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  late List<FilmReaction> feelings = widget.feelings;
  final sent = <(String, bool)>[];

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: widget.above),
              TakeForm(
                label: 'What did you think of Arrival?',
                hint: 'What stayed with you?',
                submit: 'Post',
                name: 'ana',
                feelings: feelings,
                onFeeling: widget.asks
                    ? (feeling) => setState(() => feelings =
                        feelings.contains(feeling)
                            ? [...feelings.where((other) => other != feeling)]
                            : [...feelings, feeling])
                    : null,
                onSend: (body, {required spoiler}) async {
                  sent.add((body, spoiler));
                  return widget.answer;
                },
              ),
              const SizedBox(height: 600),
            ],
          ),
        ),
      );
}

final _field = find.byKey(const ValueKey('take-field'));
final _send = find.byKey(const ValueKey('take-send'));
final _all = find.byKey(const ValueKey('take-feelings-all'));
final _chosen = find.byKey(const ValueKey('take-feelings-chosen'));

Finder _feeling(FilmReaction feeling) =>
    find.byKey(ValueKey('feeling-capsule-${feeling.apiValue}'));

Future<_PageState> _pump(
  WidgetTester tester,
  _Page page, {
  Size size = const Size(1300, 900),
  bool still = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: MediaQueryData(size: size, disableAnimations: still),
      child: page,
    ),
  ));
  await tester.pumpAndSettle();
  return tester.state<_PageState>(find.byType(_Page));
}

void main() {
  testWidgets('it rests as one line, and a tap on it already writes',
      (tester) async {
    await _pump(tester, const _Page());
    expect(_send, findsNothing);
    expect(tester.getSize(find.byKey(const ValueKey('take-form'))).height,
        lessThan(64));

    await tester.tap(find.byKey(const ValueKey('take-form')));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);
    tester.testTextInput.enterText('It stays.');
    await tester.pumpAndSettle();
    expect(find.text('It stays.'), findsOneWidget);
    expect(_send, findsOneWidget);
    expect(find.text('ana'), findsOneWidget);
  });

  testWidgets('on a phone all of it is in sight, whatever is open',
      (tester) async {
    for (final still in [false, true]) {
      await _pump(
          tester, _Page(above: 720, feelings: const [FilmReaction.loved]),
          size: const Size(390, 844), still: still);
      await tester.tap(_field);
      await tester.pumpAndSettle();
      expect(tester.getBottomRight(_send).dy, lessThan(844));

      await tester.tap(find.byKey(const ValueKey('take-change-feelings')));
      await tester.pumpAndSettle();
      expect(_all, findsOneWidget);
      expect(tester.getBottomRight(_send).dy, lessThan(844),
          reason: 'still: $still');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('on a phone held sideways the words stay in sight',
      (tester) async {
    const size = Size(844, 230);
    await _pump(tester, const _Page(above: 700), size: size);
    await tester.ensureVisible(_field);
    await tester.pumpAndSettle();
    await tester.tap(_field);
    await tester.pumpAndSettle();
    final form = tester.getRect(find.byKey(const ValueKey('take-form')));
    expect(form.height, greaterThan(size.height));
    expect(tester.getRect(_field).top, inInclusiveRange(0, size.height / 2));
  });

  testWidgets('a mouse pulls the feelings along in a narrow window',
      (tester) async {
    await _pump(tester, const _Page(), size: const Size(390, 844));
    await tester.tap(_field);
    await tester.pumpAndSettle();
    final last = _feeling(FilmReaction.values.last);
    final form = tester.getRect(find.byKey(const ValueKey('take-form')));
    expect(tester.getRect(last).right, greaterThan(form.right));
    await tester.drag(_feeling(FilmReaction.loved), const Offset(-4000, 0),
        kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(tester.getRect(last).right, lessThan(form.right));
    await tester.tap(last);
    await tester.pumpAndSettle();
    expect(tester.state<_PageState>(find.byType(_Page)).feelings,
        [FilmReaction.values.last]);
  });

  testWidgets('feelings are chosen beside the words, three at most',
      (tester) async {
    final page = await _pump(tester, const _Page());
    await tester.tap(_field);
    await tester.pumpAndSettle();
    await tester.enterText(_field, 'It stays.');
    await tester.pumpAndSettle();
    expect(_all, findsOneWidget);
    for (final feeling in [
      FilmReaction.loved,
      FilmReaction.scary,
      FilmReaction.madeCry,
      FilmReaction.bored,
    ]) {
      await tester.tap(_feeling(feeling));
      await tester.pumpAndSettle();
    }
    expect(page.feelings,
        [FilmReaction.loved, FilmReaction.scary, FilmReaction.madeCry]);
    expect(find.text('Three is the most. Tap one of yours to take it off.'),
        findsOneWidget);

    // A keyboard that settles on a word does not end the choosing.
    tester.testTextInput.updateEditingValue(const TextEditingValue(
        text: 'It stays.', selection: TextSelection.collapsed(offset: 9)));
    await tester.pumpAndSettle();
    expect(_all, findsOneWidget);

    // Going on with the words leaves the chosen ones.
    await tester.enterText(_field, 'It stays with me.');
    await tester.pumpAndSettle();
    expect(_chosen, findsOneWidget);
    expect(_feeling(FilmReaction.scary), findsOneWidget);
    expect(_feeling(FilmReaction.bored), findsNothing);
  });

  testWidgets('it sends the words and the spoilers, then rests again',
      (tester) async {
    final page =
        await _pump(tester, const _Page(feelings: [FilmReaction.loved]));
    await tester.tap(_field);
    await tester.pumpAndSettle();
    await tester.enterText(_field, '  She knew all along.  ');
    await tester.tap(find.byKey(const ValueKey('take-spoilers')));
    await tester.pumpAndSettle();
    await tester.tap(_send);
    await tester.pumpAndSettle();
    expect(page.sent, [('She knew all along.', true)]);
    expect(_send, findsNothing);
    expect(find.text('She knew all along.'), findsNothing);
  });

  testWidgets('Ctrl and Enter sends, Enter alone does not', (tester) async {
    final page =
        await _pump(tester, const _Page(feelings: [FilmReaction.loved]));
    await tester.tap(_field);
    await tester.pumpAndSettle();
    await tester.enterText(_field, 'It stays.');
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(page.sent, isEmpty);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(page.sent, [('It stays.', false)]);
  });

  testWidgets('what went wrong is said, and the words stay', (tester) async {
    await _pump(
        tester,
        const _Page(
            feelings: [FilmReaction.loved], answer: 'That did not work.'));
    await tester.tap(_field);
    await tester.pumpAndSettle();
    await tester.enterText(_field, 'It stays.');
    await tester.pumpAndSettle();
    await tester.tap(_send);
    await tester.pumpAndSettle();
    expect(find.text('That did not work.'), findsOneWidget);
    expect(find.text('It stays.'), findsOneWidget);
  });

  testWidgets('a click elsewhere closes it only while it is empty',
      (tester) async {
    await _pump(tester, const _Page());
    await tester.tap(_field);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 800));
    await tester.pumpAndSettle();
    expect(_send, findsNothing);

    await tester.tap(_field);
    await tester.pumpAndSettle();
    await tester.enterText(_field, 'It stays.');
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 800));
    await tester.pumpAndSettle();
    expect(find.text('It stays.'), findsOneWidget);

    // Cancel asks before it throws words away.
    await tester.tap(find.byKey(const ValueKey('take-cancel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('take-discard')));
    await tester.pumpAndSettle();
    expect(_send, findsNothing);
    expect(find.text('It stays.'), findsNothing);
  });

  testWidgets('feelings are not asked for where they are not known',
      (tester) async {
    final page = await _pump(tester, const _Page(asks: false));
    await tester.tap(_field);
    await tester.pumpAndSettle();
    await tester.enterText(_field, 'It stays.');
    await tester.pumpAndSettle();
    expect(_all, findsNothing);
    await tester.tap(_send);
    await tester.pumpAndSettle();
    expect(page.sent, [('It stays.', false)]);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('it fits a narrow phone in ${locale.languageCode}',
        (tester) async {
      final l10n = lookupAppLocalizations(locale);
      tester.view.physicalSize = const Size(340, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: TakeForm(
              label: l10n.reviewWhyHint,
              hint: l10n.takeWriteAgain,
              submit: l10n.homePost,
              name: 'ana',
              onFeeling: (_) {},
              onSend: (_, {required spoiler}) async => null,
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      await tester.tap(_field);
      await tester.pumpAndSettle();
      await tester.enterText(_field, 'It stays.');
      await tester.pumpAndSettle();
      expect(find.text(l10n.takeMissingFeeling), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
