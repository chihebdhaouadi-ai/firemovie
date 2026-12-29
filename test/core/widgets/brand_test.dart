import 'package:film_wise_mobile/core/widgets/brand.dart';
import 'package:film_wise_mobile/core/widgets/shimmer_loading.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.dark,
}) =>
    tester.pumpWidget(MaterialApp(
      theme: ThemeData(brightness: brightness),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Center(child: child)),
    ));

String _file(WidgetTester tester) =>
    (tester.widget<LottieBuilder>(find.byType(LottieBuilder)).lottie
            as AssetLottie)
        .assetName;

void main() {
  tearDown(() => BrandMotion.enabled = false);

  testWidgets('the logo follows the theme, unless told what is behind it',
      (tester) async {
    await _pump(tester, const BrandLogo());
    expect(_file(tester), 'assets/lottie/bfilm_logo_dark.json');
    await _pump(tester, const BrandLogo(), brightness: Brightness.light);
    await tester.pumpAndSettle();
    expect(_file(tester), 'assets/lottie/bfilm_logo_light.json');
    await _pump(tester, const BrandLogo(dark: true),
        brightness: Brightness.light);
    expect(_file(tester), 'assets/lottie/bfilm_logo_dark.json');
    expect(find.bySemanticsLabel('BFilm'), findsOneWidget);
  });

  testWidgets('only the bee where there is no room for the name',
      (tester) async {
    await _pump(tester, const BrandLogo(height: 40));
    final whole = tester.getSize(find.byType(BrandLogo));
    await _pump(tester, const BrandLogo(height: 40, nameless: true));
    final bee = tester.getSize(find.byType(BrandLogo));
    expect(whole.height, 40);
    expect(bee.height, 40);
    expect(bee.width, lessThan(whole.width / 2.5));
  });

  testWidgets('every drawing loads and moves', (tester) async {
    BrandMotion.enabled = true;
    for (final brightness in Brightness.values) {
      await tester.runAsync(() async {
        await _pump(
          tester,
          const Column(children: [BrandLogo(), BrandLogo(nameless: true)]),
          brightness: brightness,
        );
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();
      final drawings = find.byType(RawLottie);
      expect(drawings, findsNWidgets(2));
      List<double> at() => [
            for (final drawing in tester.widgetList<RawLottie>(drawings))
              drawing.progress,
          ];
      final before = at();
      await tester.pump(const Duration(milliseconds: 500));
      final after = at();
      // The name stands still; the bee moves.
      expect(after[0], before[0]);
      expect(after[1], isNot(before[1]));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('it stands still for people who want less motion',
      (tester) async {
    BrandMotion.enabled = true;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _pump(tester, const ShimmerLoading(LoadingShape.rows));
    await tester.pumpAndSettle();
    expect(BrandMotion.on, isFalse);
  });
}
