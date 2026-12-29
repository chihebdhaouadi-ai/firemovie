import 'package:film_wise_mobile/account/views/widgets/cinema_slideshow.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

void main() {
  testWidgets('the photos change on their own and can be paused',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Material(child: CinemaSlideshow()),
    ));
    await tester.pump(const Duration(seconds: 1));

    Image current() => tester
        .widgetList<Image>(find.descendant(
          of: find.byType(CinemaSlideshow),
          matching: find.byType(Image),
        ))
        .last;
    expect((current().image as AssetImage).assetName, loginSlides.first);

    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(seconds: 2));
    expect((current().image as AssetImage).assetName, loginSlides[1]);

    await tester.tap(find.byTooltip(_en.authSlideshowPause));
    await tester.pump();
    expect(find.byTooltip(_en.authSlideshowPlay), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    expect((current().image as AssetImage).assetName, loginSlides[1]);
  });
}
