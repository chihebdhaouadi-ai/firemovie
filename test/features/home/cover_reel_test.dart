import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/cover_reel.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

Finder _cover(int index) => _key('movie-list-poster-$index');

void main() {
  late List<ListFilm> opened;
  late int asked;
  late int taps;
  late bool offline;

  setUp(() {
    opened = [];
    asked = 0;
    taps = 0;
    offline = false;
  });

  Future<void> pump(
    WidgetTester tester, {
    int total = 12,
    TextDirection direction = TextDirection.ltr,
  }) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: Center(
            child: SizedBox(
              width: 600,
              child: GestureDetector(
                onTap: () => taps++,
                child: CoverReel(
                  posters: List.filled(total < 4 ? total : 4, ''),
                  total: total,
                  loadFilms: () async {
                    asked++;
                    if (offline) throw Exception('offline');
                    return [
                      for (var i = 0; i < total; i++)
                        ListFilm(filmId: 'tt$i', title: 'Film $i'),
                    ];
                  },
                  onOpenFilm: opened.add,
                ),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('the row scrolls to the last film', (tester) async {
    await pump(tester);
    // Before anyone touches it, the cover cut off at the end is filled too.
    expect(asked, 1);
    expect(find.text('Film 4'), findsOneWidget);
    expect(_cover(11), findsNothing);
    await tester.drag(find.byType(CoverReel), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(asked, 1);
    await tester.fling(find.byType(CoverReel), const Offset(-500, 0), 6000);
    await tester.pumpAndSettle();
    expect(_cover(11), findsOneWidget);
    // The row is five places wide, however much room the post has.
    expect(tester.getRect(_cover(11)).right,
        closeTo(tester.getRect(find.byType(CoverReel)).left + 120 * 3.56, .5));
    expect(find.text('Film 11'), findsOneWidget);
    expect((asked, taps), (1, 0));
  });

  testWidgets('a wide post of the glass look shows as many covers as fit',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS), (tester) async {
    final row = find.byType(CoverReel);
    // Seven in 600 px: the last of them ends inside the post.
    await pump(tester);
    expect(tester.getRect(_cover(6)).right,
        lessThanOrEqualTo(tester.getRect(row).left + 600));
    expect(tester.getRect(_cover(6)).right,
        greaterThan(tester.getRect(row).left + 500));
    // All of a list of six, so there is nothing to scroll.
    await pump(tester, total: 6);
    expect(_cover(5), findsOneWidget);
    await tester.drag(row, const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(
        tester.getRect(_cover(0)).left, closeTo(tester.getRect(row).left, .5));
    // A short one keeps its five places.
    await pump(tester, total: 3);
    expect(tester.getRect(_cover(0)).width, 120);
    expect(_cover(3), findsNothing);
  });

  testWidgets('a short list leaves its other places open', (tester) async {
    await pump(tester, total: 3);
    final first = tester.getRect(_cover(0));
    expect(first.width, 120);
    // The first in front, the next ones a step behind it.
    expect(tester.getRect(_cover(1)).left, lessThan(first.right));
    expect(_cover(3), findsNothing);
    expect(
        tester.widgetList(find.byWidgetPredicate((it) =>
            it is DecoratedBox &&
            it.decoration is BoxDecoration &&
            (it.decoration as BoxDecoration).border != null &&
            it.child == null)),
        hasLength(2));
  });

  testWidgets('holding pops the film up, and sliding goes through them',
      (tester) async {
    await pump(tester);
    final finger = await tester.startGesture(tester.getCenter(_cover(1)));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(_key('film-peek'), findsOneWidget);
    expect(tester.widget<Text>(_key('film-peek-title')).data, 'Film 1');
    // The same finger, still down.
    await finger.moveBy(const Offset(-180, 0));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(_key('film-peek-title')).data, 'Film 3');
    await finger.up();
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(_key('film-peek-title')).data, 'Film 3');
    // It stays; now it scrolls like any row.
    await tester.drag(_key('film-peek'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(_key('film-peek-title')).data, 'Film 4');
    await tester.tap(_key('film-peek-open'));
    await tester.pumpAndSettle();
    expect(opened.single.filmId, 'tt4');
    expect(_key('film-peek'), findsNothing);
    expect(taps, 0);
  });

  testWidgets('Escape, the page behind and Back close it', (tester) async {
    await pump(tester);
    Future<void> hold() async {
      await tester.longPress(_cover(0));
      await tester.pumpAndSettle();
      expect(_key('film-peek'), findsOneWidget);
    }

    await hold();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(_key('film-peek-title')).data, 'Film 1');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(_key('film-peek'), findsNothing);

    await hold();
    await tester.tapAt(const Offset(20, 580));
    await tester.pumpAndSettle();
    expect(_key('film-peek'), findsNothing);

    await hold();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_key('film-peek'), findsNothing);
    expect(find.byType(CoverReel), findsOneWidget);
  });

  testWidgets('a tap is for the card, and a mouse has arrows', (tester) async {
    await pump(tester);
    await tester.tap(_cover(1));
    expect(taps, 1);
    expect(_key('reel-next'), findsNothing);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(_cover(1)));
    await mouse.moveBy(const Offset(4, 0));
    await tester.pumpAndSettle();
    expect(_key('reel-back'), findsNothing);
    await tester.tap(_key('reel-next'));
    await tester.pumpAndSettle();
    expect(_key('reel-back'), findsOneWidget);
    expect(taps, 1);
  });

  testWidgets('a short list stands still, without shade or arrows',
      (tester) async {
    await pump(tester, total: 3);
    // It came with all its covers.
    expect(asked, 0);
    await tester.drag(find.byType(CoverReel), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(tester.getRect(_cover(0)).left,
        closeTo(tester.getRect(find.byType(CoverReel)).left, .5));
    expect(_key('reel-next'), findsNothing);
  });

  testWidgets('a failed load is tried again by itself', (tester) async {
    offline = true;
    await pump(tester);
    expect(find.text('Film 4'), findsNothing);
    offline = false;
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(asked, 2);
    expect(find.text('Film 4'), findsOneWidget);
    // And that was all.
    await tester.pump(const Duration(minutes: 1));
    expect(asked, 2);
  });

  testWidgets('still offline, the next touch asks again', (tester) async {
    offline = true;
    await pump(tester);
    await tester.pump(const Duration(seconds: 5));
    expect(asked, 2);
    offline = false;
    await tester.drag(find.byType(CoverReel), const Offset(-100, 0));
    await tester.pumpAndSettle();
    expect(asked, 3);
    expect(find.text('Film 4'), findsOneWidget);
  });

  testWidgets('right to left it runs the other way', (tester) async {
    await pump(tester, direction: TextDirection.rtl);
    expect(tester.getRect(_cover(0)).right,
        closeTo(tester.getRect(find.byType(CoverReel)).right, .5));
    await tester.drag(find.byType(CoverReel), const Offset(300, 0));
    await tester.pumpAndSettle();
    final finger = await tester.startGesture(tester.getCenter(_cover(4)));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(_key('film-peek-title')).data, 'Film 4');
    await finger.up();
    await tester.pumpAndSettle();
  });
}
