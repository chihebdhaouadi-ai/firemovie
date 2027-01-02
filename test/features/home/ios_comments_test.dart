import 'dart:async';

import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/feed_subject.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take_tag.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/topic_detail_screen.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/widgets/people_takes.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/home/views/explore_page.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list_repository.dart';
import 'package:film_wise_mobile/features/movie_lists/presentation/movie_list_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _en = lookupAppLocalizations(const Locale('en'));
final _ios = TargetPlatformVariant.only(TargetPlatform.iOS);

final _take = Take(
  id: 1,
  authorId: 7,
  authorName: 'ana',
  isMine: false,
  reaction: null,
  // Tall enough to push the replies off the screen.
  body: List.filled(60, 'a long thought about this film').join(' '),
  votes: const {},
  myVotes: const {},
  commentCount: 2,
  isMostHelpful: false,
  tag: TakeTag.question,
  createdAt: DateTime.utc(2026, 12, 1),
);

class _Reviews implements ReviewRepository {
  /// Holds the replies back until completed.
  Completer<void>? wait;

  @override
  Future<List<FeedItem>> fetchExploreFeed(
          {int? before, TakeTag? tag, FeedSubject? subject}) async =>
      [
        if (before == null)
          FeedItem(film: const Film(imdbId: 'tt1', title: 'Heat'), take: _take),
      ];

  @override
  Future<List<TakeComment>> fetchComments(int takeId) async {
    await wait?.future;
    return [
      for (var id = 1; id < 3; id++)
        TakeComment(
          id: id,
          authorId: id,
          authorName: 'bo$id',
          body: 'Reply $id',
          isWriter: false,
        ),
    ];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _list = MovieList(
  id: 9,
  name: 'Heists',
  owner: ListPerson(id: 0, username: 'zed'),
  isMine: false,
  filmCount: 9,
  comments: 2,
);

/// As the server: the feed's copy has no films, the list's own page does.
class _Lists extends FakeMovieListRepository {
  _Lists() : super(explore: const [_list]);

  Completer<void>? waitFilms;

  @override
  Future<MovieList> fetchList(int id) async {
    await waitFilms?.future;
    return _list.copyWith(films: [
      for (var i = 0; i < 9; i++) ListFilm(filmId: 'tt$i', title: 'Film $i'),
    ]);
  }

  @override
  Future<List<ListComment>> fetchComments(int id) async => const [
        ListComment(
            id: 1, author: ListPerson(id: 3, username: 'bo'), body: 'Great'),
      ];
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pump(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: page),
    ));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Widget explore({_Reviews? reviews, _Lists? lists}) => ExplorePage(
        reviews: reviews ?? _Reviews(),
        movieLists: lists ?? FakeMovieListRepository(),
        shelf: null,
      );

  Future<void> tap(WidgetTester tester, Finder button) async {
    await tester.ensureVisible(button);
    await tester.pump();
    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 20));
  }

  final replies = find.byKey(const ValueKey('calm-replies-1'));
  final heading = find.text(_en.exploreReplyCount(2));
  final back = find.byKey(const ValueKey('discussion-back'));
  final listComments = find.byKey(const Key('explore-list-comments-9'));

  testWidgets('a post\'s replies button opens its page at the replies',
      variant: _ios, (tester) async {
    await pump(tester, explore());
    await tap(tester, replies);
    expect(find.byType(TopicDetailScreen), findsOneWidget);
    expect(tester.getTopLeft(heading).dy, lessThan(160));
    // The way back stays in sight over them.
    expect(tester.getTopLeft(back).dy, inInclusiveRange(0, 60));
    await close(tester);
  });

  testWidgets('the post itself still opens at its top', variant: _ios,
      (tester) async {
    await pump(tester, explore());
    await tap(tester, find.byKey(const ValueKey('explore-card-1')));
    expect(find.byType(TopicDetailScreen), findsOneWidget);
    final scroll = tester
        .widget<SingleChildScrollView>(
            find.byKey(const ValueKey('discussion-scroll')))
        .controller!;
    expect(scroll.offset, 0);
    await close(tester);
  });

  testWidgets('replies that come late are still what is shown', variant: _ios,
      (tester) async {
    final reviews = _Reviews()..wait = Completer<void>();
    await pump(tester, explore(reviews: reviews));
    await tap(tester, replies);
    reviews.wait!.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Reply 1'), findsOneWidget);
    expect(tester.getTopLeft(heading).dy, lessThan(160));
    await close(tester);
  });

  testWidgets('a reader who moves the page is left where they are',
      variant: _ios, (tester) async {
    final reviews = _Reviews()..wait = Completer<void>();
    await pump(tester, explore(reviews: reviews));
    await tap(tester, replies);
    final page = find.byKey(const ValueKey('discussion-scroll'));
    await tester.drag(page, const Offset(0, 400));
    await tester.pump(const Duration(seconds: 1));
    final scroll = tester.widget<SingleChildScrollView>(page).controller!;
    final read = scroll.offset;
    reviews.wait!.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(scroll.offset, closeTo(read, 1));
    await close(tester);
  });

  testWidgets('a list\'s comment button opens its page at the comments',
      variant: _ios, (tester) async {
    // Its films arrive after the comments, and must not push them away.
    final lists = _Lists()..waitFilms = Completer<void>();
    await pump(tester, explore(lists: lists));
    await tap(tester, listComments);
    expect(find.byType(MovieListScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('explore-thread-sheet')), findsNothing);
    lists.waitFilms!.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final title = find.text(_en.topicCommentsHeading(1));
    expect(tester.getTopLeft(title).dy, lessThan(120));
    expect(find.byKey(const Key('list-comment-composer')), findsOneWidget);
    await close(tester);
  });

  testWidgets('a take on a film\'s page opens at its replies too',
      variant: _ios, (tester) async {
    await pump(
      tester,
      SingleChildScrollView(
        child:
            PeopleTakes(takes: [_take], movieId: 'tt1', repository: _Reviews()),
      ),
    );
    await tap(tester, find.byKey(const Key('take-replies-1')));
    expect(find.byType(TopicDetailScreen), findsOneWidget);
    expect(tester.getTopLeft(heading).dy, lessThan(160));
    await close(tester);
  });

  testWidgets('elsewhere a list\'s comments open over the feed',
      variant: TargetPlatformVariant.only(TargetPlatform.android),
      (tester) async {
    await pump(tester, explore(lists: _Lists()));
    await tap(tester, listComments);
    expect(find.byType(MovieListScreen), findsNothing);
    expect(find.byKey(const ValueKey('explore-thread-sheet')), findsOneWidget);
    await close(tester);
  });
}
