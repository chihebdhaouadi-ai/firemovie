import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/games/views/games_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('an empty place that says so, at every size and language',
      (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    for (final locale in AppLocalizations.supportedLocales) {
      for (final (size, scale) in const [
        (Size(320, 568), 2.0),
        (Size(1280, 800), 1.0),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(MaterialApp(
          key: UniqueKey(),
          theme: AppTheme.dark(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const GamesScreen(),
        ));
        await tester.pump(const Duration(milliseconds: 200));
        final l10n = lookupAppLocalizations(locale);
        expect(find.text(l10n.navChallenges), findsOneWidget);
        expect(find.text(l10n.gamesSoon), findsOneWidget);
        expect(tester.takeException(), isNull, reason: '$locale $size');
      }
    }
    // Nothing keeps drawing once it is left.
    await tester.pumpWidget(const SizedBox());
  });
}
