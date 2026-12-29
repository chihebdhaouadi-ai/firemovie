import 'dart:async';

import 'package:film_wise_mobile/features/film_reviews/domain/feed_subject.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/widgets/brand.dart';
import 'package:film_wise_mobile/core/widgets/luxe_palette.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/poll_option.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/reaction_labels.dart';
import 'package:film_wise_mobile/features/film_reviews/data/review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/film_reaction.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/report_reason.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/review_stance.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take_tag.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/topic_vote.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/vote_kind.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/topic_detail_screen.dart';
import 'package:film_wise_mobile/features/home/bloc/home_bloc.dart';
import 'package:film_wise_mobile/features/home/bloc/home_screen_event.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/home/data/home_repository.dart';
import 'package:film_wise_mobile/features/home/views/explore_page.dart';
import 'package:film_wise_mobile/features/home/views/home_screen.dart';
import 'package:film_wise_mobile/features/home/views/tabs/explore_tab.dart';
import 'package:film_wise_mobile/features/home/views/widgets/explore_thread_sheet.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list_repository.dart';
import 'package:film_wise_mobile/features/profile/views/profile_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

FeedItem _item({
  required int id,
  required String title,
  required TakeTag tag,
  int commentCount = 1,
  Map<TopicVote, int> topicVotes = const {},
  DateTime? createdAt,
}) {
  return FeedItem(
    film: Film(imdbId: 'tt$id', title: title),
    take: Take(
      id: id,
      authorId: id + 100,
      authorName: 'writer$id',
      isMine: false,
      reaction: tag == TakeTag.review ? FilmReaction.loved : null,
      body: '$title topic body',
      votes: const {
        VoteKind.up: 3,
        VoteKind.draw: 2,
        VoteKind.down: 1,
      },
      myVotes: const {},
      commentCount: commentCount,
      isMostHelpful: false,
      createdAt: createdAt,
      tag: tag,
      topicVotes: topicVotes,
    ),
  );
}

class _ExploreRepository implements ReviewRepository {
  _ExploreRepository({
    required this.items,
    required this.comments,
  });

  final List<FeedItem> items;
  final Map<int, List<TakeComment>> comments;

  int reads = 0;
  int? lastTakeId;
  int? lastParentId;
  String? lastBody;
  ReviewStance? lastStance;

  @override
  Future<List<FeedItem>> fetchExploreFeed(
      {int? before, TakeTag? tag, FeedSubject? subject}) async {
    reads++;
    return items;
  }

  @override
  Future<List<TakeComment>> fetchComments(int takeId) async =>
      List.of(comments[takeId] ?? const []);

  @override
  Future<TakeComment> postComment(
    int takeId, {
    required String body,
    int? parentId,
    ReviewStance? stance,
    XFile? image,
  }) async {
    lastTakeId = takeId;
    lastParentId = parentId;
    lastBody = body;
    lastStance = stance;
    final list = comments.putIfAbsent(takeId, () => []);
    final comment = TakeComment(
      id: 1000 + list.length,
      authorId: 1,
      authorName: 'me',
      isMine: true,
      body: body,
      isWriter: false,
      parentId: parentId,
      stance: stance,
    );
    list.add(comment);
    return comment;
  }

  @override
  Future<TakeComment> setCommentVote(
    int commentId,
    TopicVote kind, {
    required bool active,
  }) async {
    for (final list in comments.values) {
      for (final comment in list) {
        if (comment.id == commentId) {
          return comment.withMyVote(active ? kind : null);
        }
      }
    }
    throw StateError('Missing comment $commentId');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _CountingMovieListRepository extends FakeMovieListRepository {
  int exploreRequests = 0;

  @override
  Future<List<MovieList>> fetchExplore({int? before, FeedSubject? subject}) {
    exploreRequests++;
    return super.fetchExplore();
  }
}

class _FailOnceMovieListRepository extends FakeMovieListRepository {
  _FailOnceMovieListRepository({required super.explore});

  bool _failed = false;
  int exploreRequests = 0;

  @override
  Future<List<MovieList>> fetchExplore(
      {int? before, FeedSubject? subject}) async {
    exploreRequests++;
    if (!_failed) {
      _failed = true;
      throw StateError('Temporary Explore error');
    }
    return super.fetchExplore();
  }
}

Widget _app(_ExploreRepository repository) {
  return MaterialApp(
    theme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SafeArea(child: ExploreTab(reviews: repository)),
    ),
  );
}

Widget _page(
  _ExploreRepository repository, {
  MovieListRepository? movieLists,
  int refreshRevision = 0,
  bool showCommunityLists = true,
}) {
  return MaterialApp(
    theme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SafeArea(
        child: ExplorePage(
          reviews: repository,
          movieLists: movieLists ?? FakeMovieListRepository(),
          refreshRevision: refreshRevision,
          showCommunityLists: showCommunityLists,
        ),
      ),
    ),
  );
}

/// The replies over the page, as lists' comments open them.
void _openSheet(WidgetTester tester, _ExploreRepository repository) =>
    unawaited(showExploreThreadSheet(
      tester.element(find.byType(ExploreTab)),
      item: repository.items.single,
      repository: repository,
    ));

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void _tallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('large windows: title above the filters, no + button',
      (tester) async {
    tester.view.physicalSize = const Size(1300, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _ExploreRepository(items: const [], comments: const {});
    await tester.pumpWidget(_page(repository));
    await tester.pumpAndSettle();

    expect(find.byTooltip(_en.exploreCreateButton), findsNothing);
    final title = tester.getTopLeft(find.text(_en.homeTabExplore));
    final column =
        tester.getTopLeft(find.byKey(const ValueKey('explore-feed-column')));
    final filters =
        tester.getTopLeft(find.byKey(const ValueKey('explore-filters')));
    // The title is the page's heading, lined up with the feed column. Post is
    // in the top bar, so there is no composer bar.
    expect(title.dy, lessThan(filters.dy));
    expect(title.dx, column.dx);
    expect(find.byKey(const ValueKey('explore-composer')), findsNothing);
  });

  testWidgets('phones start with the filters and use the width for posts',
      (tester) async {
    _phone(tester);
    final repository = _ExploreRepository(
      items: [
        _item(id: 1, title: 'First film', tag: TakeTag.review),
        _item(id: 2, title: 'Second film', tag: TakeTag.question),
      ],
      comments: const {},
    );
    await tester.pumpWidget(_page(repository));
    await tester.pumpAndSettle();

    // The bottom bar names the page, so there is no title over the posts.
    expect(find.text(_en.homeTabExplore), findsNothing);
    expect(find.byKey(const ValueKey('explore-filters')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('explore-card-1'))).width,
      360 - 2 * 16,
    );
    // Names are whole: they have a line of their own.
    final name = tester.renderObject<RenderParagraph>(find.descendant(
        of: find.text('writer1'), matching: find.byType(RichText)));
    expect(name.didExceedMaxLines, isFalse);
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('calm-kind-1'))).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.text('writer1')).dy),
    );
    expect(tester.takeException(), isNull);
  });

  for (final (name, size) in const [
    ('a wide window', Size(1280, 800)),
    ('a phone', Size(390, 844)),
  ]) {
    testWidgets('Explore again goes to the top and reads anew, $name',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repository = _ExploreRepository(comments: const {}, items: [
        for (var i = 20; i > 0; i--)
          _item(
              id: i,
              title: 'Take $i',
              tag: TakeTag.review,
              createdAt: DateTime.utc(2025, 1, i)),
      ]);
      final bloc = HomeBloc(
        repository: FakeHomeRepository(),
        gateway: FakePointsGateway(),
      )..add(const HomeStarted());
      addTearDown(bloc.close);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider.value(
          value: bloc,
          child: HomeScreen(reviews: repository, signedIn: false),
        ),
      ));
      Future<void> settle() async {
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await settle();
      final scroll = tester
          .widgetList<Scrollable>(find.descendant(
              of: find.byType(ExploreTab), matching: find.byType(Scrollable)))
          .firstWhere((it) => it.axisDirection == AxisDirection.down)
          .controller!;
      for (final chosen in [
        find.text(_en.homeTabExplore).first,
        find.byType(BrandLogo).first,
      ]) {
        scroll.jumpTo(1500);
        await tester.pump();
        final reads = repository.reads;
        await tester.tap(chosen);
        await settle();
        expect(scroll.offset, 0);
        expect(repository.reads, greaterThan(reads));
      }
    });
  }

  group('the menu of a list', () {
    Future<FakeMovieListRepository> open(WidgetTester tester,
        {required bool mine}) async {
      _tallPhone(tester);
      final lists = FakeMovieListRepository(explore: [
        MovieList(
          id: 21,
          name: 'Heists',
          owner: const ListPerson(id: 8, username: 'ana'),
          isMine: mine,
          filmCount: 2,
          createdAt: DateTime.utc(2025),
        ),
      ]);
      await tester.pumpWidget(_page(
        _ExploreRepository(items: const [], comments: const {}),
        movieLists: lists,
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('explore-list-more-21')));
      await tester.pumpAndSettle();
      return lists;
    }

    testWidgets('lets its owner edit and delete, not report', (tester) async {
      await open(tester, mine: true);
      expect(find.byKey(const Key('list-menu-edit')), findsOneWidget);
      expect(find.byKey(const Key('list-menu-report')), findsNothing);
      await tester.tap(find.byKey(const Key('list-menu-delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('list-delete-confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Heists'), findsNothing);
    });

    testWidgets('lets others report it, not edit', (tester) async {
      final lists = await open(tester, mine: false);
      expect(find.byKey(const Key('list-menu-edit')), findsNothing);
      expect(find.byKey(const Key('list-menu-delete')), findsNothing);
      await tester.tap(find.byKey(const Key('list-menu-report')));
      await tester.pumpAndSettle();
      expect(find.text(_en.listReportTitle), findsOneWidget);
      await tester.tap(find.text(_en.takeReportSpam));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_en.takeReportSend));
      await tester.pumpAndSettle();
      expect(lists.reports, [(21, ReportReason.spam, '')]);
      expect(find.text(_en.takeReportThanks), findsOneWidget);
    });
  });

  for (final (name, size) in const [
    ('a wide window', Size(1280, 800)),
    ('a phone', Size(390, 844)),
  ]) {
    testWidgets('the kinds and Filter stay on top while scrolling, $name',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_page(_ExploreRepository(
        comments: const {},
        items: [
          for (var i = 20; i > 0; i--)
            _item(
                id: i,
                title: 'Take $i',
                tag: TakeTag.review,
                createdAt: DateTime.utc(2025, 1, i)),
        ],
      )));
      await tester.pumpAndSettle();
      final kinds = find.byKey(const ValueKey('explore-kinds'));
      final heading = tester.getTopLeft(kinds).dy;
      final scroll = tester
          .widget<CustomScrollView>(find.byKey(const ValueKey('explore-feed')))
          .controller!;
      scroll.jumpTo(2500);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(kinds).dy, 0);

      // Another kind starts with its first post under them.
      await tester.tap(find.text(_en.exploreFilterReviews));
      await tester.pumpAndSettle();
      expect(scroll.offset, closeTo(heading, 1));
      expect(tester.getTopLeft(kinds).dy, closeTo(0, 1));
      expect(
          tester.getTopLeft(find.byKey(const ValueKey('explore-card-20'))).dy,
          greaterThanOrEqualTo(tester.getBottomLeft(kinds).dy));

      // The filter opens in view from further down.
      scroll.jumpTo(2500);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('explore-filter-button')));
      await tester.pumpAndSettle();
      expect(
          tester
              .getTopLeft(find.byKey(const ValueKey('explore-filter-panel')))
              .dy,
          inInclusiveRange(tester.getBottomLeft(kinds).dy, 200));
    });
  }

  testWidgets('your own list has no save icon', (tester) async {
    _tallPhone(tester);
    MovieList list(int id, {required bool mine}) => MovieList(
          id: id,
          name: 'List $id',
          owner: ListPerson(id: id, username: 'person$id'),
          isMine: mine,
          filmCount: 2,
          createdAt: DateTime.utc(2025, 1, id),
        );
    await tester.pumpWidget(_page(
      _ExploreRepository(items: const [], comments: const {}),
      movieLists: FakeMovieListRepository(
          explore: [list(21, mine: true), list(22, mine: false)]),
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('explore-list-share-21')), findsOneWidget);
    expect(find.byKey(const Key('explore-list-save-21')), findsNothing);
    expect(find.byKey(const Key('explore-list-save-22')), findsOneWidget);
  });

  testWidgets('Explore interleaves lists and takes by creation time',
      (tester) async {
    _tallPhone(tester);
    final repository = _ExploreRepository(
      items: [
        _item(
          id: 3,
          title: 'Newest take',
          tag: TakeTag.review,
          createdAt: DateTime.utc(2025, 1, 3),
        ),
        _item(
          id: 4,
          title: 'Oldest take',
          tag: TakeTag.review,
          createdAt: DateTime.utc(2025, 1, 1),
        ),
      ],
      comments: const {},
    );
    final lists = FakeMovieListRepository(
      explore: [
        MovieList(
          id: 21,
          name: 'Community picks',
          owner: const ListPerson(id: 8, username: 'ana'),
          isMine: false,
          filmCount: 2,
          comments: 5,
          createdAt: DateTime.utc(2025, 1, 2),
        ),
      ],
    );

    await tester.pumpWidget(_page(repository, movieLists: lists));
    await tester.pumpAndSettle();

    final newestTake = tester.getTopLeft(
      find.byKey(const ValueKey('explore-card-3')),
    );
    final movieList = tester.getTopLeft(
      find.byKey(const ValueKey('explore-list-21')),
    );
    final oldestTake = tester.getTopLeft(
      find.byKey(const ValueKey('explore-card-4')),
    );
    expect(newestTake.dy, lessThan(movieList.dy));
    expect(movieList.dy, lessThan(oldestTake.dy));
    expect(find.textContaining('Community picks', findRichText: true),
        findsOneWidget);
    expect(find.text(_en.exploreCollectionTag), findsOneWidget);
    expect(
        find.textContaining('collection by', findRichText: true), findsNothing);
    expect(find.byKey(const Key('explore-list-avatar-21')), findsOneWidget);
    expect(find.byKey(const Key('explore-list-like-21')), findsOneWidget);
    expect(find.byKey(const Key('explore-list-comments-21')), findsOneWidget);
    expect(find.byKey(const Key('explore-list-share-21')), findsOneWidget);
    expect(find.byKey(const Key('explore-list-save-21')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('explore-list-posters-21'))).width,
      greaterThan(280),
    );
  });

  testWidgets('Explore collection author avatar and name open their profile',
      (tester) async {
    _tallPhone(tester);
    final repository = _ExploreRepository(items: const [], comments: const {});
    final lists = FakeMovieListRepository(
      explore: [
        MovieList(
          id: 21,
          name: 'Community picks',
          owner: const ListPerson(id: 8, username: 'ana'),
          isMine: false,
          filmCount: 2,
        ),
      ],
    );

    await tester.pumpWidget(_page(repository, movieLists: lists));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('explore-list-avatar-21')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      tester.widget<ProfileScreen>(find.byType(ProfileScreen)).userId,
      8,
    );

    Navigator.of(tester.element(find.byType(ProfileScreen))).pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.byKey(const Key('explore-list-owner-name-21')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      tester.widget<ProfileScreen>(find.byType(ProfileScreen)).userId,
      8,
    );
  });

  testWidgets('Explore collection heart and save actions update the list',
      (tester) async {
    _tallPhone(tester);
    final repository = _ExploreRepository(items: const [], comments: const {});
    final lists = FakeMovieListRepository(
      explore: [
        MovieList(
          id: 21,
          name: 'Community picks',
          owner: const ListPerson(id: 8, username: 'ana'),
          isMine: false,
          filmCount: 2,
        ),
      ],
    );

    await tester.pumpWidget(_page(repository, movieLists: lists));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('explore-list-like-21')));
    await tester.pumpAndSettle();
    expect((await lists.fetchExplore()).single.liked, isTrue);

    await tester.tap(find.byKey(const Key('explore-list-save-21')));
    await tester.pumpAndSettle();
    expect((await lists.fetchExplore()).single.saved, isTrue);
  });

  testWidgets('reopening Explore refreshes community lists', (tester) async {
    _phone(tester);
    final repository = _ExploreRepository(items: const [], comments: const {});
    final lists = _CountingMovieListRepository();

    await tester.pumpWidget(_page(repository, movieLists: lists));
    await tester.pumpAndSettle();
    expect(lists.exploreRequests, 1);

    await tester.pumpWidget(
      _page(repository, movieLists: lists, refreshRevision: 1),
    );
    await tester.pumpAndSettle();
    expect(lists.exploreRequests, 2);
  });

  testWidgets('guests do not request authenticated community lists',
      (tester) async {
    _phone(tester);
    final repository = _ExploreRepository(items: const [], comments: const {});
    final lists = _CountingMovieListRepository();

    await tester.pumpWidget(_page(
      repository,
      movieLists: lists,
      showCommunityLists: false,
    ));
    await tester.pumpAndSettle();

    expect(lists.exploreRequests, 0);
  });

  testWidgets('a failed community-list request can be retried', (tester) async {
    _phone(tester);
    final repository = _ExploreRepository(
      items: [_item(id: 5, title: 'A take', tag: TakeTag.review)],
      comments: const {},
    );
    final lists = _FailOnceMovieListRepository(
      explore: [
        MovieList(
          id: 31,
          name: 'Recovered list',
          owner: const ListPerson(id: 8, username: 'ana'),
          isMine: false,
          filmCount: 1,
        ),
      ],
    );

    await tester.pumpWidget(_page(repository, movieLists: lists));
    await tester.pumpAndSettle();
    expect(find.text(_en.listLoadFailed), findsOneWidget);
    expect(find.byKey(const ValueKey('explore-card-5')), findsOneWidget);

    await tester.tap(find.text(_en.homeSectionErrorRetry));
    await tester.pumpAndSettle();

    expect(lists.exploreRequests, 2);
    expect(find.text(_en.listLoadFailed), findsNothing);
    expect(find.byKey(const ValueKey('explore-list-31')), findsOneWidget);
  });

  testWidgets(
      'a take is a thread: author, text, rounded poster with badge, actions '
      'and reply', (tester) async {
    _phone(tester);
    final repository = _ExploreRepository(
      items: [_item(id: 9, title: 'Forrest Gump', tag: TakeTag.review)],
      comments: const {},
    );

    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    final post = find.byKey(const ValueKey('explore-card-9'));
    final posterFinder = find.byKey(const ValueKey('explore-post-poster'));
    final poster = tester.getRect(posterFinder);
    final author = tester.getRect(find.text('writer9'));
    final body = tester.getRect(find.text('Forrest Gump topic body'));
    final heart = tester.getRect(find.byKey(const Key('take-heart-9')));
    final invite = find.text(
      '${_en.exploreNoRepliesYet} · ${_en.exploreBeFirstRespond}',
    );

    // The poster sits in the text column beside the avatar, not edge to edge.
    expect(poster.left, author.left);
    expect(poster.right, lessThan(tester.getRect(post).right));
    // The text sits on the cover's blurred upper part, inset from its edge.
    final cover =
        tester.getRect(find.byKey(const ValueKey('explore-post-cover')));
    expect(cover.left, author.left);
    expect(cover.bottom, poster.bottom);
    expect(body.left, author.left + 16);
    expect(body.top, greaterThanOrEqualTo(cover.top));
    expect(body.top, greaterThanOrEqualTo(author.bottom));
    expect(poster.top, greaterThanOrEqualTo(body.bottom));
    expect(heart.top, greaterThanOrEqualTo(poster.bottom));
    expect(tester.getRect(invite).top, greaterThanOrEqualTo(heart.bottom));

    // The author's name shows once, with what kind of post it is.
    expect(find.text('writer9'), findsOneWidget);
    expect(find.text(_en.topicTagReview), findsOneWidget);

    // Film title over the image, the reaction (text only) in its corner.
    expect(
      find.descendant(of: posterFinder, matching: find.text('Forrest Gump')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: posterFinder,
        matching: find.text(reactionLabel(_en, FilmReaction.loved)),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('explore-comments-9')), findsOneWidget);
    expect(find.byKey(const Key('explore-save-9')), findsOneWidget);
  });

  testWidgets('a question names its film and does not repeat its reply count',
      (tester) async {
    _phone(tester);
    final repository = _ExploreRepository(
      items: [
        _item(
            id: 7, title: 'Fight Club', tag: TakeTag.question, commentCount: 0),
      ],
      comments: const {},
    );
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.text('Fight Club'), findsOneWidget);
    expect(find.text(_en.topicTagQuestion), findsOneWidget);
    expect(find.text(_en.exploreRepliesShort(0)), findsNothing);
    // No reply yet: one invitation line, no empty avatar or rail.
    expect(
      find.text('${_en.exploreNoRepliesYet} · ${_en.exploreBeFirstRespond}'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('explore-reply-rail')), findsNothing);
  });

  testWidgets('a question previews its first reply on a thread rail',
      (tester) async {
    _phone(tester);
    final repository = _ExploreRepository(
      items: [_item(id: 6, title: 'Q', tag: TakeTag.question)],
      comments: {
        6: [
          const TakeComment(
            id: 61,
            authorId: 8,
            authorName: 'sam',
            body: 'Rail reply',
            isWriter: false,
          ),
        ],
      },
    );
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('explore-reply-rail')), findsOneWidget);
    expect(find.text('Rail reply'), findsWidgets);
    expect(find.text(_en.exploreViewReplies(1)), findsOneWidget);
  });

  testWidgets('a poll fills by share and outlines the viewer\'s vote',
      (tester) async {
    _phone(tester);
    final base = _item(id: 8, title: 'P', tag: TakeTag.poll);
    final repository = _ExploreRepository(
      items: [
        FeedItem(
          film: base.film,
          take: base.take.copyWith(
            pollOptions: const [
              PollOption(id: 1, label: 'joker', votes: 3),
              PollOption(id: 2, label: 'batman', votes: 1),
            ],
            myPollOptionId: 1,
          ),
        ),
      ],
      comments: const {},
    );
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.text('75%'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    Material optionMaterial(int id) => tester.widget<Material>(
          find
              .descendant(
                of: find.byKey(ValueKey('explore-poll-option-$id')),
                matching: find.byType(Material),
              )
              .first,
        );
    final mine = optionMaterial(1).shape! as RoundedRectangleBorder;
    final other = optionMaterial(2).shape! as RoundedRectangleBorder;
    expect(mine.side.width, 1.5);
    expect(other.side, BorderSide.none);
    expect(
      find.text('${_en.pollVoteCount(4)} · ${_en.exploreThanksVoting}'),
      findsOneWidget,
    );
  });

  testWidgets('opening replies posts top-level and nested replies',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _ExploreRepository(
      items: [
        _item(
            id: 3, title: 'A question', tag: TakeTag.question, commentCount: 1),
      ],
      comments: {
        3: [
          const TakeComment(
            id: 31,
            authorId: 8,
            authorName: 'ana',
            body: 'A useful answer',
            isWriter: false,
          ),
        ],
      },
    );
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    _openSheet(tester, repository);
    await tester.pumpAndSettle();
    expect(find.text('A useful answer'), findsWidgets);
    expect(find.byKey(const ValueKey('explore-thread-post')), findsNothing);
    final threadSheet = tester.widget<Material>(
      find.byKey(const ValueKey('explore-thread-sheet')),
    );
    expect(threadSheet.color, LuxeColors.surface);
    expect(
      tester.getSize(find.byKey(const ValueKey('explore-thread-sheet'))).width,
      360,
    );
    expect(
      tester
          .widget<IconButton>(
            find.byKey(const ValueKey('explore-thread-send')),
          )
          .onPressed,
      isNull,
    );

    await tester.enterText(find.byType(TextField), 'Top-level reply');
    await tester.pump();
    expect(
      tester
          .widget<IconButton>(
            find.byKey(const ValueKey('explore-thread-send')),
          )
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.byTooltip(_en.reviewSend));
    await tester.pumpAndSettle();
    expect(repository.lastTakeId, 3);
    expect(repository.lastParentId, isNull);
    expect(find.text('Top-level reply'), findsWidgets);

    await tester.tap(find.text(_en.reviewReply).first);
    await tester.pumpAndSettle();
    expect(find.text(_en.reviewReplyingTo('ana')), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Nested reply');
    await tester.pump();
    await tester.tap(find.byTooltip(_en.reviewSend));
    await tester.pumpAndSettle();
    expect(repository.lastTakeId, 3);
    expect(repository.lastParentId, 31);
    expect(repository.lastBody, '@ana Nested reply');
    expect(repository.lastStance, isNull);
    expect(find.text('@ana Nested reply'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('explore-thread-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('explore-thread-sheet')), findsNothing);
  });

  testWidgets('on wide windows replies open the discussion page, not a pop-up',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _ExploreRepository(
      items: [
        _item(id: 5, title: 'Wide film', tag: TakeTag.review),
      ],
      comments: {
        5: [
          const TakeComment(
            id: 51,
            authorId: 7,
            authorName: 'ana',
            body: 'A wide-screen reply',
            isWriter: false,
          ),
        ],
      },
    );

    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_en.exploreViewReplies(1)));
    await tester.pumpAndSettle();

    final page = find.byType(TopicDetailScreen);
    expect(page, findsOneWidget);
    expect(find.byKey(const ValueKey('explore-thread-dialog')), findsNothing);
    expect(tester.widget<TopicDetailScreen>(page).address, '/take/5');
    expect(
      find.descendant(of: page, matching: find.text('A wide-screen reply')),
      findsOneWidget,
    );
    // Back in the feed, at the same post.
    await tester.tap(find.byKey(const ValueKey('discussion-back')));
    await tester.pumpAndSettle();
    expect(page, findsNothing);
    expect(find.byKey(const ValueKey('explore-card-5')), findsOneWidget);
  });

  testWidgets('replies can be sorted by top score or newest date',
      (tester) async {
    _phone(tester);
    final repository = _ExploreRepository(
      items: [
        _item(id: 6, title: 'Sorted film', tag: TakeTag.question),
      ],
      comments: {
        6: [
          TakeComment(
            id: 61,
            authorId: 7,
            authorName: 'older',
            body: 'Older, popular reply',
            isWriter: false,
            likes: 8,
            createdAt: DateTime(2025),
          ),
          TakeComment(
            id: 62,
            authorId: 8,
            authorName: 'newer',
            body: 'Newer, less popular reply',
            isWriter: false,
            likes: 1,
            createdAt: DateTime(2026),
          ),
        ],
      },
    );

    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();
    _openSheet(tester, repository);
    await tester.pumpAndSettle();

    final thread = find.byKey(const ValueKey('explore-thread-sheet'));
    Finder reply(String text) =>
        find.descendant(of: thread, matching: find.text(text));
    expect(
      tester.getTopLeft(reply('Older, popular reply')).dy,
      lessThan(tester.getTopLeft(reply('Newer, less popular reply')).dy),
    );
    await tester.tap(find.text(_en.exploreSortNewest));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(reply('Newer, less popular reply')).dy,
      lessThan(tester.getTopLeft(reply('Older, popular reply')).dy),
    );
  });

  testWidgets('review replies show old stances but offer no stance picker',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _ExploreRepository(
      items: [
        _item(id: 5, title: 'A review', tag: TakeTag.review),
      ],
      comments: {
        5: [
          const TakeComment(
            id: 51,
            authorId: 7,
            authorName: 'writer',
            body: 'Root review reply',
            isWriter: false,
            stance: ReviewStance.changedMyMind,
          ),
        ],
      },
    );
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    _openSheet(tester, repository);
    await tester.pumpAndSettle();
    // Old comments keep their stance label; new ones can't pick one.
    expect(find.text(_en.reviewVoteChangedMyMind), findsOneWidget);
    expect(
      find.byKey(const ValueKey('review-stance-disagree_but_fair')),
      findsNothing,
    );

    await tester.enterText(find.byType(TextField), 'Fair disagreement');
    await tester.pump();
    await tester.tap(find.byTooltip(_en.reviewSend));
    await tester.pumpAndSettle();

    expect(repository.lastTakeId, 5);
    expect(repository.lastParentId, isNull);
    expect(repository.lastStance, isNull);
    await tester.tap(find.byKey(const ValueKey('explore-thread-close')));
    await tester.pumpAndSettle();
  });

  testWidgets('the author photo and name open their profile', (tester) async {
    _phone(tester);
    final repository = _ExploreRepository(
      items: [_item(id: 9, title: 'Forrest Gump', tag: TakeTag.question)],
      comments: const {},
    );
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    // The photo opens writer9's profile (author id 109).
    await tester.tap(find.byKey(const Key('explore-author-avatar-9')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
        tester.widget<ProfileScreen>(find.byType(ProfileScreen)).userId, 109);

    Navigator.of(tester.element(find.byType(ProfileScreen))).pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ProfileScreen), findsNothing);

    // So does the name.
    await tester.tap(find.text('writer9'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
        tester.widget<ProfileScreen>(find.byType(ProfileScreen)).userId, 109);
  });
}
