import 'package:film_wise_mobile/features/pro/views/pro_pricing_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  Future<void> pumpOpener(WidgetTester tester, Size size,
      {Locale locale = const Locale('en')}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => openProPricing(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('opens full screen with the headline, plans and a back arrow',
      (tester) async {
    await pumpOpener(tester, const Size(1280, 900));

    expect(tester.takeException(), isNull);
    expect(find.byType(ProPricingScreen), findsOneWidget);
    expect(
      tester.getSize(find.byType(ProPricingScreen)),
      const Size(1280, 900),
    );
    for (final text in [
      en.pricingPlanFree,
      en.pricingPlanCritic,
      en.pricingPlanAuteur,
      en.pricingMostChosen,
    ]) {
      expect(find.text(text), findsWidgets, reason: text);
    }
    // The back arrow sits in the top-left corner.
    final back = tester.getRect(find.byKey(const ValueKey('pro-pricing-back')));
    expect(back.left, lessThan(40));
    expect(back.top, lessThan(40));
    expect(back.height, greaterThanOrEqualTo(44));
  });

  testWidgets('yearly by default, Monthly switches the prices', (tester) async {
    await pumpOpener(tester, const Size(1280, 900));
    Text total() =>
        tester.widget<Text>(find.byKey(const ValueKey('pro-pricing-total')));

    // Critic is selected first.
    expect(total().data, r'$49.90');
    expect(find.text(en.pricingBilledYearly), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('pro-pricing-monthly')));
    await tester.pump();
    expect(total().data, r'$4.99');
    expect(find.text(en.pricingBilledMonthly), findsOneWidget);
  });

  testWidgets('picking a plan updates the details', (tester) async {
    await pumpOpener(tester, const Size(1280, 900));

    await tester.tap(find.byKey(const ValueKey('pro-plan-auteur')));
    await tester.pump();
    expect(
        find.text(en.pricingPanelTitle(en.pricingPlanAuteur)), findsOneWidget);
    expect(find.text(en.pricingFeatWords('8,000')), findsOneWidget);
    expect(find.text(en.pricingFeatFriends('1,000')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('pro-plan-free')));
    await tester.pump();
    expect(find.text(en.pricingPanelFreeTitle), findsOneWidget);
    expect(find.text(en.pricingFeatTaggedAds), findsOneWidget);
    expect(find.text(en.pricingNoPayment), findsOneWidget);
  });

  testWidgets('every plan promises no star ratings', (tester) async {
    await pumpOpener(tester, const Size(1280, 900));
    for (final key in ['free', 'critic', 'auteur']) {
      await tester.tap(find.byKey(ValueKey('pro-plan-$key')));
      await tester.pump();
      expect(find.text(en.pricingFeatNoStars), findsOneWidget, reason: key);
    }
  });

  testWidgets('upgrading says Pro is coming soon', (tester) async {
    await pumpOpener(tester, const Size(1280, 900));
    await tester.ensureVisible(find.byKey(const ValueKey('pro-pricing-cta')));
    await tester.tap(find.byKey(const ValueKey('pro-pricing-cta')));
    await tester.pump();
    expect(find.text(en.proComingSoon), findsOneWidget);
  });

  testWidgets('the back arrow closes the page', (tester) async {
    await pumpOpener(tester, const Size(1280, 900));
    await tester.tap(find.byKey(const ValueKey('pro-pricing-back')));
    await tester.pumpAndSettle();
    expect(find.byType(ProPricingScreen), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('fits a small phone without overflow', (tester) async {
    await pumpOpener(tester, const Size(360, 740));
    expect(tester.takeException(), isNull);
    await tester.drag(
      find.byKey(const ValueKey('pro-pricing-scroll')),
      const Offset(0, -2000),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('pro-pricing-cta')), findsOneWidget);
  });

  testWidgets('works right to left in Arabic', (tester) async {
    await pumpOpener(tester, const Size(390, 844), locale: const Locale('ar'));
    expect(tester.takeException(), isNull);
    // The back arrow moves to the top right, where reading starts.
    final back = tester.getRect(find.byKey(const ValueKey('pro-pricing-back')));
    expect(back.right, greaterThan(390 - 40));
  });
}
