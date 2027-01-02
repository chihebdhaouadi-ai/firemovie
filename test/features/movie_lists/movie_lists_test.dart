import 'package:film_wise_mobile/features/home/views/widgets/calm/poster_fan.dart';
import 'package:film_wise_mobile/features/popular/data/popular_film.dart';
import 'package:film_wise_mobile/features/popular/data/popular_repository.dart';
import 'dart:convert';

import 'package:bootstrap_icons/bootstrap_icons.dart';

import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/find/data/api_client.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/widgets/comment_thread.dart';
import 'package:film_wise_mobile/features/find/data/find_repository.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list_repository.dart';
import 'package:film_wise_mobile/features/movie_lists/presentation/create_movie_list_screen.dart';
import 'package:film_wise_mobile/features/movie_lists/presentation/movie_list_screen.dart';
import 'package:film_wise_mobile/features/movie_lists/presentation/widgets/movie_list_card.dart';
import 'package:film_wise_mobile/features/movie_lists/presentation/widgets/movie_lists_section.dart';
import 'package:film_wise_mobile/features/profile/data/profile_models.dart';
import 'package:film_wise_mobile/features/profile/data/profile_repository.dart';
import 'package:film_wise_mobile/features/profile/views/profile_screen.dart';
import 'package:film_wise_mobile/features/social/data/social_models.dart';
import 'package:film_wise_mobile/features/social/data/social_repository.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/calm_controls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final _en = lookupAppLocalizations(const Locale('en'));

const _ana = ListPerson(id: 2, username: 'ana');

MovieList _list(int id, String name,
        {ListPerson owner = _ana, bool mine = false}) =>
    MovieList(
      id: id,
      name: name,
      owner: owner,
      isMine: mine,
      filmCount: 2,
      likes: 3,
      comments: 1,
      films: const [
        ListFilm(filmId: 'tt0000001', title: 'Heat'),
        ListFilm(filmId: 'tt0000002', title: 'Ronin'),
      ],
    );

UserProfile _userProfile(
  int id, {
  String? username,
  Friendship friendship = Friendship.none,
  int? friendRequestId,
}) =>
    UserProfile(
      id: id,
      username: username ?? 'user$id',
      watched: 0,
      watchlist: 0,
      reviews: 0,
      friendship: friendship,
      friendRequestId: friendRequestId,
    );

Widget _screen(
  MovieList list,
  MovieListRepository repo, {
  ProfileRepository? profiles,
  SocialRepository? social,
}) =>
    MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MovieListScreen(
        list: list,
        repository: repo,
        profileRepository: profiles ?? _TestProfileRepository(),
        social: social ?? _TestSocialRepository(),
      ),
    );

class _TestProfileRepository extends ProfileRepository {
  _TestProfileRepository({Map<int, UserProfile> profiles = const {}})
      : _profiles = profiles;

  final Map<int, UserProfile> _profiles;

  @override
  Future<UserProfile> fetchUser(int userId) async =>
      _profiles[userId] ?? _userProfile(userId);
}

class _TestSocialRepository extends SocialRepository {
  final followed = <String>[];

  @override
  Future<Friendship> follow(int userId) async {
    followed.add('follow $userId');
    return Friendship.outgoing;
  }

  @override
  Future<Friendship> unfollow(int userId) async {
    followed.add('unfollow $userId');
    return Friendship.none;
  }

  final sentFriendRequests = <int>[];
  final canceledFriendRequests = <int>[];
  final acceptedFriendRequests = <int>[];
  final declinedFriendRequests = <int>[];

  @override
  Future<Connections> connections() async => const Connections(
        following: [],
        followers: [],
        friends: [],
      );

  @override
  Future<int> sendFriendRequest(int userId) async {
    sentFriendRequests.add(userId);
    return 17;
  }

  @override
  Future<void> cancelFriendRequest(int requestId) async {
    canceledFriendRequests.add(requestId);
  }

  @override
  Future<void> acceptFriendRequest(int requestId) async {
    acceptedFriendRequests.add(requestId);
  }

  @override
  Future<void> declineFriendRequest(int requestId) async {
    declinedFriendRequests.add(requestId);
  }
}

/// The text field of the comment box at the bottom of a list.
Finder _commentField() => find.descendant(
      of: find.byKey(const Key('list-comment-composer')),
      matching: find.byType(TextField),
    );

Widget _app(Widget child) => MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

FindRepository _search() => FindRepository(
      client: ApiClient(
        httpClient: MockClient((request) async => http.Response(
              jsonEncode({
                'page': 1,
                'total_pages': 1,
                'total_results': 2,
                'results': [
                  {'film_id': 'tt0113277', 'title': 'Heat', 'year': 1995},
                  {'film_id': 'tt0122690', 'title': 'Ronin', 'year': 1998},
                ],
              }),
              200,
              headers: {'content-type': 'application/json'},
            )),
      ),
    );

class _Popular implements PopularRepository {
  @override
  Future<List<PopularFilm>> fetchThisWeek() async => [
        for (var i = 0; i < 9; i++)
          PopularFilm(filmId: 'tt$i', title: 'Popular $i', year: 2000 + i),
      ];

  @override
  Future<List<PopularFilm>> fetchWithFriends() async => const [];
}

/// A server that refuses every change.
class _Down extends FakeMovieListRepository {
  @override
  Future<MovieList> update(int id, String name, List<ListFilm> films,
          {String description = ''}) async =>
      throw Exception('offline');
}

void main() {
  test('Explore list repository reads the dedicated endpoint', () async {
    final requests = <http.Request>[];
    final repository = ApiMovieListRepository(
      client: ApiClient(
        httpClient: MockClient((request) async {
          requests.add(request);
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'id': 42,
                  'name': 'Community picks',
                  'owner': {'id': 2, 'username': 'ana'},
                  'is_mine': false,
                  'film_count': 1,
                  'created_at': '2025-01-02T00:00:00Z',
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      ),
    );

    final lists = await repository.fetchExplore();

    expect(requests.single.url.path, '/api/movie-lists/explore/');
    expect(lists.map((list) => list.name), ['Community picks']);
    expect(lists.single.createdAt, DateTime.utc(2025, 1, 2));
  });

  testWidgets('My lists offers a new list and shows posted ones',
      (tester) async {
    final repo = FakeMovieListRepository(
      mine: [
        _list(1, 'Heist films',
            owner: const ListPerson(id: 1, username: 'me'), mine: true)
      ],
    );
    await tester.pumpWidget(_app(
      MovieListsSection(owner: MovieListsOwner.mine, repository: repo),
    ));
    await tester.pumpAndSettle();

    expect(find.text(_en.myListsTitle), findsOneWidget);
    expect(find.byKey(const Key('new-movie-list')), findsOneWidget);
    expect(
        find.textContaining('Heist films', findRichText: true), findsOneWidget);
  });

  testWidgets('Friends\' lists hide until a friend posts one', (tester) async {
    await tester.pumpWidget(_app(MovieListsSection(
      owner: MovieListsOwner.friends,
      repository: FakeMovieListRepository(),
    )));
    await tester.pumpAndSettle();
    expect(find.text(_en.friendsListsTitle), findsNothing);

    await tester.pumpWidget(_app(MovieListsSection(
      key: const ValueKey('with-friends'),
      owner: MovieListsOwner.friends,
      repository: FakeMovieListRepository(friends: [_list(5, 'Ana picks')]),
    )));
    await tester.pumpAndSettle();
    expect(find.text(_en.friendsListsTitle), findsOneWidget);
    expect(
        find.textContaining('Ana picks', findRichText: true), findsOneWidget);
  });

  testWidgets(
      'Friends\' lists clip to their viewport and still scroll sideways',
      (tester) async {
    await tester.pumpWidget(_app(
      SizedBox(
        width: 300,
        child: MovieListsSection(
          owner: MovieListsOwner.friends,
          repository: FakeMovieListRepository(
            friends: [
              _list(5, 'Ana picks'),
              _list(6, 'Action films'),
              _list(7, 'Comfort films'),
            ],
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final listView = find.descendant(
      of: find.byKey(const Key('friends-lists')),
      matching: find.byType(ListView),
    );
    expect(tester.widget<ListView>(listView).clipBehavior, Clip.hardEdge);

    final scrollable = find.descendant(
      of: listView,
      matching: find.byType(Scrollable),
    );
    final initialOffset =
        tester.state<ScrollableState>(scrollable).position.pixels;
    await tester.drag(find.byType(MovieListCard).first, const Offset(-180, 0));
    await tester.pumpAndSettle();
    expect(
      tester.state<ScrollableState>(scrollable).position.pixels,
      greaterThan(initialOffset),
    );
  });

  testWidgets('making a list: pick films, then name it and post it',
      (tester) async {
    final repo = FakeMovieListRepository();
    MovieList? posted;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async =>
              posted = await Navigator.of(context).push<MovieList>(
            MaterialPageRoute(
              builder: (_) =>
                  CreateMovieListScreen(repository: repo, find: _search()),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Films first: Next waits for one.
    final next = find.byKey(const Key('list-next'));
    expect(tester.widget<CalmPill>(next).onTap, isNull);
    expect(find.text(_en.listStart), findsOneWidget);
    expect(find.text(_en.listStepOf(1, 2)), findsOneWidget);
    // Ready to type.
    expect(
        tester
            .widget<TextField>(find.byKey(const Key('list-search')))
            .focusNode!
            .hasFocus,
        isTrue);
    expect(find.byKey(const Key('list-name')), findsNothing);

    await tester.enterText(find.byKey(const Key('list-search')), 'heist');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('list-result-tt0113277')));
    await tester.tap(find.byKey(const Key('list-result-tt0122690')));
    await tester.pump();

    expect(find.byKey(const ValueKey('list-picked-tt0122690')), findsOneWidget);
    expect(find.text(_en.listAdded), findsNWidgets(2));
    // Taking one back out.
    await tester.tap(find.byKey(const Key('list-picked-remove-tt0122690')));
    await tester.pump();
    expect(find.byKey(const ValueKey('list-picked-tt0122690')), findsNothing);

    // Then the name: Post waits for it.
    await tester.tap(next);
    await tester.pumpAndSettle();
    final post = find.byKey(const Key('list-post'));
    expect(tester.widget<CalmPill>(post).onTap, isNull);
    expect(find.text(_en.listStepOf(2, 2)), findsOneWidget);
    expect(find.text(_en.listFilmCount(1)), findsOneWidget);
    // Back goes to the films, and they are still there.
    await tester.tap(find.byKey(const ValueKey('list-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('list-picked-tt0113277')), findsOneWidget);
    await tester.tap(next);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('list-name')), 'Heist films');
    await tester.enterText(
        find.byKey(const Key('list-about')), 'Plans go wrong.');
    await tester.pump();
    await tester.tap(post);
    await tester.pumpAndSettle();

    expect(posted?.name, 'Heist films');
    expect(posted?.description, 'Plans go wrong.');
    expect(posted?.films.map((f) => f.title), ['Heat']);
    expect((await repo.fetchMine()).single.name, 'Heist films');
  });

  for (final size in const [Size(390, 844), Size(1300, 900)]) {
    testWidgets(
        'the glass look at ${size.width}: films to tap, then the list '
        'as it will look',
        variant: TargetPlatformVariant.only(TargetPlatform.iOS),
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repo = FakeMovieListRepository();
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // The bee and its light never stop.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: CreateMovieListScreen(
            repository: repo, find: _search(), popular: _Popular()),
      ));
      await tester.pumpAndSettle();
      Finder popular(int i) => find.byKey(ValueKey('list-popular-tt$i'));
      Finder picked(String id) => find.byKey(ValueKey('list-picked-$id'));
      expect(find.text(_en.shelfPopular), findsOneWidget);
      // The keyboard of a phone would cover them.
      expect(
          tester
              .widget<TextField>(find.byKey(const Key('list-search')))
              .focusNode!
              .hasFocus,
          size.width > 640);

      // A tap puts one in the list and marks it; another takes it out.
      await tester.tap(popular(1));
      await tester.pumpAndSettle();
      expect(picked('tt1'), findsOneWidget);
      expect(tester.widget<CalmTap>(popular(1)).selected, isTrue);
      expect(tester.widget<CalmTap>(popular(0)).selected, isFalse);
      await tester.tap(popular(1));
      await tester.pumpAndSettle();
      expect(picked('tt1'), findsNothing);
      await tester.tap(popular(0));
      await tester.pumpAndSettle();

      // What was searched for takes their place.
      await tester.enterText(find.byKey(const Key('list-search')), 'heist');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text(_en.shelfPopular), findsNothing);
      await tester.tap(find.byKey(const Key('list-result-tt0113277')));
      await tester.pumpAndSettle();
      expect(find.text(_en.listAdded), findsOneWidget);
      expect(find.text(_en.listAdd), findsOneWidget);

      await tester.tap(find.byKey(const Key('list-next')));
      await tester.pumpAndSettle();
      expect(find.byType(PosterFan), findsOneWidget);
      expect(find.text(_en.listFilmCount(2)), findsOneWidget);
      await tester.enterText(find.byKey(const Key('list-name')), 'Tonight');
      await tester.pump();
      await tester.tap(find.byKey(const Key('list-post')));
      await tester.pumpAndSettle();
      final made = (await repo.fetchMine()).single;
      expect(made.name, 'Tonight');
      expect(made.films.map((film) => film.title), ['Popular 0', 'Heat']);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('wide windows centre it, and a started list asks before closing',
      (tester) async {
    tester.view.physicalSize = const Size(1300, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CreateMovieListScreen(
          repository: FakeMovieListRepository(), find: _search()),
    ));
    await tester.pumpAndSettle();
    final sheet = tester.getRect(find.byKey(const ValueKey('list-sheet')));
    expect(sheet.center.dx, 650);
    expect(sheet.width, 600);

    await tester.enterText(find.byKey(const Key('list-search')), 'heist');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('list-result-tt0113277')));
    await tester.tap(find.byKey(const Key('list-result-tt0122690')));
    await tester.pumpAndSettle();

    // Holding the second and dragging it over the first swaps them.
    final first = find.byKey(const ValueKey('list-picked-tt0113277'));
    final second = find.byKey(const ValueKey('list-picked-tt0122690'));
    expect(tester.getRect(first).left, lessThan(tester.getRect(second).left));
    final hold = await tester.startGesture(tester.getCenter(second));
    await tester.pump(const Duration(milliseconds: 300));
    await hold.moveTo(tester.getCenter(first));
    await tester.pump();
    await hold.up();
    await tester.pumpAndSettle();
    expect(tester.getRect(second).left, lessThan(tester.getRect(first).left));

    await tester.tapAt(const Offset(20, 450));
    await tester.pumpAndSettle();
    expect(find.text(_en.listDiscardTitle), findsOneWidget);
  });

  testWidgets('a list that could not be saved says so and keeps the words',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CreateMovieListScreen(
        repository: _Down(),
        find: _search(),
        editing: _list(1, 'Mine', mine: true)
            .copyWith(films: const [ListFilm(filmId: 'tt1', title: 'Heat')]),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('list-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('list-post')));
    await tester.pumpAndSettle();
    expect(find.text(_en.listPostFailed), findsOneWidget);
    expect(find.text('Mine'), findsOneWidget);
  });

  testWidgets('a friend\'s list can get a heart and a comment', (tester) async {
    final repo = FakeMovieListRepository(friends: [_list(5, 'Ana picks')]);
    await tester.pumpWidget(_screen(_list(5, 'Ana picks'), repo));
    await tester.pumpAndSettle();

    expect(find.text(_en.listBy('ana')), findsOneWidget);
    expect(find.byKey(const ValueKey('wall-tt0000001')), findsOneWidget);
    await tester.tap(find.byKey(const Key('list-menu')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('list-menu-delete')), findsNothing);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('list-heart')));
    await tester.pumpAndSettle();
    expect((await repo.fetchList(5)).liked, isTrue);
    expect(find.text('4'), findsOneWidget);

    // The comment box sits at the bottom, like on a topic.
    await tester.tap(find.byKey(const Key('list-comment-button')));
    await tester.pumpAndSettle();
    await tester.enterText(_commentField(), 'Great picks!');
    await tester.tap(find.byTooltip(_en.reviewSend));
    await tester.pumpAndSettle();
    expect(find.text('Great picks!'), findsOneWidget);
    expect((await repo.fetchList(5)).comments, 2);
    expect(find.text(_en.topicCommentsHeading(1)), findsOneWidget);
  });

  testWidgets('Follow and Unfollow beside the owner', (tester) async {
    final repo = FakeMovieListRepository(friends: [_list(5, 'Ana picks')]);
    final social = _TestSocialRepository();
    await tester.pumpWidget(_screen(
      _list(5, 'Ana picks'),
      repo,
      profiles: _TestProfileRepository(
        profiles: {2: _userProfile(2, username: 'ana')},
      ),
      social: social,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text(_en.listFollowAction));
    await tester.pumpAndSettle();

    expect(find.text(_en.friendCancelRequest), findsOneWidget);

    await tester.tap(find.text(_en.friendCancelRequest));
    await tester.pumpAndSettle();
    expect(social.followed, ['follow 2', 'unfollow 2']);
    expect(find.text(_en.listFollowAction), findsOneWidget);
  });

  testWidgets('tapping the list owner opens their profile', (tester) async {
    final repo = FakeMovieListRepository(friends: [_list(5, 'Ana picks')]);
    final listWithoutOwnerId = _list(
      5,
      'Ana picks',
      owner: const ListPerson(id: 0, username: 'ana'),
    );
    await tester.pumpWidget(_screen(
      listWithoutOwnerId,
      repo,
      profiles: _TestProfileRepository(
        profiles: {2: _userProfile(2, username: 'ana')},
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text(_en.listFollowAction), findsOneWidget);
    await tester.tap(find.byKey(const Key('list-owner-profile')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('ana'), findsOneWidget);
  });

  testWidgets(
      'comments preview the first reply and View all expands the thread',
      (tester) async {
    final repo = FakeMovieListRepository(friends: [_list(5, 'Ana picks')]);
    final root = await repo.postComment(5, body: 'Root comment');
    await repo.postComment(5, body: 'First reply', parentId: root.id);
    await repo.postComment(5, body: 'Second reply', parentId: root.id);
    await tester.pumpWidget(_screen(_list(5, 'Ana picks'), repo));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('list-comment-button')));
    await tester.pumpAndSettle();

    expect(find.text('First reply'), findsOneWidget);
    expect(find.text('Second reply'), findsNothing);
    expect(find.text(_en.reviewViewAllReplies), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_en.reviewViewAllReplies));
    await tester.pumpAndSettle();

    expect(find.text('Second reply'), findsOneWidget);
  });

  testWidgets('your comment on a list can be edited', (tester) async {
    final repo = FakeMovieListRepository(friends: [_list(5, 'Ana picks')]);
    final mine = await repo.postComment(5, body: 'Graet list');
    await tester.pumpWidget(_screen(_list(5, 'Ana picks'), repo));
    await tester.pumpAndSettle();
    final edit = find.byKey(Key('comment-edit-${mine.id}'));
    await tester.ensureVisible(edit);
    await tester.pumpAndSettle();
    await tester.tap(edit);
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const ValueKey('take-field')), 'Great list');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('take-send')));
    await tester.pumpAndSettle();
    expect((await repo.fetchComments(5)).single.body, 'Great list');
    expect(find.text('Great list'), findsOneWidget);
    expect(find.textContaining(' · Edited'), findsOneWidget);
  });

  testWidgets('your comment on a list can be deleted, with its replies',
      (tester) async {
    final repo = FakeMovieListRepository(friends: [_list(5, 'Ana picks')]);
    final mine = await repo.postComment(5, body: 'Great list');
    await repo.postComment(5, body: 'Thanks', parentId: mine.id);
    await tester.pumpWidget(_screen(_list(5, 'Ana picks'), repo));
    await tester.pumpAndSettle();
    final delete = find.byKey(Key('comment-delete-${mine.id}'));
    await tester.ensureVisible(delete);
    await tester.pumpAndSettle();
    await tester.tap(delete);
    await tester.pumpAndSettle();
    await tester.tap(find.text(_en.takeCancel));
    await tester.pumpAndSettle();
    expect(await repo.fetchComments(5), hasLength(2));

    await tester.tap(delete);
    await tester.pumpAndSettle();
    expect(find.text(_en.commentDeleteBody), findsOneWidget);
    await tester.tap(find.descendant(
        of: find.byType(AlertDialog), matching: find.text(_en.takeActionDelete)));
    await tester.pumpAndSettle();
    expect(await repo.fetchComments(5), isEmpty);
    expect(find.text('Great list'), findsNothing);
    expect(find.text('Thanks'), findsNothing);
  });

  testWidgets('a comment can be long', (tester) async {
    final repo = FakeMovieListRepository(friends: [_list(5, 'Ana picks')]);
    await tester.pumpWidget(_screen(_list(5, 'Ana picks'), repo));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('list-comment-button')));
    await tester.pumpAndSettle();
    final long = 'word ' * 3000;
    await tester.enterText(_commentField(), '$long and more');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect((await repo.fetchComments(5)).single.body, long.trim());
  });

  testWidgets('tapping a comment or reply author opens their profile',
      (tester) async {
    final repo = FakeMovieListRepository(friends: [_list(5, 'Ana picks')]);
    final root = await repo.postComment(5, body: 'Root comment');
    await repo.postComment(5, body: 'Reply', parentId: root.id);
    await tester.pumpWidget(_screen(_list(5, 'Ana picks'), repo));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('list-comment-button')));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('comment-profile-1001')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('user1'), findsOneWidget);
  });

  testWidgets('the collection action bar saves a friend list directly',
      (tester) async {
    final repo = FakeMovieListRepository(friends: [_list(5, 'Ana picks')]);
    await tester.pumpWidget(_screen(_list(5, 'Ana picks'), repo));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('list-save')), findsOneWidget);
    await tester.tap(find.byKey(const Key('list-save')));
    await tester.pumpAndSettle();

    expect((await repo.fetchList(5)).saved, isTrue);
    // On the button and in the message.
    expect(find.byIcon(BootstrapIcons.bookmark_fill), findsNWidgets(2));
    expect(find.text(_en.listSavedToast), findsOneWidget);
  });

  testWidgets('the owner can heart their own list too', (tester) async {
    final me = const ListPerson(id: 1, username: 'me');
    final repo = FakeMovieListRepository(
        mine: [_list(1, 'Mine', owner: me, mine: true)]);
    await tester
        .pumpWidget(_screen(_list(1, 'Mine', owner: me, mine: true), repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('list-heart')));
    await tester.pumpAndSettle();
    expect((await repo.fetchList(1)).liked, isTrue);
    expect(find.byIcon(BootstrapIcons.heart_fill), findsOneWidget);
    expect(find.text('4'), findsOneWidget);

    await tester.tap(find.byKey(const Key('list-heart')));
    await tester.pumpAndSettle();
    expect((await repo.fetchList(1)).liked, isFalse);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets(
      'replying to a comment threads it under the comment, the owner marked as writer',
      (tester) async {
    final me = const ListPerson(id: 1, username: 'me');
    final repo = FakeMovieListRepository(
        mine: [_list(1, 'Mine', owner: me, mine: true)]);
    await tester
        .pumpWidget(_screen(_list(1, 'Mine', owner: me, mine: true), repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('list-comment-button')));
    await tester.pumpAndSettle();
    await tester.enterText(_commentField(), 'Why no Heat?');
    await tester.tap(find.byTooltip(_en.reviewSend));
    await tester.pumpAndSettle();
    expect(find.byType(CommentThread), findsOneWidget);
    expect(find.text(_en.reviewWriterBadge.toUpperCase()), findsOneWidget);

    await tester.ensureVisible(find.text(_en.reviewReply));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_en.reviewReply));
    await tester.pumpAndSettle();
    expect(find.text(_en.reviewReplyingTo('me')), findsOneWidget);
    await tester.enterText(_commentField(), 'It is first!');
    await tester.tap(find.byTooltip(_en.reviewSend));
    await tester.pumpAndSettle();

    final comments = await repo.fetchComments(1);
    expect(comments.map((c) => c.body), ['Why no Heat?', 'It is first!']);
    expect(comments.last.parentId, comments.first.id);
    expect(find.text(_en.reviewReplyingTo('me')), findsNothing);
    expect(find.text(_en.topicCommentsHeading(2)), findsOneWidget);
  });

  testWidgets('the owner can delete their list', (tester) async {
    final me = const ListPerson(id: 1, username: 'me');
    final repo = FakeMovieListRepository(
        mine: [_list(1, 'Mine', owner: me, mine: true)]);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push<void>(MaterialPageRoute(
            builder: (_) => MovieListScreen(
                list: _list(1, 'Mine', owner: me, mine: true),
                repository: repo),
          )),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('list-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('list-menu-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('list-delete-confirm')));
    await tester.pumpAndSettle();

    expect(find.byType(MovieListScreen), findsNothing);
    expect(await repo.fetchMine(), isEmpty);
  });

  testWidgets(
      'on a long list a Comments button shows until the comments are on screen, then the box',
      (tester) async {
    final long = MovieList(
      id: 7,
      name: 'Everything',
      owner: _ana,
      isMine: false,
      filmCount: 30,
      likes: 0,
      comments: 0,
      films: [
        for (var i = 0; i < 30; i++)
          ListFilm(filmId: 'tt${1000000 + i}', title: 'Film $i'),
      ],
    );
    final repo = FakeMovieListRepository(friends: [long]);
    await tester.pumpWidget(_screen(long, repo));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('list-comments-open')), findsOneWidget);
    expect(find.byKey(const Key('list-comment-composer')), findsNothing);

    await tester.tap(find.byKey(const Key('list-comments-open')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('list-comments-open')), findsNothing);
    expect(find.byKey(const Key('list-comment-composer')), findsOneWidget);
    expect(find.text(_en.listCommentsEmpty), findsOneWidget);
    // Sliding down shows the comments; it doesn't pop the keyboard up.
    expect(
        tester.widget<TextField>(_commentField()).focusNode?.hasFocus, isFalse);

    // Back at the top, the button comes back.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 3000));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('list-comments-open')), findsOneWidget);
  });

  testWidgets('wide windows have the comments beside the films',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = FakeMovieListRepository(friends: [_list(5, 'Ana picks')]);
    await tester.pumpWidget(_screen(_list(5, 'Ana picks'), repo));
    await tester.pumpAndSettle();

    // Ready to write from the start, with no bar over the page.
    expect(find.byKey(const Key('list-comments-open')), findsNothing);
    final films = tester.getRect(find.byKey(const ValueKey('wall-tt0000002')));
    final box = tester.getRect(find.byKey(const Key('list-comment-composer')));
    expect(box.left, greaterThan(films.right));

    await tester.enterText(_commentField(), 'Great picks!');
    await tester.tap(find.byTooltip(_en.reviewSend));
    await tester.pumpAndSettle();
    expect(find.text('Great picks!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the save button says what it did', (tester) async {
    final repo = FakeMovieListRepository(friends: [_list(5, 'Ana picks')]);
    await tester.pumpWidget(_screen(_list(5, 'Ana picks'), repo));
    await tester.pumpAndSettle();
    final save = find.byKey(const Key('list-save'));
    Finder saying(String text) =>
        find.descendant(of: save, matching: find.text(text));
    expect(saying(_en.listSave), findsOneWidget);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(saying(_en.listSavedNow), findsOneWidget);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(saying(_en.listSave), findsOneWidget);
  });

  testWidgets('films are numbered in the order of the list', (tester) async {
    final repo = FakeMovieListRepository(friends: [_list(5, 'Ana picks')]);
    await tester.pumpWidget(_screen(_list(5, 'Ana picks'), repo));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('1. Heat'), findsOneWidget);
    // The number stands low in the middle of the cover.
    final film = find.byKey(const ValueKey('wall-tt0000002'));
    Finder within(String text) =>
        find.descendant(of: film, matching: find.text(text));
    final number = tester.getCenter(within('2'));
    expect(number.dx, closeTo(tester.getCenter(film).dx, 1));
    expect(number.dy, greaterThan(tester.getCenter(film).dy));
    // The title under it; the cover has it too while there is no picture.
    expect(number.dy, lessThan(tester.getRect(within('Ronin').last).top));
    expect(find.bySemanticsLabel('2. Ronin'), findsOneWidget);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    for (final width in const [320.0, 900.0, 1280.0]) {
      testWidgets('fits ${width.round()} px in ${locale.languageCode}',
          (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final list = _list(5, 'A rather long name for a list of films');
        await tester.pumpWidget(MaterialApp(
          locale: locale,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MovieListScreen(
            list: list,
            repository: FakeMovieListRepository(friends: [list]),
            profileRepository: _TestProfileRepository(profiles: {
              2: _userProfile(2,
                  friendship: Friendship.incoming, friendRequestId: 4),
            }),
            social: _TestSocialRepository(),
          ),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('the comment count up top focuses the comment box',
      (tester) async {
    final repo = FakeMovieListRepository(friends: [_list(5, 'Ana picks')]);
    await tester.pumpWidget(_screen(_list(5, 'Ana picks'), repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('list-comment-button')));
    await tester.pumpAndSettle();

    final input = tester.widget<TextField>(_commentField());
    expect(input.focusNode?.hasFocus, isTrue);
  });

  testWidgets(
      'someone else\'s list: the menu offers Share and Save, and a saved list shows under Saved lists',
      (tester) async {
    final repo = FakeMovieListRepository(friends: [_list(5, 'Ana picks')]);
    await tester.pumpWidget(_screen(_list(5, 'Ana picks'), repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('list-menu')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('list-menu-share')), findsOneWidget);
    expect(find.byKey(const Key('list-menu-save')), findsOneWidget);
    expect(find.byKey(const Key('list-menu-edit')), findsNothing);
    expect(find.byKey(const Key('list-menu-delete')), findsNothing);

    await tester.tap(find.byKey(const Key('list-menu-save')));
    await tester.pumpAndSettle();
    expect((await repo.fetchList(5)).saved, isTrue);
    expect(find.text(_en.listSavedToast), findsOneWidget);

    // The menu now offers to take it back off.
    await tester.tap(find.byKey(const Key('list-menu')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('list-menu-save')),
        matching: find.byIcon(BootstrapIcons.bookmark_fill),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('list-menu-save')),
        matching: find.text(_en.listUnsave),
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(_app(
      MovieListsSection(owner: MovieListsOwner.saved, repository: repo),
    ));
    await tester.pumpAndSettle();
    expect(find.text(_en.savedListsTitle), findsOneWidget);
    expect(
        find.textContaining('Ana picks', findRichText: true), findsOneWidget);
  });

  testWidgets('Saved lists hide until you save one', (tester) async {
    final repo = FakeMovieListRepository(friends: [_list(5, 'Ana picks')]);
    await tester.pumpWidget(_app(
      MovieListsSection(owner: MovieListsOwner.saved, repository: repo),
    ));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('saved-lists')), findsNothing);
  });

  testWidgets(
      'your own list: the menu offers Share, Edit and Delete, and Edit renames it',
      (tester) async {
    const me = ListPerson(id: 1, username: 'me');
    final repo = FakeMovieListRepository(
        mine: [_list(1, 'Mine', owner: me, mine: true)]);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MovieListScreen(
          list: _list(1, 'Mine', owner: me, mine: true), repository: repo),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('list-menu')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('list-menu-share')), findsOneWidget);
    expect(find.byKey(const Key('list-menu-edit')), findsOneWidget);
    expect(find.byKey(const Key('list-menu-delete')), findsOneWidget);
    expect(find.byKey(const Key('list-menu-save')), findsNothing);

    await tester.tap(find.byKey(const Key('list-menu-edit')));
    await tester.pumpAndSettle();

    // The edit screen starts from the list as it is.
    expect(find.text(_en.listEditTitle), findsOneWidget);
    expect(find.byKey(const ValueKey('list-picked-tt0000002')), findsOneWidget);
    await tester.tap(find.byKey(const Key('list-next')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('list-name')), 'Night drives');
    await tester.pump();
    await tester.tap(find.byKey(const Key('list-post')));
    await tester.pumpAndSettle();

    expect(find.byType(CreateMovieListScreen), findsNothing);
    expect(find.text('Night drives'), findsNWidgets(2));
    expect((await repo.fetchMine()).single.name, 'Night drives');
  });

  testWidgets('Share in the menu sends the list to the friends you pick',
      (tester) async {
    const me = ListPerson(id: 1, username: 'me');
    final repo = FakeMovieListRepository(
        mine: [_list(1, 'Mine', owner: me, mine: true)]);
    final social = SocialRepository(
      client: ApiClient(
        httpClient: MockClient((request) async => http.Response(
              jsonEncode({
                'following': [],
                'followers': [],
                'friends': [
                  {'id': 2, 'username': 'ana'},
                  {'id': 3, 'username': 'bo'},
                ],
              }),
              200,
              headers: {'content-type': 'application/json'},
            )),
      ),
    );
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MovieListScreen(
        list: _list(1, 'Mine', owner: me, mine: true),
        repository: repo,
        social: social,
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('list-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('list-menu-share')));
    await tester.pumpAndSettle();

    expect(find.text(_en.takeShareTitle), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('share-list-friend-2')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('share-list-send')));
    await tester.pumpAndSettle();

    expect(repo.shares[1], [2]);
    expect(find.text(_en.takeShareSent(1)), findsOneWidget);
  });
}
