import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/home/views/widgets/desktop_right_rail.dart';
import 'package:film_wise_mobile/features/home/views/widgets/pro_promo_card.dart';
import 'package:film_wise_mobile/features/pro/views/pro_pricing_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  Future<void> pump(WidgetTester tester, Widget child,
      {ThemeData? theme}) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: theme ?? AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          // The rail is 320 wide with its padding, so the card gets ~272.
          child: SizedBox(
            width: DesktopRightRail.width - 48,
            child: SingleChildScrollView(child: child),
          ),
        ),
      ),
    ));
    await tester.pump();
  }

  testWidgets('shows the badge, headline, perks and Upgrade', (tester) async {
    await pump(tester, const ProPromoCard());

    expect(tester.takeException(), isNull);
    for (final text in [
      en.proBadge,
      en.proTitle,
      en.proBody,
      en.proPerkStats,
      en.proPerkAlerts,
      en.proPerkNoAds,
      en.proUpgrade,
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    // A comfortable tap target.
    expect(
      tester.getSize(find.byKey(const ValueKey('pro-promo-upgrade'))).height,
      greaterThanOrEqualTo(44),
    );
  });

  testWidgets('Upgrade opens the full-screen pricing page', (tester) async {
    await pump(tester, const ProPromoCard());
    await tester.tap(find.byKey(const ValueKey('pro-promo-upgrade')));
    await tester.pumpAndSettle();
    expect(find.byType(ProPricingScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Upgrade runs the given action', (tester) async {
    var taps = 0;
    await pump(tester, ProPromoCard(onUpgrade: () => taps++));
    await tester.tap(find.byKey(const ValueKey('pro-promo-upgrade')));
    expect(taps, 1);
  });

  testWidgets('keeps its dark look in the light theme', (tester) async {
    await pump(tester, const ProPromoCard(), theme: AppTheme.light());
    final title = tester.widget<Text>(find.text(en.proTitle));
    expect(title.style?.color, Colors.white);
    expect(tester.takeException(), isNull);
  });
}
