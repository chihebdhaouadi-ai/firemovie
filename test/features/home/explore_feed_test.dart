import 'package:film_wise_mobile/features/film_reviews/domain/feed_subject.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take_tag.dart';
import 'package:film_wise_mobile/features/home/data/explore_feed.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/home/views/explore_page.dart';
import 'package:film_wise_mobile/features/home/views/tabs/explore_tab.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list_repository.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));
final _start = DateTime.utc(2026, 12, 1);

FeedItem _take(int id, {TakeTag tag = TakeTag.question, DateTime? at}) =>
    FeedItem(
      film: const Film(imdbId: 'tt1', title: 'Heat'),
      take: Take(
        id: id,
        authorId: 7,
        authorName: 'ana',
        isMine: false,
        reaction: null,
        body: 'Post $id',
        votes: const {},
        myVotes: const {},
        commentCount: 0,
        isMostHelpful: false,
        tag: tag,
        createdAt: at ?? _start.add(Duration(hours: id)),
      ),
    );

MovieList _list(int id, DateTime at) => MovieList(
      id: id,
      name: 'List $id',
      owner: const ListPerson(id: 9, username: 'zed'),
      isMine: false,
      filmCount: 0,
      posters: const [],
      createdAt: at,
    );

/// Serves takes like the server: 30 at a time, older than `before`.
class _Reviews implements ReviewRepository {
  _Reviews(Iterable<FeedItem> items, {this.oldServer = false})
      : items = items.toList()
          ..sort((a, b) => b.take.createdAt!.compareTo(a.take.createdAt!));

  final List<FeedItem> items;

  /// Ignores `before` and `tag`, as servers without them do.
  final bool oldServer;
  bool fail = false;
  final asked = <(int?, TakeTag?)>[];

  @override
  Future<List<FeedItem>> fetchExploreFeed(
      {int? before, TakeTag? tag, FeedSubject? subject}) async {
    asked.add((before, tag));
    if (fail) throw Exception('offline');
    if (oldServer) return items.take(30).toList();
    final from = before == null
        ? 0
        : items.indexWhere((item) => item.take.id == before) + 1;
    return [
      for (final item in items.skip(from))
        if (tag == null || item.take.tag == tag) item,
    ].take(30).toList();
  }

  @override
  Future<List<TakeComment>> fetchComments(int takeId) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _BrokenLists extends FakeMovieListRepository {
  @override
  Future<List<MovieList>> fetchExplore({int? before, FeedSubject? subject}) =>
      Future.error(Exception('offline'));
}

Future<List<String>> _readAll(ExploreFeed feed) async {
  final keys = <String>[];
  for (var i = 0; i < 100 && !feed.done; i++) {
    keys.addAll([for (final entry in await feed.next()) entry.key]);
  }
  expect(feed.done, isTrue, reason: 'the feed never ends');
  return keys;
}

Future<void> _pump(
  WidgetTester tester,
  _Reviews reviews, {
  MovieListRepository? lists,
  Size size = const Size(1280, 900),
  int revision = 0,
  Widget? shelf,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: ExplorePage(
        reviews: reviews,
        movieLists: lists ?? FakeMovieListRepository(),
        refreshRevision: revision,
        shelf: shelf,
      ),
    ),
  ));
  // The footer's spinner never settles.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 50));
}

ScrollPosition _position(WidgetTester tester) => tester
    .state<ScrollableState>(find
        .descendant(
            of: find.byType(ExploreTab), matching: find.byType(Scrollable))
        .first)
    .position;

Future<void> _toEnd(WidgetTester tester) async {
  for (var i = 0; i < 80; i++) {
    final before = _position(tester).pixels;
    _position(tester).jumpTo(_position(tester).maxScrollExtent);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    if (_position(tester).pixels == before) return;
  }
}

void main() {
  group('the feed', () {
    test('mixes takes and lists by date across pages, each once', () async {
      final takes = [for (var i = 1; i <= 75; i++) _take(i)];
      // Lists cluster at one end, so the two run out at different times.
      final lists = [
        for (var i = 40; i >= 1; i--)
          _list(i, _start.add(Duration(hours: i, minutes: 30))),
      ];
      final keys = await _readAll(ExploreFeed(
        reviews: _Reviews(takes),
        lists: FakeMovieListRepository(explore: lists),
      ));
      expect(keys, [
        for (var i = 75; i >= 1; i--) ...[
          if (i <= 40) 'list-$i',
          'take-$i',
        ],
      ]);
    });

    test('asks the server for one kind, and only for what it needs', () async {
      final reviews = _Reviews([
        for (var i = 1; i <= 40; i++)
          _take(i, tag: i.isEven ? TakeTag.poll : TakeTag.question),
      ]);
      final keys = await _readAll(
          ExploreFeed(reviews: reviews, kind: ExploreKind.polls));
      expect(keys, hasLength(20));
      expect(reviews.asked, [(null, TakeTag.poll)]);
      reviews.asked.clear();
      await _readAll(ExploreFeed(
        reviews: reviews,
        lists: FakeMovieListRepository(explore: [_list(1, _start)]),
        kind: ExploreKind.lists,
      ));
      expect(reviews.asked, isEmpty);
    });

    test('topics are everything but takes, across pages', () async {
      final reviews = _Reviews([
        for (var i = 1; i <= 70; i++)
          _take(i, tag: i % 7 == 0 ? TakeTag.discussion : TakeTag.review),
      ]);
      expect(
        await _readAll(ExploreFeed(reviews: reviews, kind: ExploreKind.topics)),
        [for (var i = 70; i >= 1; i -= 7) 'take-$i'],
      );
    });

    test('with a server that has no pages yet it stops at the first', () async {
      final reviews = _Reviews(
        [
          for (var i = 1; i <= 50; i++)
            _take(i, tag: i.isEven ? TakeTag.poll : TakeTag.question),
        ],
        oldServer: true,
      );
      expect(await _readAll(ExploreFeed(reviews: reviews)), hasLength(30));
      // It filters by itself what the server sent unfiltered.
      expect(
        await _readAll(ExploreFeed(reviews: reviews, kind: ExploreKind.polls)),
        hasLength(15),
      );
    });

    test('a failed page can be asked for again and loses nothing', () async {
      final reviews = _Reviews([for (var i = 1; i <= 45; i++) _take(i)]);
      final feed = ExploreFeed(reviews: reviews);
      final keys = [for (final entry in await feed.next()) entry.key];
      reviews.fail = true;
      await expectLater(feed.next(), throwsException);
      reviews.fail = false;
      keys.addAll(await _readAll(feed));
      expect(keys, [for (var i = 45; i >= 1; i--) 'take-$i']);
    });

    test('lists that fail to load do not hold back the takes', () async {
      final feed =
          ExploreFeed(reviews: _Reviews([_take(1)]), lists: _BrokenLists());
      expect(await _readAll(feed), ['take-1']);
      expect(feed.listsFailed, isTrue);
    });
  });

  testWidgets('older posts load while scrolling, down to the end',
      (tester) async {
    final reviews = _Reviews([for (var i = 1; i <= 70; i++) _take(i)]);
    await _pump(tester, reviews);
    expect(find.text('Post 70'), findsOneWidget);
    expect(reviews.asked, hasLength(1));
    await _toEnd(tester);
    expect(find.text('Post 1'), findsOneWidget);
    expect(find.byKey(const ValueKey('explore-end')), findsOneWidget);
    expect(reviews.asked.map((ask) => ask.$1), [null, 41, 11]);
  });

  testWidgets('films sit under the first posts, and only among everything',
      (tester) async {
    for (final (size, before) in [
      (const Size(390, 1400), 2),
      (const Size(1280, 1400), 1),
    ]) {
      final reviews = _Reviews([for (var i = 1; i <= 5; i++) _take(i)]);
      await _pump(tester, reviews,
          size: size,
          shelf: const SizedBox(key: ValueKey('shelf'), height: 40));
      final shelf = tester.getTopLeft(find.byKey(const ValueKey('shelf'))).dy;
      double top(int post) => tester.getTopLeft(find.text('Post $post')).dy;
      // Newest first: post 5 leads.
      expect(top(6 - before), lessThan(shelf));
      expect(top(5 - before), greaterThan(shelf));
      await tester
          .ensureVisible(find.byKey(const ValueKey('explore-filter-topics')));
      await tester.tap(find.byKey(const ValueKey('explore-filter-topics')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('shelf')), findsNothing);
      expect(find.text('Post 5'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('phones have the filters and load older posts too',
      (tester) async {
    final reviews = _Reviews([for (var i = 1; i <= 40; i++) _take(i)]);
    await _pump(tester, reviews, size: const Size(390, 844));
    expect(find.byKey(const ValueKey('explore-filters')), findsOneWidget);
    await _toEnd(tester);
    expect(find.text('Post 1'), findsOneWidget);
    expect(find.byKey(const ValueKey('explore-end')), findsOneWidget);
  });

  testWidgets('a failed page says so and can be tried again', (tester) async {
    final reviews = _Reviews([for (var i = 1; i <= 40; i++) _take(i)]);
    await _pump(tester, reviews);
    reviews.fail = true;
    await _toEnd(tester);
    expect(find.text(_en.exploreMoreFailed), findsOneWidget);
    reviews.fail = false;
    await tester.tap(find.text(_en.homeSectionErrorRetry));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await _toEnd(tester);
    expect(find.text('Post 1'), findsOneWidget);
  });

  testWidgets('a filter shows one kind and keeps the page head',
      (tester) async {
    final reviews = _Reviews([
      _take(1, tag: TakeTag.discussion),
      _take(2),
    ]);
    await _pump(tester, reviews);
    await tester.tap(find.byKey(const ValueKey('explore-filter-topics')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('explore-topic-discussions')));
    await tester.pumpAndSettle();
    expect(find.text('Post 1'), findsOneWidget);
    expect(find.text('Post 2'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('explore-topic-scenes')));
    await tester.pumpAndSettle();
    expect(find.text(_en.exploreFilterEmpty), findsOneWidget);
    expect(find.byKey(const ValueKey('explore-header')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('explore-filter-all')));
    await tester.pumpAndSettle();
    expect(find.text('Post 2'), findsOneWidget);
  });

  testWidgets('coming back keeps the place unless there is something new',
      (tester) async {
    final reviews = _Reviews([for (var i = 1; i <= 70; i++) _take(i)]);
    await _pump(tester, reviews);
    _position(tester).jumpTo(3000);
    await tester.pump();
    await _pump(tester, reviews, revision: 1);
    expect(_position(tester).pixels, 3000);

    reviews.items.insert(0, _take(99));
    await _pump(tester, reviews, revision: 2);
    expect(_position(tester).pixels, 0);
    expect(find.text('Post 99'), findsOneWidget);
  });

  testWidgets('the mouse wheel works over the empty margins', (tester) async {
    await _pump(tester, _Reviews([for (var i = 1; i <= 30; i++) _take(i)]));
    final mouse = TestPointer(1, PointerDeviceKind.mouse)
      ..hover(const Offset(20, 500));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 300)));
    await tester.pump();
    expect(_position(tester).pixels, 300);
  });
}
