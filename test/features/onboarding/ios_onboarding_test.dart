import 'dart:convert';

import 'package:film_wise_mobile/account/views/widgets/ios_auth_shell.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/widgets/brand.dart';
import 'package:film_wise_mobile/features/find/data/api_client.dart';
import 'package:film_wise_mobile/features/onboarding/data/onboarding_repository.dart';
import 'package:film_wise_mobile/features/onboarding/views/onboarding_screen.dart';
import 'package:film_wise_mobile/features/onboarding/views/widgets/top_five_tray.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final _en = lookupAppLocalizations(const Locale('en'));
final _ios = TargetPlatformVariant.only(TargetPlatform.iOS);
final _continue = find.byKey(const ValueKey('onboarding-continue'));

// A 1x1 PNG.
final _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

Future<http.Response> _answer(http.Request request) async {
  final body = switch (request.url.path) {
    '/api/films/genres/' => [
        for (var i = 1; i <= 12; i++) {'id': i, 'name': 'Genre $i'},
      ],
    '/api/films/browse/' => {
        'page': 1,
        'total_pages': 1,
        'total_results': 9,
        'results': [
          for (var i = 1; i <= 9; i++)
            {
              'film_id': 'tt$i',
              'title': 'Film $i',
              'year': 1999,
              'poster_url': 'https://example.com/$i.jpg',
              'in_lists': <String>[],
            },
        ],
      },
    '/api/takes/leaderboard/' => {
        'period': 'all',
        'entries': [
          {'rank': 1, 'user_id': 5, 'username': 'cinephile', 'reviews': 3},
        ],
        'me': null,
      },
    '/api/social/friend-requests' => {'id': 1, 'status': 'pending'},
    _ => {'film_id': 'tt1', 'list_type': 'top_5', 'slot': 1},
  };
  return http.Response(jsonEncode(body), 200,
      headers: const {'content-type': 'application/json'});
}

Future<void> _pump(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  Locale locale = const Locale('en'),
  double text = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(MaterialApp(
    locale: locale,
    theme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: OnboardingScreen(
      repository: OnboardingRepository(
          client: ApiClient(httpClient: MockClient(_answer))),
      beePicture: (_) async => _png,
    ),
    routes: {'/home': (_) => const Text('home screen')},
  ));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

int _at(WidgetTester tester) =>
    tester.widget<IosSteps>(find.byType(IosSteps)).at;

void main() {
  setUp(() => BrandMotion.enabled = false);

  testWidgets('all the way: a face, genres, a top 5, people, in', variant: _ios,
      (tester) async {
    await _pump(tester);
    expect(find.text(_en.onboardingFaceTitle), findsOneWidget);
    expect(_at(tester), 1);
    await _tap(tester, _continue);

    // Nothing to go on with until a genre is picked.
    expect(find.text(_en.onboardingGenresTitle), findsOneWidget);
    await _tap(tester, _continue);
    expect(_at(tester), 2);
    await _tap(tester, find.text(_en.genreName('g1', 'Genre 1')));
    await _tap(tester, _continue);

    // The tray fills, and gives a place back when tapped.
    expect(_at(tester), 3);
    await _tap(tester, find.byKey(const ValueKey('film-tt1')));
    await _tap(tester, find.byKey(const ValueKey('film-tt2')));
    expect(tester.widget<TopFiveTray>(find.byType(TopFiveTray)).films,
        hasLength(2));
    await _tap(tester, find.byKey(const ValueKey('tray-tt1')));
    expect(find.byKey(const ValueKey('tray-tt1')), findsNothing);
    expect(find.byKey(const ValueKey('tray-tt2')), findsOneWidget);
    await _tap(tester, _continue);

    expect(_at(tester), 4);
    await _tap(tester, find.byKey(const ValueKey('follow-5')));
    expect(find.text(_en.onboardingRequested), findsOneWidget);
    await _tap(tester, _continue);

    expect(find.text(_en.onboardingDoneTitle), findsOneWidget);
    await _tap(tester, _continue);
    expect(find.text('home screen'), findsOneWidget);
  });

  testWidgets('the button stays in place, with or without Skip', variant: _ios,
      (tester) async {
    await _pump(tester);
    final place = tester.getRect(_continue);
    for (var i = 0; i < 3; i++) {
      await _tap(tester, find.text(_en.onboardingSkip));
      expect(tester.getRect(_continue), place);
    }
    // People can only be gone past, not skipped.
    await tester.tap(find.text(_en.onboardingSkip), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text(_en.onboardingPeopleTitle), findsOneWidget);
    await _tap(tester, find.byTooltip(_en.createBack));
    expect(_at(tester), 3);
  });

  for (final (size, text, locale) in [
    (const Size(320, 568), 1.0, 'de'),
    (const Size(390, 844), 1.8, 'ru'),
    (const Size(320, 568), 1.4, 'ar'),
    (const Size(390, 844), 1.0, 'ja'),
  ]) {
    testWidgets('fits ${size.width} in $locale at $text', variant: _ios,
        (tester) async {
      final l10n = lookupAppLocalizations(Locale(locale));
      await _pump(tester, size: size, text: text, locale: Locale(locale));
      for (var i = 0; i < 3; i++) {
        expect(tester.takeException(), isNull, reason: 'step ${i + 1}');
        await _tap(tester, find.text(l10n.onboardingSkip));
      }
      await _tap(tester, _continue);
      expect(find.text(l10n.onboardingDoneTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
