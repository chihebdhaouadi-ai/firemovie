import 'package:film_wise_mobile/core/session.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/reactions_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/film_reaction.dart';
import 'package:film_wise_mobile/features/find/data/find_repository.dart';
import 'package:film_wise_mobile/features/find/data/in_memory_lists_repository.dart';
import 'package:film_wise_mobile/features/find/data/lists_repository.dart';
import 'package:film_wise_mobile/features/find/data/movie.dart';
import 'package:film_wise_mobile/features/find/views/film_detail_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../film_reviews/review_test_support.dart';

class _FakeFindRepository extends FindRepository {
  _FakeFindRepository(this.movie);

  final Movie movie;

  @override
  Future<Movie> fetchDetail(String filmId) async => movie;

  @override
  Future<List<String>> fetchStills(String filmId) async => const [];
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
        movie: _movie,
        repository: _FakeFindRepository(_movie),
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
    // Beside the title, and in the credits.
    expect(find.textContaining('Quentin Tarantino'), findsNWidgets(2));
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
    expect((await lists.fetchAll()).watched, isNot(contains('tt1')));
  });

  testWidgets('a failed list change rolls back and says so', (tester) async {
    await _pump(tester, reviewApi: ReviewApi(), lists: _FailingLists());

    await _tapText(tester, _en.homeWatchlistTitle);

    expect(find.text(_en.filmListFailed), findsOneWidget);
  });

  testWidgets('feelings are tapped on the page and saved together',
      (tester) async {
    final reactions = FakeReactionsRepository();
    await _pump(tester, reviewApi: ReviewApi(), reactions: reactions);

    for (final feeling in [
      FilmReaction.loved,
      FilmReaction.madeThink,
      FilmReaction.shocked,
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
      FilmReaction.shocked,
    ]);

    // Tapping again takes one back.
    await _tapFeeling(tester, FilmReaction.madeThink);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(reactions.saves.last, [FilmReaction.loved, FilmReaction.shocked]);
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

  testWidgets('Share your take floats in while What people said is on screen',
      (tester) async {
    await _pump(
      tester,
      reviewApi: ReviewApi(takes: [takeJson(body: 'A take')]),
      size: const Size(390, 844),
    );
    Offset slide() => tester
        .widget<AnimatedSlide>(
          find.ancestor(
            of: find.text(_en.filmShareYourTake),
            matching: find.byType(AnimatedSlide),
          ),
        )
        .offset;

    // At the top of the page the section is far below: the button waits.
    expect(slide(), isNot(Offset.zero));

    await tester.scrollUntilVisible(
      find.text(_en.reviewTakesTitle),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(slide(), Offset.zero);

    await tester.tap(find.text(_en.filmShareYourTake));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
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

  testWidgets('the credits and where to watch need no tabs', (tester) async {
    await _pump(tester, reviewApi: ReviewApi());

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
    expect(tester.getTopLeft(find.byKey(const ValueKey('film-watchlist'))).dx,
        title.dx);
    // What people felt, with the facts beside it.
    final felt = tester.getRect(find.byKey(const ValueKey('film-felt')));
    final watch = tester.getRect(find.text(_en.overviewWhereToWatch));
    expect(watch.left, greaterThan(felt.right));
    expect((watch.top - felt.top).abs(), lessThan(24));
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
