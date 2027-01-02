import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/widgets/brand.dart';
import 'package:film_wise_mobile/core/widgets/shimmer_loading.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child,
      {Size size = const Size(390, 844)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ));
  }

  for (final shape in LoadingShape.values) {
    for (final size in const [Size(320, 200), Size(1400, 900)]) {
      testWidgets('${shape.name} fits $size, alone and in a column',
          (tester) async {
        await pump(tester, ShimmerLoading(shape), size: size);
        expect(tester.takeException(), isNull);
        // Where the height is free, and where it is asked for beforehand.
        await pump(
          tester,
          SingleChildScrollView(
            child: Column(children: [
              ShimmerLoading(shape),
              IntrinsicHeight(child: ShimmerLoading(shape)),
            ]),
          ),
          size: size,
        );
        expect(tester.takeException(), isNull);
        expect(
            find.byType(
                shape == LoadingShape.feelings ? ShimmerComb : ShimmerBox),
            findsWidgets);
      });
    }
  }

  testWidgets('the light runs, and says that it is loading', (tester) async {
    BrandMotion.enabled = true;
    addTearDown(() => BrandMotion.enabled = false);
    final handle = tester.ensureSemantics();
    await pump(tester, const ShimmerLoading(LoadingShape.rows));
    expect(tester.hasRunningAnimations, isTrue);
    expect(
        find.bySemanticsLabel(
            lookupAppLocalizations(const Locale('en')).overviewLoading),
        findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    handle.dispose();
  });
}
