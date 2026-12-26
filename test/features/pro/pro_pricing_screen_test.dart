import 'package:film_wise_mobile/core/session.dart';
import 'package:film_wise_mobile/features/pro/data/paddle_checkout.dart';
import 'package:film_wise_mobile/features/pro/data/pro_repository.dart';
import 'package:film_wise_mobile/features/pro/views/pro_pricing_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  Future<void> pumpOpener(WidgetTester tester, Size size,
      {Locale locale = const Locale('en'), Widget? screen}) async {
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
              onPressed: () => screen == null
                  ? openProPricing(context)
                  : Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => screen)),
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
    for (final text in [en.pricingPlanFree, en.proLabel]) {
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

    // Pro is selected first.
    expect(total().data, r'$24.99');
    expect(find.text(en.pricingBilledYearly), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('pro-pricing-monthly')));
    await tester.pump();
    expect(total().data, r'$2.99');
    expect(find.text(en.pricingBilledMonthly), findsOneWidget);
  });

  testWidgets('picking a plan updates the details', (tester) async {
    await pumpOpener(tester, const Size(1280, 900));
    expect(find.text(en.proPerkNoAds), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('pro-plan-free')));
    await tester.pump();
    expect(find.text(en.pricingPanelFreeTitle), findsOneWidget);
    expect(find.text(en.pricingFeatTaggedAds), findsOneWidget);
    expect(find.text(en.pricingNoPayment), findsOneWidget);
  });

  testWidgets('every plan promises no star ratings', (tester) async {
    await pumpOpener(tester, const Size(1280, 900));
    for (final key in ['free', 'pro']) {
      await tester.tap(find.byKey(ValueKey('pro-plan-$key')));
      await tester.pump();
      expect(find.text(en.pricingFeatNoStars), findsOneWidget, reason: key);
    }
  });

  Future<void> upgrade(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const ValueKey('pro-pricing-cta')));
    await tester.tap(find.byKey(const ValueKey('pro-pricing-cta')));
    await tester.pump();
  }

  testWidgets('where there is no checkout, Pro is coming soon', (tester) async {
    await pumpOpener(tester, const Size(1280, 900));
    await upgrade(tester);
    expect(find.text(en.proComingSoon), findsOneWidget);
  });

  group('signed in, on the web', () {
    setUp(() => Session.token = 'token');
    tearDown(Session.clear);

    const offer = ProCheckout(
      environment: 'sandbox',
      clientToken: 'test_token',
      monthlyPriceId: 'pri_month',
      yearlyPriceId: 'pri_year',
      customData: {'user': 'signed'},
      email: 'dana@example.com',
    );

    testWidgets('buys the chosen period and waits for the server',
        (tester) async {
      final repository =
          FakeProRepository(const ProStatus(isPro: false, checkout: offer));
      final checkout = _FakeCheckout(
          onPaid: () => repository.current = const ProStatus(isPro: true));
      await pumpOpener(tester, const Size(1280, 900),
          screen: ProPricingScreen(repository: repository, checkout: checkout));

      await upgrade(tester);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(checkout.yearly, isTrue);
      expect(find.text(en.proOwned), findsOneWidget);
      final button = tester
          .widget<FilledButton>(find.byKey(const ValueKey('pro-pricing-cta')));
      expect(button.onPressed, isNull);
    });

    testWidgets('closing without paying changes nothing', (tester) async {
      final checkout = _FakeCheckout(paid: false);
      await pumpOpener(tester, const Size(1280, 900),
          screen: ProPricingScreen(
              repository: FakeProRepository(
                  const ProStatus(isPro: false, checkout: offer)),
              checkout: checkout));
      await upgrade(tester);
      await tester.pumpAndSettle();
      expect(find.text(en.proUpgrade), findsOneWidget);
    });

    testWidgets('says so when the checkout cannot open', (tester) async {
      await pumpOpener(tester, const Size(1280, 900),
          screen: ProPricingScreen(
              repository: FakeProRepository(
                  const ProStatus(isPro: false, checkout: offer)),
              checkout: _FakeCheckout(fails: true)));
      await upgrade(tester);
      await tester.pumpAndSettle();
      expect(find.text(en.proCheckoutFailed), findsOneWidget);
    });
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

class _FakeCheckout implements PaddleCheckout {
  _FakeCheckout({this.paid = true, this.fails = false, this.onPaid});

  final bool paid;
  final bool fails;
  final VoidCallback? onPaid;
  bool? yearly;

  @override
  bool get isSupported => true;

  @override
  Future<bool> open(
    ProCheckout checkout, {
    required bool yearly,
    required String locale,
  }) async {
    if (fails) throw StateError('no Paddle');
    this.yearly = yearly;
    if (paid) onPaid?.call();
    return paid;
  }
}
