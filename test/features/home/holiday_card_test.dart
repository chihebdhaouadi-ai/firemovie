import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/explore_side.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/holiday_card.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/snowfall.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _christmas = DateTime(2026, 12, 25);

Future<void> _pump(
  WidgetTester tester, {
  required DateTime today,
  double width = 700,
  double textScale = 1,
  Locale locale = const Locale('en'),
  VoidCallback? onJoin,
  VoidCallback? onSignIn,
}) =>
    tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: GuestWelcome(
                  today: today, onJoin: onJoin, onSignIn: onSignIn),
            ),
          ),
        ),
      ),
    ));

void main() {
  test('Christmas is from 1 December to 10 January', () {
    expect(HolidayCard.inSeason(DateTime(2026, 11, 30)), isFalse);
    expect(HolidayCard.inSeason(DateTime(2026, 12, 1)), isTrue);
    expect(HolidayCard.inSeason(DateTime(2027, 1, 10)), isTrue);
    expect(HolidayCard.inSeason(DateTime(2027, 1, 11)), isFalse);
  });

  testWidgets('the plain card comes back after the season', (tester) async {
    await _pump(tester, today: DateTime(2027, 6, 1));
    expect(find.byType(HolidayCard), findsNothing);
    expect(find.byKey(const ValueKey('guest-join')), findsOneWidget);
  });

  testWidgets('its buttons work', (tester) async {
    final taps = <String>[];
    await _pump(
      tester,
      today: _christmas,
      onJoin: () => taps.add('join'),
      onSignIn: () => taps.add('sign in'),
    );
    await tester.tap(find.byKey(const ValueKey('guest-join')));
    await tester.tap(find.byKey(const ValueKey('guest-sign-in')));
    expect(taps, ['join', 'sign in']);
  });

  testWidgets('fits phones, large text and every language', (tester) async {
    for (final locale in AppLocalizations.supportedLocales) {
      for (final (width, scale) in [(288.0, 1.0), (288.0, 2.0), (700.0, 1.5)]) {
        await _pump(tester,
            today: _christmas, width: width, textScale: scale, locale: locale);
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$locale $width $scale');
      }
    }
  });

  testWidgets('moves with the snow, and stops with it', (tester) async {
    Snowfall.enabled = true;
    addTearDown(() => Snowfall.enabled = false);
    await _pump(tester, today: _christmas);
    double angle() => tester
        .widgetList<Transform>(find.byType(Transform))
        .map((it) => it.transform.entry(1, 0))
        .firstWhere((it) => it != 0, orElse: () => 0);
    final before = angle();
    await tester.pump(const Duration(milliseconds: 500));
    expect(angle(), isNot(before));
    // Nothing keeps ticking once it is gone.
    await tester.pumpWidget(const SizedBox());
  });
}
