import 'dart:io';

import 'package:film_wise_mobile/core/ios_motion.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/theme/text_size.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/calm_controls.dart';
import 'package:film_wise_mobile/features/home/views/widgets/ios_poster_flight.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';

final _ios = TargetPlatformVariant.only(TargetPlatform.iOS);
final _android = TargetPlatformVariant.only(TargetPlatform.android);

Future<void> _pump(WidgetTester tester, Widget child, {bool still = false}) =>
    tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: page!,
      ),
      home: Scaffold(body: child),
    ));

double _opacity(WidgetTester tester, String text) => tester
    .widgetList<FadeTransition>(find.ancestor(
        of: find.text(text), matching: find.byType(FadeTransition)))
    .fold(1, (all, fade) => all * fade.opacity.value);

void main() {
  test('springs start at nothing and end in place', () {
    for (final curve in [IosMotion.spring, IosMotion.smooth]) {
      expect(curve.transform(0), 0);
      expect(curve.transform(1), 1);
      // No jump where the curve snaps to its end.
      expect(curve.transform(.999), closeTo(1, .01));
    }
    final way = [for (var t = 0; t <= 100; t++) t / 100];
    expect(way.map(IosMotion.spring.transform).any((v) => v > 1), isTrue);
    expect(way.map(IosMotion.smooth.transform).every((v) => v <= 1), isTrue);
  });

  test('iPhone text is a little smaller, small text and larger text keep up',
      () {
    const plain = IosTextScaler(TextScaler.noScaling);
    expect(plain.scale(17), closeTo(15.98, .01));
    expect(plain.scale(12), 12);
    expect(plain.scale(10.5), 10.5);
    const large = IosTextScaler(TextScaler.linear(1.5));
    expect(large.scale(17), closeTo(15.98 * 1.5, .01));
    expect(large.scale(12), 18);
  });

  test('the burst is a drawing Lottie can play', () async {
    final drawing = await LottieComposition.fromBytes(
        File(IosBurst.asset).readAsBytesSync());
    expect(drawing.duration.inMilliseconds, closeTo(700, 30));
    expect(drawing.warnings, isEmpty);
  });

  group('press', () {
    Future<double> pressed(WidgetTester tester, {bool still = false}) async {
      await _pump(
        tester,
        Center(
          child: CalmTap(
            onTap: () {},
            builder: (_, __) => const SizedBox(width: 80, height: 44),
          ),
        ),
        still: still,
      );
      final finger =
          await tester.startGesture(tester.getCenter(find.byType(CalmTap)));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 200));
      final scale = find.byType(AnimatedScale).evaluate().isEmpty
          ? 1.0
          : tester.getSize(find.byType(CalmTap)).width == 80
              ? tester
                  .widget<ScaleTransition>(find.descendant(
                      of: find.byType(AnimatedScale),
                      matching: find.byType(ScaleTransition)))
                  .scale
                  .value
              : 1.0;
      await finger.up();
      await tester.pumpAndSettle();
      if (find.byType(AnimatedScale).evaluate().isNotEmpty) {
        expect(
            tester
                .widget<ScaleTransition>(find.descendant(
                    of: find.byType(AnimatedScale),
                    matching: find.byType(ScaleTransition)))
                .scale
                .value,
            1);
      }
      return scale;
    }

    testWidgets('a button sinks under the finger and comes back', variant: _ios,
        (tester) async {
      expect(await pressed(tester), closeTo(.93, .001));
    });
    testWidgets('nothing sinks elsewhere', variant: _android, (tester) async {
      expect(await pressed(tester), 1);
    });
  });

  group('arrival', () {
    const child = IosAppear(child: Text('here'));

    testWidgets('fades in, then stays', variant: _ios, (tester) async {
      await _pump(tester, child);
      expect(_opacity(tester, 'here'), lessThan(.1));
      await tester.pumpAndSettle();
      expect(_opacity(tester, 'here'), 1);
    });
    testWidgets('is there at once with reduced motion', variant: _ios,
        (tester) async {
      await _pump(tester, child, still: true);
      expect(_opacity(tester, 'here'), 1);
    });
    testWidgets('is there at once elsewhere', variant: _android,
        (tester) async {
      await _pump(tester, child);
      expect(_opacity(tester, 'here'), 1);
    });
    testWidgets('waits for the page when a poster is on its way', variant: _ios,
        (tester) async {
      await _pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => const Scaffold(
                  body: IosAppear(afterPage: true, child: Text('title'))),
            )),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
          tester
              .widget<FadeTransition>(find
                  .ancestor(
                      of: find.text('title'),
                      matching: find.byType(FadeTransition))
                  .first)
              .opacity
              .value,
          0);
      await tester.pumpAndSettle();
      expect(_opacity(tester, 'title'), 1);
    });
  });

  testWidgets('a page pulled down stays under the finger, its picture grown',
      variant: _ios, (tester) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await _pump(
      tester,
      SingleChildScrollView(
        controller: scroll,
        // As on a profile: what is built inside is laid out again.
        child: LayoutBuilder(
          builder: (context, _) => const Column(children: [
            IosStretch(
              height: 200,
              child: ColoredBox(key: Key('picture'), color: Colors.red),
            ),
            SizedBox(height: 2000),
          ]),
        ),
      ),
    );
    final finger = await tester.startGesture(const Offset(200, 300));
    for (var i = 0; i < 6; i++) {
      await finger.moveBy(const Offset(0, 40));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(scroll.offset, lessThan(-80));
    final picture = tester.getRect(find.byKey(const Key('picture')));
    expect(picture.top, closeTo(0, .5));
    expect(picture.bottom, closeTo(200 - scroll.offset, .5));
    await finger.up();
    await tester.pumpAndSettle();
    expect(scroll.offset, 0);
    expect(tester.getRect(find.byKey(const Key('picture'))).height, 200);
  });

  group('a like', () {
    Widget like(bool on) => Center(
          child: IosBurst(
            on: on,
            color: Colors.pink,
            size: 66,
            child: const Icon(Icons.favorite),
          ),
        );
    Finder burst() => find.byType(LottieBuilder);

    testWidgets('bursts once, not on arrival', variant: _ios, (tester) async {
      await _pump(tester, like(true));
      expect(burst(), findsNothing);
      await _pump(tester, like(false));
      await _pump(tester, like(true));
      await tester.pump(const Duration(milliseconds: 100));
      expect(burst(), findsOneWidget);
      // It hangs over its button without moving what is around it.
      expect(tester.getSize(find.byType(IosBurst)), const Size.square(24));
      await tester.pumpAndSettle();
      expect(burst(), findsNothing);
    });
    testWidgets('stays quiet with reduced motion', variant: _ios,
        (tester) async {
      await _pump(tester, like(false), still: true);
      await _pump(tester, like(true), still: true);
      await tester.pump(const Duration(milliseconds: 100));
      expect(burst(), findsNothing);
    });
  });

  testWidgets('the same film twice on a page: each poster flies by itself',
      variant: _ios, (tester) async {
    final tags = <Object?>[];
    Widget poster() => Builder(builder: (context) {
          final tag = iosPosterTag(context, 'tt1');
          tags.add(tag);
          return IosPosterHero(
            tag: tag,
            url: null,
            child: const SizedBox(width: 40, height: 60),
          );
        });
    await _pump(tester, Column(children: [poster(), poster()]));
    expect(tags.toSet(), hasLength(2));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        body: Hero(tag: tags.first!, child: const SizedBox.expand()),
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('posters do not fly with reduced motion', variant: _ios,
      (tester) async {
    await _pump(
      tester,
      Builder(builder: (context) {
        expect(iosPosterTag(context, 'tt1'), isNull);
        return const SizedBox();
      }),
      still: true,
    );
  });
}
