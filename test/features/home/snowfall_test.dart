import 'package:film_wise_mobile/features/home/views/widgets/calm/snowfall.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _snow = find.byKey(const ValueKey('snowfall'));

Widget _bar({VoidCallback? onTap, bool covered = false}) => MaterialApp(
      home: TickerMode(
        enabled: !covered,
        child: Align(
          alignment: Alignment.topCenter,
          child: Snowfall(
            child: GestureDetector(
              onTap: onTap,
              child: Container(height: 68, color: Colors.black),
            ),
          ),
        ),
      ),
    );

/// Whether the snow asks to be drawn again within a tenth of a second.
Future<bool> _falls(WidgetTester tester) async {
  final painter = tester.widget<CustomPaint>(_snow).painter!;
  var drawn = 0;
  void count() => drawn++;
  painter.addListener(count);
  await tester.pump(const Duration(milliseconds: 100));
  painter.removeListener(count);
  return drawn > 0;
}

void main() {
  setUp(() => Snowfall.enabled = true);
  tearDown(() => Snowfall.enabled = false);

  testWidgets('falls over the bar, keeps its size and lets taps through',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(_bar(onTap: () => taps++));

    expect(await _falls(tester), isTrue);
    expect(tester.getSize(find.byType(Snowfall)).height, 68);
    expect(tester.renderObject(_snow), paints..circle());
    expect(tester.renderObject(_snow), paints..path());
    await tester.tapAt(const Offset(400, 30));
    expect(taps, 1);
  });

  testWidgets('rests while the bar is covered or the app is away',
      (tester) async {
    await tester.pumpWidget(_bar(covered: true));
    expect(await _falls(tester), isFalse);

    await tester.pumpWidget(_bar());
    expect(await _falls(tester), isTrue);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    expect(await _falls(tester), isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(await _falls(tester), isTrue);
  });

  testWidgets('no snow when the device asks for reduced motion',
      (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(_bar());

    expect(_snow, findsNothing);
  });
}
