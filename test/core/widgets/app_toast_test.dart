import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/widgets/app_toast.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const toast = ValueKey('app-toast');

  Future<ScaffoldMessengerState> pumpPage(WidgetTester tester,
      {double width = 400, TextDirection direction = TextDirection.ltr}) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      builder: (context, child) => Directionality(
          textDirection: direction, child: ToastWidth(child: child!)),
      home: const Scaffold(body: Text('Page')),
    ));
    return tester.state(find.byType(ScaffoldMessenger));
  }

  Future<void> arrive(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('is as wide as its words, in the middle', (tester) async {
    for (final width in [400.0, 1200.0]) {
      final messenger = await pumpPage(tester, width: width);
      messenger.toast('Copied');
      await arrive(tester);
      final box = tester.getRect(find.byKey(toast));
      expect(box.width, lessThan(220));
      expect(box.center.dx, closeTo(width / 2, 1));
      messenger.removeCurrentSnackBar();
      await tester.pump();
    }
  });

  testWidgets('long words wrap and fit, in both directions', (tester) async {
    for (final direction in TextDirection.values) {
      final messenger =
          await pumpPage(tester, width: 320, direction: direction);
      messenger.toast('Something rather long to say ' * 3,
          kind: ToastKind.failed,
          action: ToastAction(label: 'Try again', onPressed: () {}));
      await arrive(tester);
      expect(tester.takeException(), isNull);
      final box = tester.getRect(find.byKey(toast));
      expect(box.left, greaterThanOrEqualTo(0));
      expect(box.right, lessThanOrEqualTo(320));
      messenger.removeCurrentSnackBar();
      await tester.pump();
    }
  });

  testWidgets('a new message takes the place of the last', (tester) async {
    final messenger = await pumpPage(tester);
    messenger.toast('First');
    await arrive(tester);
    messenger.toastFailed('Second');
    await arrive(tester);
    await arrive(tester);
    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
    expect(tester.widget<ToastMark>(find.byType(ToastMark)).kind,
        ToastKind.failed);
  });

  testWidgets('leaves by itself, but not from under the mouse', (tester) async {
    final messenger = await pumpPage(tester);
    messenger.toast('Copied');
    await arrive(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byKey(toast)));
    await tester.pump(const Duration(seconds: 8));
    expect(find.text('Copied'), findsOneWidget);
    await mouse.moveTo(Offset.zero);
    await tester.pump(const Duration(seconds: 4));
    await arrive(tester);
    expect(find.text('Copied'), findsNothing);
    await mouse.removePointer();
  });

  testWidgets('stays one message when a page opens under it', (tester) async {
    final messenger = await pumpPage(tester);
    final closed = <SnackBarClosedReason>[];
    messenger.toast('Saved').closed.then(closed.add);
    await arrive(tester);
    tester.state<NavigatorState>(find.byType(Navigator)).push(
        MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('Next'))));
    await arrive(tester);
    await arrive(tester);
    expect(find.text('Saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await arrive(tester);
    expect(find.text('Saved'), findsNothing);
    expect(closed, [SnackBarClosedReason.timeout]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('stays above a field at the bottom, while that is on show',
      (tester) async {
    final messenger = await pumpPage(tester);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    Widget page(String name, {double? field}) => Scaffold(
          body: Column(children: [
            Expanded(child: Text(name)),
            if (field != null)
              ToastFloor(child: SizedBox(key: ValueKey(name), height: field)),
          ]),
        );
    Future<double> bottom() async {
      messenger.toast('Saved');
      await arrive(tester);
      await arrive(tester);
      final at = tester.getRect(find.byKey(toast).last).bottom;
      messenger.removeCurrentSnackBar();
      await tester.pump();
      return at;
    }

    expect(await bottom(), 790);
    navigator
        .push(MaterialPageRoute<void>(builder: (_) => page('Chat', field: 70)));
    await tester.pumpAndSettle();
    expect(await bottom(), 720);
    // Covered by a page without one.
    navigator.push(MaterialPageRoute<void>(builder: (_) => page('Film')));
    await tester.pumpAndSettle();
    expect(await bottom(), 790);
    navigator.pop();
    await tester.pumpAndSettle();
    expect(await bottom(), 720);
    navigator.pop();
    await tester.pumpAndSettle();
    expect(await bottom(), 790);
    expect(tester.takeException(), isNull);
  });
}
