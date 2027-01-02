import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/widgets/app_toast.dart';
import 'package:film_wise_mobile/core/widgets/collection_action_snackbar.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the film, what happened and Undo', (tester) async {
    await _pumpToastHost(tester);

    await tester.tap(find.text('Show toast'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final toast = find.byKey(const ValueKey('app-toast'));
    for (final words in ['Arrival', '2016', 'Added to To Watch', 'Undo']) {
      expect(find.descendant(of: toast, matching: find.text(words)),
          findsOneWidget);
    }
    expect(
        tester
            .widget<ToastMark>(
                find.descendant(of: toast, matching: find.byType(ToastMark)))
            .kind,
        ToastKind.done);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the button empties while the time runs out', (tester) async {
    await _pumpToastHost(tester);
    double left() => tester
        .widget<FractionallySizedBox>(
            find.byKey(const ValueKey('app-toast-time')))
        .widthFactor!;

    await tester.tap(find.text('Show toast'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    final full = left();
    await tester.pump(const Duration(seconds: 2));
    expect(full, greaterThan(.9));
    expect(left(), closeTo(.6, .1));
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Arrival'), findsNothing);
  });

  testWidgets('Undo invokes its callback and closes the toast', (tester) async {
    var undone = false;
    await _pumpToastHost(tester, onUndo: () => undone = true);

    await tester.tap(find.text('Show toast'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Undo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(undone, isTrue);
    expect(find.text('Arrival'), findsNothing);
  });

  testWidgets('pauses the timeout while hovered', (tester) async {
    await _pumpToastHost(tester);

    await tester.tap(find.text('Show toast'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(
      tester.getCenter(find.byKey(const ValueKey('app-toast'))),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Arrival'), findsOneWidget);

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Arrival'), findsNothing);
    await mouse.removePointer();
  });

  testWidgets('keeps the toast available with accessible navigation',
      (tester) async {
    await _pumpToastHost(tester, accessibleNavigation: true);

    await tester.tap(find.text('Show toast'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Arrival'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Arrival'), findsNothing);
  });
}

Future<void> _pumpToastHost(
  WidgetTester tester, {
  VoidCallback? onUndo,
  bool accessibleNavigation = false,
}) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          accessibleNavigation: accessibleNavigation,
        ),
        child: child!,
      ),
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  collectionActionSnackBar(
                    said: 'Added to To Watch',
                    title: 'Arrival',
                    year: '2016',
                    undoLabel: 'Undo',
                    onUndo: onUndo ?? () {},
                  ),
                );
              },
              child: const Text('Show toast'),
            ),
          ),
        ),
      ),
    ),
  );
}
