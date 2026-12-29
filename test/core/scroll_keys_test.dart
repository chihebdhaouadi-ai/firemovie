import 'package:film_wise_mobile/core/scroll_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final _nav = GlobalKey<NavigatorState>();

Future<ScrollController> _pump(WidgetTester tester, {int lines = 1}) async {
  final scroll = ScrollController();
  addTearDown(scroll.dispose);
  bool onKey(KeyEvent event) => scrollPageByKey(event, _nav.currentState!);
  HardwareKeyboard.instance.addHandler(onKey);
  addTearDown(() => HardwareKeyboard.instance.removeHandler(onKey));
  await tester.pumpWidget(MaterialApp(
    navigatorKey: _nav,
    home: Scaffold(
      body: Column(
        children: [
          TextField(maxLines: lines),
          TextButton(onPressed: () {}, child: const Text('button')),
          Expanded(
            child: ListView(
              controller: scroll,
              children: [
                for (var i = 0; i < 100; i++)
                  SizedBox(height: 50, child: Text('row $i')),
              ],
            ),
          ),
        ],
      ),
    ),
  ));
  return scroll;
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the keys scroll a page nobody clicked in', (tester) async {
    final scroll = await _pump(tester);
    final page = scroll.position.viewportDimension * .85;
    await _press(tester, LogicalKeyboardKey.pageDown);
    expect(scroll.offset, closeTo(page, .1));
    await _press(tester, LogicalKeyboardKey.space);
    expect(scroll.offset, closeTo(page * 2, .1));
    await _press(tester, LogicalKeyboardKey.pageUp);
    expect(scroll.offset, closeTo(page, .1));
    await _press(tester, LogicalKeyboardKey.end);
    expect(scroll.offset, scroll.position.maxScrollExtent);
    await _press(tester, LogicalKeyboardKey.home);
    expect(scroll.offset, 0);
    await _press(tester, LogicalKeyboardKey.pageUp);
    expect(scroll.offset, 0);
  });

  testWidgets('typing keeps its keys; Page Down still works from search',
      (tester) async {
    final scroll = await _pump(tester);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    for (final key in [
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.end,
    ]) {
      await _press(tester, key);
      expect(scroll.offset, 0, reason: key.debugName);
    }
    await _press(tester, LogicalKeyboardKey.pageDown);
    expect(scroll.offset, greaterThan(0));
  });

  testWidgets('a long text field keeps Page Down as well', (tester) async {
    final scroll = await _pump(tester, lines: 3);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await _press(tester, LogicalKeyboardKey.pageDown);
    expect(scroll.offset, 0);
  });

  testWidgets('a focused button keeps Space, a dialog keeps every key',
      (tester) async {
    final scroll = await _pump(tester);
    Focus.of(tester.element(find.text('button'))).requestFocus();
    await tester.pump();
    await _press(tester, LogicalKeyboardKey.space);
    expect(scroll.offset, 0);

    showDialog<void>(
      context: _nav.currentContext!,
      builder: (_) => const AlertDialog(title: Text('on top')),
    ).ignore();
    await tester.pumpAndSettle();
    await _press(tester, LogicalKeyboardKey.pageDown);
    expect(scroll.offset, 0);
  });

  testWidgets('browser shortcuts are left alone', (tester) async {
    final scroll = await _pump(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await _press(tester, LogicalKeyboardKey.pageDown);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    expect(scroll.offset, 0);
  });
}
