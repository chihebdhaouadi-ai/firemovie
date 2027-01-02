import 'package:film_wise_mobile/features/home/views/widgets/calm/calm_top_bar.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpBar(WidgetTester tester, Locale locale, double width,
      {bool guest = true}) async {
    tester.view.physicalSize = Size(width, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: CalmTopBar(
          search: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: const SizedBox(
                key: ValueKey('search'), width: double.infinity, height: 42),
          ),
          onSignIn: guest ? () {} : null,
          onJoin: guest ? () {} : null,
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('guests read both buttons in full ($locale)', (tester) async {
      // What is left of a 1104 px window beside the side panel.
      await pumpBar(tester, locale, 858);
      expect(tester.takeException(), isNull);
      for (final key in ['calm-sign-in', 'calm-join']) {
        final text = tester.renderObject<RenderParagraph>(find.descendant(
            of: find.byKey(ValueKey(key)), matching: find.byType(RichText)));
        expect(text.didExceedMaxLines, isFalse, reason: key);
        expect(text.size.width,
            greaterThanOrEqualTo(text.getMaxIntrinsicWidth(40).floor()),
            reason: key);
      }
      final search = tester.getRect(find.byKey(const ValueKey('search')));
      for (final key in ['calm-sign-in', 'calm-join']) {
        expect(search.overlaps(tester.getRect(find.byKey(ValueKey(key)))),
            isFalse);
      }
      expect(search.width, greaterThan(200));
    });
  }

  testWidgets('search is in the middle when there is room', (tester) async {
    await pumpBar(tester, const Locale('en'), 1400);
    expect(tester.getCenter(find.byKey(const ValueKey('search'))).dx, 700);
    await pumpBar(tester, const Locale('en'), 858, guest: false);
    expect(tester.getCenter(find.byKey(const ValueKey('search'))).dx, 429);
  });
}
