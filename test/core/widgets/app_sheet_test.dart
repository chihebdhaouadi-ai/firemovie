import 'package:film_wise_mobile/core/widgets/app_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester, {
  Size size = const Size(1280, 800),
  bool menu = false,
  Alignment at = Alignment.center,
  void Function(String?)? onResult,
}) async {
  LastClick.listen();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Align(
        alignment: at,
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final picked = await showAppSheet<String>(
                context: context,
                menu: menu,
                builder: (context) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final choice in ['one', 'two', 'three'])
                      ListTile(
                        title: Text(choice),
                        onTap: () => Navigator.of(context).pop(choice),
                      ),
                  ],
                ),
              );
              onResult?.call(picked);
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

final _panel = find.byKey(const ValueKey('app-panel'));

void main() {
  testWidgets('phones keep the bottom sheet', (tester) async {
    await _pump(tester, size: const Size(390, 844), menu: true);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(_panel, findsNothing);
  });

  testWidgets('wide windows get a panel in the middle that returns the choice',
      (tester) async {
    String? picked;
    await _pump(tester, onResult: (value) => picked = value);
    expect(find.byType(BottomSheet), findsNothing);
    expect(tester.getCenter(_panel), const Offset(640, 400));
    await tester.tap(find.text('two'));
    await tester.pumpAndSettle();
    expect(picked, 'two');
    expect(_panel, findsNothing);
  });

  testWidgets('a menu opens by the click and stays inside the window',
      (tester) async {
    for (final at in [
      Alignment.topLeft,
      Alignment.topRight,
      Alignment.bottomLeft,
      Alignment.bottomRight,
    ]) {
      await _pump(tester, menu: true, at: at);
      final panel = tester.getRect(_panel);
      final button = tester.getCenter(find.text('open'));
      expect(
          const Rect.fromLTWH(0, 0, 1280, 800).contains(panel.topLeft), isTrue,
          reason: '$at');
      expect(panel.right, lessThanOrEqualTo(1280), reason: '$at');
      expect(panel.bottom, lessThanOrEqualTo(800), reason: '$at');
      // Its nearest corner is beside the click.
      final near = Offset(
        button.dx.clamp(panel.left, panel.right),
        button.dy.clamp(panel.top, panel.bottom),
      );
      expect((near - button).distance, lessThan(20), reason: '$at');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_panel, findsNothing, reason: '$at');
    }
  });
}
