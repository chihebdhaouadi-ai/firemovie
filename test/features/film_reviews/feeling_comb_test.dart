import 'dart:io';
import 'dart:math' as math;

import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/widgets/honeycomb.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/film_reaction.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/movie_review_summary.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/reaction_labels.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/widgets/feeling_comb.dart';
import 'package:film_wise_mobile/features/find/views/widgets/film/film_feelings.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

/// The app's own fonts: whether a name fits depends on them.
Future<void> _fonts() async {
  for (final (family, file) in [
    ('IBM Plex Sans', 'IBMPlexSans-Medium'),
    ('IBM Plex Sans Arabic', 'IBMPlexSansArabic-Medium'),
  ]) {
    await (FontLoader(family)
          ..addFont(Future.value(ByteData.sublistView(
              File('assets/fonts/$file.ttf').readAsBytesSync()))))
        .load();
  }
}

const _summary = MovieReviewSummary(
  myReaction: null,
  mostFelt: [],
  everyonePercent: null,
  trustedPercent: null,
  total: 24,
  counts: [
    ReactionCount(reaction: FilmReaction.blewMind, count: 14),
    ReactionCount(reaction: FilmReaction.loved, count: 9),
    ReactionCount(reaction: FilmReaction.bored, count: 1),
  ],
);

/// A picker that keeps what is tapped, as the film page does.
class _Live extends StatefulWidget {
  const _Live({super.key, this.onSayWhy});

  final VoidCallback? onSayWhy;

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  final mine = <FilmReaction>[];

  @override
  Widget build(BuildContext context) => FeelingPicker(
        summary: _summary,
        mine: List.of(mine),
        onToggle: (feeling) => setState(() =>
            mine.contains(feeling) ? mine.remove(feeling) : mine.add(feeling)),
        onSayWhy: widget.onSayWhy,
      );
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 303,
  Locale locale = const Locale('en'),
  double text = 1,
  bool still = false,
}) async {
  tester.view.physicalSize = Size(width, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  if (still) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.dark(),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data:
          MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(text)),
      child: child!,
    ),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  ));
  await tester.pumpAndSettle();
}

Finder _cell(FilmReaction feeling) =>
    find.byKey(ValueKey('feeling-${feeling.name}'));

String _line(WidgetTester tester) => tester
    .widgetList<Text>(find.descendant(
        of: find.byKey(const ValueKey('film-felt')),
        matching: find.byType(Text)))
    .last
    .data!;

void main() {
  setUpAll(_fonts);

  testWidgets('a tap lands in the cell one sees, also between two rows',
      (tester) async {
    for (final width in [303.0, 504.0, 700.0]) {
      FilmReaction? tapped;
      await _pump(
        tester,
        FeelingComb(mine: const [], onToggle: (feeling) => tapped = feeling),
        width: width,
      );
      final layout = CombLayout.fit(width);
      final cell = hexagon(layout.cell);
      final random = math.Random(7);
      var inside = 0;
      for (var n = 0; n < 60; n++) {
        final at = Offset(
            random.nextDouble() * width, random.nextDouble() * layout.height);
        final expected = FilmReaction.values.where((feeling) => cell
            .contains(at - layout.topLeft(feeling.index, TextDirection.ltr)));
        tapped = null;
        await tester.tapAt(at);
        // The next tap is not a double tap.
        await tester.pump(const Duration(milliseconds: 400));
        expect(tapped, expected.firstOrNull, reason: '$at in $width');
        if (expected.isNotEmpty) inside++;
      }
      expect(inside, greaterThan(40));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('the line asks, then says how many others felt it',
      (tester) async {
    await _pump(tester, const _Live());
    expect(_line(tester), _en.reviewReactionTitle);
    expect(find.text(_en.filmFeltBy(24)), findsOneWidget);

    await tester.tap(_cell(FilmReaction.blewMind));
    await tester.pumpAndSettle();
    expect(_line(tester), 'Mind-Blown: 14 others felt it too');
    // The viewer is one more.
    expect(
        find.descendant(
            of: _cell(FilmReaction.blewMind), matching: find.text('15')),
        findsOneWidget);

    await tester.tap(_cell(FilmReaction.madeCry));
    await tester.pumpAndSettle();
    expect(_line(tester), "Moved Me: you're the first");

    // Taken back: the line goes to what is left.
    await tester.tap(_cell(FilmReaction.madeCry));
    await tester.pumpAndSettle();
    expect(_line(tester), 'Mind-Blown: 14 others felt it too');
  });

  testWidgets('a fourth is refused and says why, then the line comes back',
      (tester) async {
    await _pump(tester, const _Live());
    for (final feeling in [
      FilmReaction.loved,
      FilmReaction.blewMind,
      FilmReaction.bored,
      FilmReaction.scary,
    ]) {
      await tester.tap(_cell(feeling));
      await tester.pump(const Duration(milliseconds: 400));
    }
    await tester.pump(const Duration(milliseconds: 400));
    final state = tester.state<_LiveState>(find.byType(_Live));
    expect(state.mine,
        [FilmReaction.loved, FilmReaction.blewMind, FilmReaction.bored]);
    expect(_line(tester), _en.feelingNoRoom);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(_line(tester), 'Boring: 1 other felt it too');
  });

  testWidgets('saying why is offered once something is chosen', (tester) async {
    final why = find.byKey(const ValueKey('film-say-why'));
    for (final width in [303.0, 504.0]) {
      var asked = 0;
      await _pump(tester, _Live(key: UniqueKey(), onSayWhy: () => asked++),
          width: width);
      expect(why, findsNothing);
      final comb = tester.getRect(find.byType(FeelingComb));
      await tester.tap(_cell(FilmReaction.loved));
      await tester.pumpAndSettle();
      // The comb did not move.
      expect(tester.getRect(find.byType(FeelingComb)), comb);
      // Under it on phones, over it where there is room.
      expect(tester.getRect(why).top > comb.bottom, width < 420);
      await tester.tap(why);
      expect(asked, 1);
    }
  });

  testWidgets('the keyboard goes through the feelings in their order',
      (tester) async {
    await _pump(tester, const _Live());
    final state = tester.state<_LiveState>(find.byType(_Live));
    for (final feeling in FilmReaction.values.take(5)) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(state.mine, [feeling]);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(state.mine, isEmpty);
    }
  });

  testWidgets('a screen reader hears each feeling, how many and if it is on',
      (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, const _Live());
    await tester.tap(_cell(FilmReaction.loved));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(_cell(FilmReaction.loved)),
      isSemantics(
        label: 'Loved It, 10 people',
        isButton: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(_cell(FilmReaction.scary)),
      isSemantics(label: 'Scary', isButton: true, isSelected: false),
    );
    handle.dispose();
  });

  testWidgets('no name is cut or broken, in any language', (tester) async {
    for (final locale in AppLocalizations.supportedLocales) {
      // Their fonts are not in the app.
      if (['ja', 'ko'].contains(locale.languageCode)) continue;
      final l10n = lookupAppLocalizations(locale);
      for (final width in [288.0, 303.0, 440.0, 504.0, 700.0]) {
        await _pump(
          tester,
          FeelingComb(
              mine: const [FilmReaction.loved],
              onToggle: (_) {},
              counts: const {FilmReaction.loved: 1, FilmReaction.madeThink: 12},
              people: 12),
          width: width,
          locale: locale,
        );
        expect(tester.takeException(), isNull);
        for (final feeling in FilmReaction.values) {
          final label = reactionLabel(l10n, feeling);
          final where = '$label in $locale at $width';
          final text =
              find.descendant(of: _cell(feeling), matching: find.text(label));
          final paragraph = tester.renderObject<RenderParagraph>(
              find.descendant(of: text, matching: find.byType(RichText)));
          expect(paragraph.didExceedMaxLines, isFalse, reason: where);
          for (final word in RegExp(r'[^\s-]+').allMatches(label)) {
            final boxes = paragraph.getBoxesForSelection(
                TextSelection(baseOffset: word.start, extentOffset: word.end));
            expect({for (final box in boxes) box.top.round()}, hasLength(1),
                reason: where);
            for (final box in boxes) {
              expect(box.left, greaterThan(-2), reason: where);
              expect(box.right, lessThan(paragraph.size.width + 2),
                  reason: where);
            }
          }
        }
      }
    }
  });

  testWidgets('larger text gets larger cells', (tester) async {
    await _pump(tester, const _Live(), text: 1);
    final usual = tester.getSize(_cell(FilmReaction.loved)).width;
    await _pump(tester, const _Live(), text: 1.6);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(_cell(FilmReaction.loved)).width,
        greaterThan(usual * 1.3));
  });

  testWidgets('in Arabic the comb starts on the right', (tester) async {
    await _pump(tester, const _Live(), locale: const Locale('ar'));
    expect(tester.getCenter(_cell(FilmReaction.loved)).dx,
        greaterThan(tester.getCenter(_cell(FilmReaction.madeLaugh)).dx));
    await tester.tap(_cell(FilmReaction.loved));
    await tester.pumpAndSettle();
    expect(tester.state<_LiveState>(find.byType(_Live)).mine,
        [FilmReaction.loved]);
  });

  testWidgets('the honey rises when the comb comes into the window',
      (tester) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await _pump(
      tester,
      SizedBox(
        height: 1400,
        child: SingleChildScrollView(
          controller: scroll,
          child: const Column(
            children: [SizedBox(height: 2000), _Live(), SizedBox(height: 900)],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    expect(tester.hasRunningAnimations, isFalse);
    // In one go, as the wheel of a mouse does.
    scroll.jumpTo(1500);
    await tester.pump();
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    // Once is enough.
    scroll.jumpTo(0);
    await tester.pumpAndSettle();
    scroll.jumpTo(1500);
    await tester.pump();
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('with less motion it is filled at once', (tester) async {
    await _pump(tester, const _Live(), still: true);
    await tester.tap(_cell(FilmReaction.loved));
    await tester.pump();
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a comb on its way has the shape of the comb', (tester) async {
    for (final width in [335.0, 552.0]) {
      await _pump(tester, const FilmFeelingsLoading(),
          width: width, still: true);
      final empty = tester.getSize(find.byType(FilmFeelingsLoading));
      await _pump(
        tester,
        FilmFeelings(summary: _summary, mine: const [], onToggle: (_) {}),
        width: width,
        still: true,
      );
      expect(tester.getSize(find.byType(FilmFeelings)).height,
          moreOrLessEquals(empty.height, epsilon: 3));
    }
  });

  test('cells stand apart by the same wall on all sides', () {
    for (final (width, across) in [(303.0, 3), (504.0, 4), (700.0, 6)]) {
      final layout = CombLayout.fit(width);
      expect(layout.across, across);
      final middle = layout.center(layout.across, TextDirection.ltr);
      for (final beside in [0, 1, layout.across + 1]) {
        expect((layout.center(beside, TextDirection.ltr) - middle).distance,
            closeTo(layout.pitch, .01));
      }
      for (var i = 0; i < layout.count; i++) {
        for (final way in TextDirection.values) {
          final at = layout.topLeft(i, way);
          expect(at.dx, greaterThanOrEqualTo(-.01));
          expect(at.dx + layout.cell.width, lessThanOrEqualTo(width + .01));
        }
      }
    }
  });
}
