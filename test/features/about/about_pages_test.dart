import 'package:film_wise_mobile/core/routing/linked_pages.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/about/views/new_here_page.dart';
import 'package:film_wise_mobile/features/about/views/our_story_page.dart';
import 'package:film_wise_mobile/features/about/views/privacy_page.dart';
import 'package:film_wise_mobile/features/about/views/widgets/about_layout.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/widgets/feeling_motion.dart';
import 'package:film_wise_mobile/features/popular/data/popular_film.dart';
import 'package:film_wise_mobile/features/popular/data/popular_repository.dart';
import 'package:film_wise_mobile/core/routing/app_address.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

class _Popular implements PopularRepository {
  @override
  Future<List<PopularFilm>> fetchWithFriends() async => const [];

  const _Popular({this.fail = false});

  final bool fail;

  @override
  Future<List<PopularFilm>> fetchThisWeek() async {
    if (fail) throw Exception('offline');
    return [
      for (var i = 1; i <= 8; i++)
        PopularFilm(filmId: 'tt$i', title: 'Film $i', adds: 9 - i),
    ];
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  Size size = const Size(1280, 900),
  Locale locale = const Locale('en'),
  double text = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        // As the web build has it.
        disableAnimations: true,
        textScaler: TextScaler.linear(text),
      ),
      child: child!,
    ),
    home: page,
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  test('each page has its own address, open without an account', () {
    for (final (address, type) in [
      (AppAddress.newHere, NewHerePage),
      (AppAddress.story, OurStoryPage),
      (AppAddress.privacy, PrivacyPage),
    ]) {
      final page = pageForAddress(Uri.parse(address));
      expect(page.runtimeType, type);
      expect((page! as AddressedPage).address, address);
      expect(AppAddress.needsAccount(address), isFalse);
    }
  });

  testWidgets('the score turns into twelve feelings, and each says its name',
      (tester) async {
    await _pump(tester, const OurStoryPage());
    expect(find.text('7'), findsOneWidget);
    expect(find.byType(FeelingIcon), findsNothing);

    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    expect(find.text('7'), findsNothing);
    expect(find.byType(FeelingIcon), findsNWidgets(12));

    await tester.tap(find.byKey(const ValueKey('feeling-loved')));
    await tester.pump();
    expect(find.text(_en.reviewReactionLoved), findsOneWidget);
  });

  testWidgets('without motion the feelings are there at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _pump(tester, const OurStoryPage());
    expect(find.byType(FeelingIcon), findsNWidgets(12));
  });

  testWidgets('the guide lets people try feelings and the race',
      (tester) async {
    await _pump(tester, const NewHerePage(popular: _Popular()));
    bool on(String name) =>
        tester
            .getSemantics(find.byKey(ValueKey('feeling-$name')))
            .flagsCollection
            .isSelected
            .toBoolOrNull() ??
        false;
    final handle = tester.ensureSemantics();
    for (final name in ['loved', 'madeCry', 'disturbing']) {
      await tester.tap(find.byKey(ValueKey('feeling-$name')));
      await tester.pump();
    }
    // Three at most, as on a film's page: the last one is refused.
    expect(on('blewMind') && on('loved') && on('madeCry'), isTrue);
    expect(on('disturbing'), isFalse);
    handle.dispose();

    final race = find.byKey(const ValueKey('guide-race'));
    await tester.ensureVisible(race);
    expect(find.text(_en.challengeMark('Film 2')), findsOneWidget);
    await tester.tap(race);
    await tester.pump();
    expect(find.text(_en.challengeMark('Film 3')), findsOneWidget);
  });

  testWidgets('the guide works without films', (tester) async {
    await _pump(tester, const NewHerePage(popular: _Popular(fail: true)));
    expect(find.text(_en.guideRaceNext), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the contact shows only when there is one', (tester) async {
    await _pump(tester, const PrivacyPage(contact: ''));
    expect(find.byKey(const ValueKey('privacy-contact')), findsNothing);
    await _pump(tester, const PrivacyPage(contact: 'hello@example.test'));
    expect(find.text(_en.privacyContact('hello@example.test')), findsOneWidget);
  });

  testWidgets('the pages lead to each other', (tester) async {
    await _pump(tester, const PrivacyPage());
    final link = find.byKey(const ValueKey('about-story'));
    await tester.ensureVisible(link);
    expect(find.byKey(const ValueKey('about-privacy')), findsNothing);
    await tester.tap(link);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(OurStoryPage), findsOneWidget);
    expect(find.byType(AboutLinks), findsOneWidget);
  });

  for (final (size, language, text) in [
    (const Size(320, 640), 'fr', 1.0),
    (const Size(320, 640), 'ru', 1.3),
    (const Size(390, 844), 'ar', 1.0),
    (const Size(840, 800), 'ru', 1.0),
    (const Size(1280, 900), 'fr', 1.5),
  ]) {
    testWidgets('everything fits $size in $language at $text', (tester) async {
      for (final page in const [
        NewHerePage(popular: _Popular()),
        OurStoryPage(),
        PrivacyPage(contact: 'hello@example.test'),
      ]) {
        await _pump(tester, page,
            size: size, locale: Locale(language), text: text);
        expect(tester.takeException(), isNull, reason: '$page');
      }
    });
  }
}
