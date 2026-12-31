import 'package:film_wise_mobile/core/session.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/reactions_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/film_reaction.dart';
import 'package:film_wise_mobile/features/find/data/find_repository.dart';
import 'package:film_wise_mobile/features/find/data/in_memory_lists_repository.dart';
import 'package:film_wise_mobile/features/find/data/lists_repository.dart';
import 'package:film_wise_mobile/features/find/data/movie.dart';
import 'package:film_wise_mobile/features/find/views/film_detail_screen.dart';
import 'package:film_wise_mobile/features/person/views/person_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../film_reviews/review_test_support.dart';

class _FakeFindRepository extends FindRepository {
  _FakeFindRepository(this.movie);

  final Movie movie;

  @override
  Future<Movie> fetchDetail(String filmId) async => movie;

  @override
  Future<List<String>> fetchStills(String filmId) async => const [];

  /// One answer for each time it is asked; the last stays.
  List<FilmsLike> like = const [FilmsLike()];
  int asked = 0;

  @override
  Future<FilmsLike> fetchFilmsLike(String filmId) async =>
      like[(asked++).clamp(0, like.length - 1)];
}

/// Lists fake that can be told to fail, to check the rollback.
class _FailingLists extends InMemoryListsRepository {
  @override
  Future<ListEntry> add(FilmListId list, String filmId,
          {int? slot, bool replace = false}) async =>
      throw Exception('down');
}

const _movie = Movie(
  id: 'tt1',
  title: 'Pulp Fiction',
  year: 1994,
  director: 'Quentin Tarantino',
  genres: ['Crime', 'Drama'],
  overview: 'A story about intersecting lives in Los Angeles.',
  runtime: 154,
  voteAverage: 8.5,
  cast: [CastMember(name: 'Uma Thurman', role: 'Mia Wallace')],
  crew: [CrewMember(name: 'Quentin Tarantino', job: 'Director, Writer')],
);

final _en = lookupAppLocalizations(const Locale('en'));

Future<void> _pump(
  WidgetTester tester, {
  required ReviewApi reviewApi,
  ListsRepository? lists,
  ReactionsRepository? reactions,
  Size size = const Size(800, 2400),
  Locale? locale,
  Movie movie = _movie,
  _FakeFindRepository? films,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // The feelings icons and empty-state bars loop; reduced motion keeps
      // them still so pumpAndSettle can finish.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
      home: FilmDetailScreen(
        movie: movie,
        repository: films ?? _FakeFindRepository(movie),
        reviewRepository: reviewRepositoryFor(reviewApi.client),
        listsRepository: lists ?? InMemoryListsRepository(),
        reactionsRepository: reactions ?? FakeReactionsRepository(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapFeeling(WidgetTester tester, FilmReaction feeling) async {
  final target = find.byKey(ValueKey('feeling-${feeling.name}'));
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pump();
}

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).first);
  await tester.tap(find.text(text).first);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => Session.token = 'test-token');
  tearDown(() => Session.token = '');

  testWidgets('shows the film, real audience and takes, no demo content',
      (tester) async {
    await _pump(
      tester,
      reviewApi: ReviewApi(
        takes: [takeJson(authorName: 'Ada', body: 'A real test take')],
      ),
    );

    expect(find.byKey(const ValueKey('film-title')), findsOneWidget);
    // Beside the title; the credits are closed.
    expect(find.textContaining('Quentin Tarantino'), findsOneWidget);
    expect(find.text('DEMO'), findsNothing);
    expect(find.text('ARTICLES'), findsNothing);
    // Audience comes from the summary: 6 people.
    expect(find.textContaining(_en.filmFeltBy(6)), findsOneWidget);
    expect(find.textContaining('A real test take'), findsOneWidget);
    expect(find.text(_en.filmShareYourTake), findsOneWidget);
  });

  testWidgets('Watched adds the film to the list and shows it as active',
      (tester) async {
    final lists = InMemoryListsRepository();
    await _pump(tester, reviewApi: ReviewApi(), lists: lists);

    await _tapText(tester, _en.homeWatchedTitle);

    final snapshot = await lists.fetchAll();
    expect(snapshot.watched, contains('tt1'));

    await _tapText(tester, _en.homeWatchedTitle);
    await _tapText(tester, _en.filmRemoveWatched);
    expect((await lists.fetchAll()).watched, isNot(contains('tt1')));
  });

  testWidgets('a failed list change rolls back and says so', (tester) async {
    await _pump(tester, reviewApi: ReviewApi(), lists: _FailingLists());

    await _tapText(tester, _en.filmToWatch);

    expect(find.text(_en.filmListFailed), findsOneWidget);
  });

  testWidgets('feelings are tapped on the page and saved together',
      (tester) async {
    final reactions = FakeReactionsRepository();
    await _pump(tester, reviewApi: ReviewApi(), reactions: reactions);

    for (final feeling in [
      FilmReaction.loved,
      FilmReaction.madeThink,
      FilmReaction.disturbing,
      // A fourth is ignored: the limit is three.
      FilmReaction.bored,
    ]) {
      await _tapFeeling(tester, feeling);
    }
    expect(find.textContaining(_en.filmFeelingsCount('3')), findsOneWidget);
    expect(reactions.saves, isEmpty);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(reactions.saves.single, [
      FilmReaction.loved,
      FilmReaction.madeThink,
      FilmReaction.disturbing,
    ]);

    // Tapping again takes one back.
    await _tapFeeling(tester, FilmReaction.madeThink);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(reactions.saves.last, [FilmReaction.loved, FilmReaction.disturbing]);
  });

  testWidgets('leaving right after a tap still saves the feeling',
      (tester) async {
    final reactions = FakeReactionsRepository();
    await _pump(tester, reviewApi: ReviewApi(), reactions: reactions);
    await _tapFeeling(tester, FilmReaction.loved);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(reactions.saves.single, [FilmReaction.loved]);
  });

  testWidgets('writing a take waits for a feeling just tapped', (tester) async {
    final reactions = FakeReactionsRepository();
    await _pump(tester, reviewApi: ReviewApi(), reactions: reactions);
    await _tapFeeling(tester, FilmReaction.loved);

    await _tapText(tester, _en.filmShareYourTake);
    expect(reactions.saves.single, [FilmReaction.loved]);
    expect(find.byType(BottomSheet), findsOneWidget);
  });

  testWidgets('sharing a take posts it and hides the box', (tester) async {
    final reviewApi = ReviewApi();
    await _pump(tester, reviewApi: reviewApi);

    await _tapText(tester, _en.filmShareYourTake);
    await _tapText(tester, _en.takeSpoilerNo);
    await tester.enterText(find.byType(TextField), 'Dialogue for days.');
    await tester.tap(find.byTooltip(_en.reviewShare));
    await tester.pumpAndSettle();

    expect(
      reviewApi.requests.any(
        (request) =>
            request.method == 'POST' && request.url.path.endsWith('/takes/'),
      ),
      isTrue,
    );
    expect(find.textContaining('Dialogue for days.'), findsOneWidget);
    expect(find.text(_en.filmShareYourTake), findsNothing);
    expect(find.text(_en.filmAddTake), findsNothing);
  });

  testWidgets('Share your take is right under What people said',
      (tester) async {
    for (final size in const [Size(390, 844), Size(1280, 1600)]) {
      await _pump(
        tester,
        reviewApi: ReviewApi(takes: [takeJson(body: 'A take')]),
        size: size,
      );
      final line = find.byKey(const ValueKey('film-add-take'));
      await tester.scrollUntilVisible(
        line,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      final top = tester.getRect(line).top;
      expect(top,
          greaterThan(tester.getRect(find.text(_en.reviewTakesTitle)).top));
      expect(top, lessThan(tester.getRect(find.textContaining('A take')).top));

      await tester.ensureVisible(line);
      await tester.pumpAndSettle();
      await tester.tap(find.text(_en.filmShareYourTake));
      await tester.pumpAndSettle();
      // A sheet on phones, a pop-up on wide windows.
      expect(find.text(_en.takeSpoilerNo), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('your own take stands where sharing was, once', (tester) async {
    await _pump(
      tester,
      reviewApi: ReviewApi(takes: [
        takeJson(id: 1, body: 'Somebody else'),
        takeJson(id: 2, body: 'My words', isMine: true, edited: true),
      ]),
    );
    final place = find.byKey(const ValueKey('film-my-take'));
    expect(find.byKey(const ValueKey('film-add-take')), findsNothing);
    expect(
        find.descendant(of: place, matching: find.textContaining('My words')),
        findsOneWidget);
    expect(find.textContaining('My words'), findsOneWidget);
    expect(tester.getRect(place).bottom,
        lessThan(tester.getRect(find.textContaining('Somebody else')).top));
    expect(find.byKey(const ValueKey('take-edited-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('take-edited-1')), findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('film-edit-take')));
    await tester.tap(find.byKey(const ValueKey('film-edit-take')));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'My words'), findsOneWidget);
  });

  testWidgets('a watched film: log a rewatch, take it back, see when',
      (tester) async {
    await _pump(tester, reviewApi: ReviewApi());
    final button = find.byKey(const ValueKey('film-watched'));
    final again = find.byKey(const ValueKey('film-watched-again'));
    Future<void> open() async {
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    // The first tap marks it; only then is there a menu.
    await open();
    expect(again, findsNothing);
    await open();
    await tester.tap(again);
    await tester.pumpAndSettle();
    expect(find.text('${_en.homeWatchedTitle} · 2×'), findsOneWidget);
    expect(find.text(_en.filmRewatchLogged), findsOneWidget);
    await tester.tap(find.text(_en.challengesUndo));
    await tester.pumpAndSettle();
    expect(find.descendant(of: button, matching: find.text('Watched')),
        findsOneWidget);
    expect(find.text(_en.filmRewatchLogged), findsNothing);

    // Once it can no longer be taken back, the day stands there.
    await open();
    await tester.tap(again);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.text(_en.filmRewatchLogged), findsNothing);
    expect(find.textContaining('Last watched'), findsOneWidget);

    await open();
    await tester.tap(find.byKey(const ValueKey('film-watched-history')));
    await tester.pumpAndSettle();
    expect(find.text(_en.filmRewatch), findsOneWidget);
    expect(find.text(_en.filmFirstWatch), findsOneWidget);
    expect(find.text('Jan 1, 2026'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await open();
    await tester.tap(find.byKey(const ValueKey('film-watched-remove')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: button, matching: find.text('Watched')),
        findsOneWidget);
    expect(find.textContaining('Last watched'), findsNothing);
    await open();
    expect(again, findsNothing);
  });

  testWidgets('the rewatch hint is said once, on a film watched before',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    const seen =
        Movie(id: 'tt1', title: 'Heat', inLists: ['watched'], timesWatched: 1);
    await _pump(tester, reviewApi: ReviewApi(), movie: seen);
    expect(find.text(_en.filmTapRewatch), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, reviewApi: ReviewApi(), movie: seen);
    expect(find.text(_en.filmTapRewatch), findsNothing);
  });

  testWidgets('the Watched menu fits a phone in every language',
      (tester) async {
    for (final locale in AppLocalizations.supportedLocales) {
      final film = Movie(
          id: 'tt1',
          title: 'Heat',
          inLists: const ['watched'],
          timesWatched: 12,
          lastWatched: DateTime(2026, 12, 30));
      await tester.pumpWidget(const SizedBox());
      await _pump(tester,
          reviewApi: ReviewApi(),
          movie: film,
          locale: locale,
          size: const Size(360, 1600));
      await tester.tap(find.byKey(const ValueKey('film-watched')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('film-watched-again')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('film-rewatch-logged')), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '$locale');
    }
  });

  testWidgets('the year and the director are one size, well under the title',
      (tester) async {
    await _pump(tester, reviewApi: ReviewApi());
    final title = tester.widget<Text>(find.byKey(const ValueKey('film-title')));
    final span = title.textSpan! as TextSpan;
    final year = (span.children!.single as TextSpan).style!.fontSize!;
    final director = tester
        .widget<Text>(find.textContaining('Quentin Tarantino'))
        .style!
        .fontSize!;
    expect(year, director);
    expect(year, lessThan(title.style!.fontSize! / 2 + 2));
  });

  testWidgets('the director stands beside the title and opens their page',
      (tester) async {
    // Short names: the test font is wide.
    const film = Movie(
      id: 'tt1',
      title: 'Matrix',
      genres: ['Action', 'Sci-Fi'],
      director: 'Lana W',
      crew: [
        CrewMember(name: 'Lana W', job: 'Director', personId: '11'),
        CrewMember(name: 'Lilly W', job: 'Writer, Director'),
        CrewMember(name: 'Bill Pope', job: 'Director of Photography'),
      ],
    );
    expect([for (final one in film.directors) one.name], ['Lana W', 'Lilly W']);
    await _pump(tester,
        reviewApi: ReviewApi(), movie: film, size: const Size(1280, 1600));
    final title = tester.getRect(find.byKey(const ValueKey('film-title')));
    final director = find.byKey(const ValueKey('film-director-11'));
    expect(tester.getRect(director).left, greaterThan(title.right));
    expect(tester.getRect(director).center.dy,
        inInclusiveRange(title.top, title.bottom));
    expect(find.text('Sci-Fi'), findsOneWidget);
    await tester.tap(director);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(PersonScreen), findsOneWidget);
  });

  testWidgets('the trailer is the last button', (tester) async {
    await _pump(tester, reviewApi: ReviewApi(), size: const Size(1280, 1600));
    final places = [
      for (final key in ['watched', 'watchlist', 'suggest', 'trailer'])
        tester.getTopLeft(find.byKey(ValueKey('film-$key'))).dx,
    ];
    expect(places, [...places]..sort());
    expect(find.text('To Watch'), findsOneWidget);
    expect(find.text('Recommend'), findsOneWidget);
  });

  testWidgets('similar and related films come once the server has them',
      (tester) async {
    final films = _FakeFindRepository(_movie)
      ..like = const [
        FilmsLike(ready: false),
        FilmsLike(
          similar: [Movie(id: 'tt5', title: 'Snatch', year: 2000)],
          related: [Movie(id: 'tt6', title: 'Jackie Brown', year: 1997)],
        ),
      ];
    await _pump(tester, reviewApi: ReviewApi(), films: films);
    expect(find.text(_en.filmSimilar), findsOneWidget);
    expect(find.text('Snatch'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Snatch'), findsOneWidget);
    expect(find.text('Jackie Brown'), findsOneWidget);
    expect(films.asked, 2);
    // The other parts of the story come first.
    expect(tester.getTopLeft(find.text(_en.filmRelated)).dy,
        lessThan(tester.getTopLeft(find.text(_en.filmSimilar)).dy));
    // The words over a row open all of it.
    await tester.ensureVisible(find.text(_en.filmSimilar));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_en.filmSimilar));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('films-like-all')), findsOneWidget);
    expect(find.byWidgetPredicate((it) => '${it.key}'.contains('wall-tt')),
        findsWidgets);
    await tester.tap(find.byKey(const ValueKey('films-like-back')));
    await tester.pumpAndSettle();
  });

  testWidgets('without such films the page has no rows for them',
      (tester) async {
    await _pump(tester, reviewApi: ReviewApi());
    expect(find.text(_en.filmSimilar), findsNothing);
    expect(find.text(_en.filmRelated), findsNothing);
  });

  testWidgets('phones keep back and the title at the top while scrolling',
      (tester) async {
    await _pump(tester, reviewApi: ReviewApi(), size: const Size(390, 844));
    double shown() => tester
        .widget<AnimatedOpacity>(find.descendant(
          of: find.byKey(const ValueKey('film-detail-header')),
          matching: find.byType(AnimatedOpacity),
        ))
        .opacity;
    expect(shown(), 0);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();

    expect(find.byTooltip(_en.overviewBack).hitTestable(), findsOneWidget);
    expect(shown(), 1);
  });

  testWidgets('the credits open from their titles', (tester) async {
    await _pump(tester, reviewApi: ReviewApi());
    expect(find.text('Uma Thurman'), findsNothing);

    await _tapText(tester, _en.filmCast);
    await _tapText(tester, _en.filmCrew);
    expect(find.text('Uma Thurman'), findsOneWidget);
    expect(find.text('Mia Wallace'), findsOneWidget);
    expect(find.text('Director, Writer'), findsOneWidget);
    expect(find.text(_en.overviewNoStreaming), findsOneWidget);
  });

  testWidgets('wide windows: poster beside the title, actions together',
      (tester) async {
    final lists = InMemoryListsRepository();
    await _pump(tester,
        reviewApi: ReviewApi(), lists: lists, size: const Size(1280, 1600));
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('film-detail-header')), findsNothing);
    final title = tester.getTopLeft(find.byKey(const ValueKey('film-title')));
    for (final key in ['watchlist', 'watched', 'suggest', 'trailer']) {
      expect(find.byKey(ValueKey('film-$key')), findsOneWidget, reason: key);
    }
    double left(String key) =>
        tester.getTopLeft(find.byKey(ValueKey('film-$key'))).dx;
    expect(left('watched'), title.dx);
    expect(left('watched'), lessThan(left('watchlist')));
    expect(left('watchlist'), lessThan(left('suggest')));
    expect(left('suggest'), lessThan(left('trailer')));
    // Your experience and the cast start on one line; then the crew, and
    // where to watch.
    final felt = tester.getRect(find.text(_en.filmExperience));
    final cast = tester.getRect(find.text(_en.filmCast));
    final crew = tester.getRect(find.text(_en.filmCrew));
    final watch = tester.getRect(find.text(_en.overviewWhereToWatch));
    expect(cast.left, greaterThan(felt.right));
    expect(cast.top, felt.top);
    expect(crew.top, greaterThan(cast.bottom));
    expect(watch.top, greaterThan(crew.bottom));
    expect([crew.left, watch.left], everyElement(cast.left));
    await tester.tap(find.byKey(const ValueKey('film-watched')));
    await tester.pumpAndSettle();
    expect((await lists.fetchAll()).watched, isNotEmpty);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    for (final width in const [320.0, 900.0, 1280.0]) {
      testWidgets('fits ${width.round()} px in ${locale.languageCode}',
          (tester) async {
        await _pump(
          tester,
          reviewApi: ReviewApi(takes: [takeJson(body: 'A take')]),
          size: Size(width, 900),
          locale: locale,
        );
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
