import 'package:film_wise_mobile/core/service_logo.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/film_reaction.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/movie_review_summary.dart';
import 'package:film_wise_mobile/features/find/data/movie.dart';
import 'package:film_wise_mobile/features/find/views/widgets/film/film_facts.dart';
import 'package:film_wise_mobile/features/find/views/widgets/film/film_feelings.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );

MovieReviewSummary _summary(
  Map<FilmReaction, int> counts, {
  int total = 0,
  List<FilmReaction> mine = const [],
}) =>
    MovieReviewSummary(
      myReaction: mine.firstOrNull,
      myReactions: mine,
      mostFelt: const [],
      everyonePercent: null,
      trustedPercent: null,
      total: total,
      counts: [
        for (final MapEntry(:key, :value) in counts.entries)
          ReactionCount(reaction: key, count: value),
      ],
    );

String _intro(WidgetTester tester) => tester
    .widgetList<Text>(find.descendant(
        of: find.byKey(const ValueKey('film-felt')),
        matching: find.byType(Text)))
    .last
    .data!;

void main() {
  testWidgets('feelings say how many people had them, without quotes',
      (tester) async {
    await _pump(
      tester,
      FilmFeelings(
        summary: _summary({
          FilmReaction.loved: 1,
          FilmReaction.madeCry: 5,
          FilmReaction.disturbing: 3,
        }, total: 6),
        mine: const [],
        onToggle: (_) {},
      ),
    );
    expect(_intro(tester), _en.reviewReactionTitle);
    expect(find.text(_en.filmFeltBy(6)), findsOneWidget);
    expect(find.textContaining('“'), findsNothing);
  });

  testWidgets('without feelings it asks', (tester) async {
    await _pump(
      tester,
      FilmFeelings(summary: _summary({}), mine: const [], onToggle: (_) {}),
    );
    expect(_intro(tester), _en.reviewReactionTitle);
  });

  testWidgets('a tap counts at once and nothing jumps', (tester) async {
    final summary =
        _summary({FilmReaction.loved: 2, FilmReaction.madeCry: 2}, total: 2);
    Widget page(List<FilmReaction> mine) =>
        FilmFeelings(summary: summary, mine: mine, onToggle: (_) {});
    final cry = find.byKey(ValueKey('feeling-${FilmReaction.madeCry.name}'));

    await _pump(tester, page(const []));
    final before = tester.getTopLeft(cry);
    await _pump(tester, page(const [FilmReaction.madeCry]));
    await tester.pumpAndSettle();

    expect(find.descendant(of: cry, matching: find.text('3')), findsOneWidget);
    // It is a little larger now, in the same place.
    expect((tester.getTopLeft(cry) - before).distance, lessThan(.1));
    expect(_intro(tester), _en.feelingOthers(_en.reviewReactionMadeCry, 2));
  });

  testWidgets('a saved feeling is not counted twice', (tester) async {
    await _pump(
      tester,
      FilmFeelings(
        summary: _summary({FilmReaction.loved: 1},
            total: 1, mine: const [FilmReaction.loved]),
        mine: const [FilmReaction.loved],
        onToggle: (_) {},
      ),
    );
    expect(find.text('1'), findsOneWidget);
    expect(_intro(tester), _en.feelingOthers(_en.reviewReactionLoved, 0));
  });

  testWidgets('a service that rents and sells is one row', (tester) async {
    await _pump(
      tester,
      const FilmWatch(providers: [
        StreamingProvider(
            name: 'Amazon', offer: ProviderOffer.rent, price: 3.99),
        StreamingProvider(
            name: 'Amazon', offer: ProviderOffer.buy, price: 9.99),
        StreamingProvider(name: 'Tubi', offer: ProviderOffer.free),
      ]),
    );
    expect(find.text('Amazon'), findsOneWidget);
    expect(find.text(r'Rent $3.99, Buy $9.99'), findsOneWidget);
    expect(find.text(_en.overviewOfferFree), findsOneWidget);
    expect(find.text(_en.filmWatchCountry), findsOneWidget);
  });

  testWidgets('credits stay closed, and people with a page open it',
      (tester) async {
    final opened = <String>[];
    await _pump(
      tester,
      FilmCredits(
        title: _en.filmCast,
        onOpen: (person) => opened.add(person.name),
        people: [
          for (var i = 1; i <= 9; i++)
            FilmCredit(
                name: 'Actor $i',
                role: 'Role $i',
                personId: i == 1 ? '1' : null),
        ],
      ),
    );
    expect(find.text('Actor 9'), findsNothing);
    await tester.tap(find.text(_en.filmCast));
    await tester.pumpAndSettle();
    expect(find.text('Actor 9'), findsOneWidget);

    await tester.tap(find.text('Actor 1'));
    await tester.tap(find.text('Actor 2'));
    expect(opened, ['Actor 1']);

    await tester.tap(find.text(_en.filmCast));
    await tester.pumpAndSettle();
    expect(find.text('Actor 9'), findsNothing);
  });

  test('on the web, service logos come from our own address', () {
    const logo = 'https://cdn.watchmode.com/provider_logos/youtube_100px.png';
    expect(Uri.parse(serviceLogoUrl(logo, web: true)).path,
        '/logos/youtube_100px.png');
    expect(serviceLogoUrl(logo, web: false), logo);
    expect(serviceLogoUrl('https://a.b/c.png', web: true), 'https://a.b/c.png');
  });

  testWidgets('every service shows, however many', (tester) async {
    await _pump(
      tester,
      FilmWatch(providers: [
        for (var i = 1; i <= 12; i++) StreamingProvider(name: 'Service $i'),
      ]),
    );
    expect(find.textContaining('Service '), findsNWidgets(12));
  });
}
