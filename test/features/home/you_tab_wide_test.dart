import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take_tag.dart';
import 'package:film_wise_mobile/features/home/bloc/home_screen_state.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/home/views/tabs/you_tab_wide.dart';
import 'package:film_wise_mobile/features/home/views/widgets/pro_promo_card.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list_repository.dart';
import 'package:film_wise_mobile/features/movie_lists/presentation/widgets/movie_list_card.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

FeedItem _item(int id, String film, int authorId, String body,
        {int comments = 0}) =>
    FeedItem(
      film: Film(imdbId: 'tt$film', title: film),
      take: Take(
        id: id,
        authorId: authorId,
        authorName: 'friend$authorId',
        isMine: false,
        reaction: null,
        body: body,
        votes: const {},
        myVotes: const {},
        commentCount: comments,
        isMostHelpful: false,
        tag: TakeTag.review,
      ),
    );

class _Reviews implements ReviewRepository {
  _Reviews({this.friendsDelay = Duration.zero});

  /// Friends' takes arrive this late, like a slow network.
  final Duration friendsDelay;

  @override
  Future<List<FeedItem>> fetchFriendTakes() async {
    await Future<void>.delayed(friendsDelay);
    return _friendTakes;
  }

  static final _friendTakes = [
    _item(1, 'Heat', 11, 'Best heist ever.'),
    _item(2, 'Joker', 12, 'Not what I expected.'),
    _item(3, 'Joker', 13, 'Loved it.'),
    _item(4, 'Joker', 14, ''),
  ];

  @override
  Future<List<FeedItem>> fetchExploreFeed() async => [
        _item(5, 'Quiet', 20, 'Calm one'),
        _item(6, 'Loud', 21, 'Everyone is talking', comments: 9),
        for (var i = 0; i < 12; i++)
          _item(50 + i, 'Film $i', 40 + i, 'Take $i'),
      ];

  @override
  Future<List<FeedItem>> fetchTrendingTopics() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pump(
  WidgetTester tester, {
  double height = 1600,
  Duration friendsDelay = Duration.zero,
  List<MovieList> friendLists = const [],
}) async {
  tester.view.physicalSize = Size(1200, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(
        child: YouTabWide(
          reviews: _Reviews(friendsDelay: friendsDelay),
          listRepository: FakeMovieListRepository(friends: friendLists),
          state: HomeLoaded(
            sections: const {},
            feed: FeedContent([_item(7, 'Popular', 30, 'For everyone')]),
          ),
        ),
      ),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

MovieList _list(int id, String name) => MovieList(
      id: id,
      name: name,
      owner: const ListPerson(id: 40, username: 'pal'),
      isMine: false,
      filmCount: 3,
    );

void main() {
  testWidgets('friends\' lists share the grid with takes on every tab',
      (tester) async {
    await _pump(tester, friendLists: [_list(1, 'Weekend rewatch')]);

    for (final tab in [null, _en.homeTabFriends, _en.youTabTrending]) {
      if (tab != null) {
        await tester.tap(find.text(tab.toUpperCase()));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
      }
      final grid = find.byWidgetPredicate((w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('you-grid-'));
      expect(
        find.descendant(of: grid, matching: find.byType(MovieListCard)),
        findsOneWidget,
        reason: 'tab $tab',
      );
      expect(find.text('Weekend rewatch'), findsOneWidget);
    }
  });

  testWidgets('the side column shows FilmSage Pro, not trending topics',
      (tester) async {
    await _pump(tester);
    final side = find.byKey(const ValueKey('you-side-column'));
    expect(find.descendant(of: side, matching: find.byType(ProPromoCard)),
        findsOneWidget);
  });

  testWidgets('Pro gets 70% of the side column and it stays put on scroll',
      (tester) async {
    // Enough lists that the feed is much taller than the window.
    await _pump(
      tester,
      height: 900,
      friendLists: [for (var i = 1; i <= 8; i++) _list(i, 'List $i')],
    );
    final side = find.byKey(const ValueKey('you-side-column'));
    final pro = find.byType(ProPromoCard);
    final sideBox = tester.getRect(side);
    expect(sideBox.bottom, lessThanOrEqualTo(900));
    expect(tester.getSize(pro).height / sideBox.height, closeTo(.7, .05));

    await tester.drag(find.byType(SingleChildScrollView).first,
        const Offset(0, -1200));
    await tester.pump();
    final scrolled = tester.getRect(side);
    expect(scrolled.top, greaterThanOrEqualTo(0));
    expect(scrolled.bottom, lessThanOrEqualTo(900));
    expect(scrolled.height, greaterThan(0));
  });

  testWidgets('the side column has no sideways carousels', (tester) async {
    await _pump(tester);

    final side = find.byKey(const ValueKey('you-side-column'));
    final sideways = find.descendant(
      of: side,
      matching: find.byWidgetPredicate((w) =>
          (w is ListView && w.scrollDirection == Axis.horizontal) ||
          (w is SingleChildScrollView && w.scrollDirection == Axis.horizontal)),
    );
    expect(sideways, findsNothing);
  });

  testWidgets('the banner leads with the film most friends took',
      (tester) async {
    await _pump(tester);

    final hero = find.byKey(const ValueKey('you-hero'));
    expect(hero, findsOneWidget);
    expect(find.descendant(of: hero, matching: find.text('Joker')),
        findsOneWidget);
    expect(
      find.descendant(
        of: hero,
        matching: find.text(_en.youHeroFriendsWatched(3).toUpperCase()),
      ),
      findsOneWidget,
    );
    // The first friend line with words, quoted.
    expect(find.text('“Not what I expected.”'), findsOneWidget);
  });

  testWidgets('For you, Friends and Trending switch the grid', (tester) async {
    await _pump(tester);
    expect(find.byKey(const ValueKey('you-grid-forYou')), findsOneWidget);
    expect(find.byKey(const ValueKey('you-side-column')), findsOneWidget);

    await tester.tap(find.text(_en.homeTabFriends.toUpperCase()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('you-grid-friends')), findsOneWidget);

    await tester.tap(find.text(_en.youTabTrending.toUpperCase()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('you-grid-trending')), findsOneWidget);
    // Most talked about first.
    final loud = tester.getTopLeft(find.text('“Everyone is talking”'));
    final quiet = tester.getTopLeft(find.text('“Calm one”'));
    expect(loud.dx, lessThan(quiet.dx));
  });

  testWidgets('See their takes opens the Friends grid', (tester) async {
    await _pump(tester);

    await tester.tap(find.text(_en.youHeroSeeTakes));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('you-grid-friends')), findsOneWidget);
  });

  testWidgets('the switch sticks to the top once the page scrolls past it',
      (tester) async {
    await _pump(tester, height: 700);
    final switchFinder = find.byKey(const ValueKey('you-feed-switch'));
    await tester.tap(find.text(_en.youTabTrending.toUpperCase()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final start = tester.getTopLeft(switchFinder).dy;

    // Scroll well past the switch: it is at the top in the very next frame,
    // not a frame late.
    await tester.drag(
        find.byType(SingleChildScrollView).first, const Offset(0, -500));
    await tester.pump();
    final stuck = tester.getTopLeft(switchFinder).dy;
    expect(stuck, lessThan(start));
    expect(stuck, closeTo(0, 12));
  });

  testWidgets('the switch still sticks when the banner loads late',
      (tester) async {
    await _pump(tester, height: 700, friendsDelay: const Duration(seconds: 1));
    // The banner arrives after the page is laid out and pushes the switch
    // down.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.byKey(const ValueKey('you-hero')), findsOneWidget);
    await tester.tap(find.text(_en.youTabTrending.toUpperCase()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.drag(
        find.byType(SingleChildScrollView).first, const Offset(0, -600));
    await tester.pump();
    final top =
        tester.getTopLeft(find.byKey(const ValueKey('you-feed-switch'))).dy;
    expect(top, closeTo(0, 12));
  });

  testWidgets('under a pinned header the stuck switch meets it, no gap',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const headerHeight = 40.0;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: _Header(headerHeight),
            ),
            SliverToBoxAdapter(
              child: YouTabWide(
                reviews: _Reviews(),
                headerBottom: (_) => headerHeight,
                state: HomeLoaded(
                  sections: const {},
                  feed: FeedContent([_item(7, 'Popular', 30, 'For everyone')]),
                ),
              ),
            ),
          ],
        ),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text(_en.youTabTrending.toUpperCase()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -700));
    await tester.pump();
    final strip =
        tester.getTopLeft(find.byKey(const ValueKey('you-feed-switch'))).dy;
    expect(strip, closeTo(headerHeight, 1));
  });
}

class _Header extends SliverPersistentHeaderDelegate {
  _Header(this.height);

  final double height;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrink, bool overlaps) =>
      const SizedBox.expand(child: ColoredBox(color: Colors.black));

  @override
  bool shouldRebuild(_Header oldDelegate) => false;
}
