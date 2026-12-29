import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/find/data/find_repository.dart';
import 'package:film_wise_mobile/features/find/data/movie.dart';
import 'package:film_wise_mobile/features/find/views/film_detail_screen.dart';
import 'package:film_wise_mobile/features/home/views/widgets/explore_movie_list_card.dart';
import 'package:film_wise_mobile/features/home/views/widgets/list_film_popup.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list_repository.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

final _en = lookupAppLocalizations(const Locale('en'));

const _owner = ListPerson(id: 2, username: 'ana');

const _films = [
  ListFilm(
      filmId: 'tt1', title: 'The Kid', posterUrl: 'https://img.test/1.jpg'),
  // No poster: not a cover, so covers and films are matched skipping it.
  ListFilm(filmId: 'tt2', title: 'No Poster'),
  ListFilm(
      filmId: 'tt3', title: 'Rag Doll', posterUrl: 'https://img.test/3.jpg'),
];

const _list = MovieList(
  id: 9,
  name: 'samalapa list',
  owner: _owner,
  isMine: false,
  filmCount: 3,
  posters: ['https://img.test/1.jpg', 'https://img.test/3.jpg'],
  comments: 1,
);

Take _take(int id, String body) => Take(
      id: id,
      authorId: 3,
      authorName: 'critic$id',
      isMine: false,
      reaction: null,
      body: body,
      votes: const {},
      myVotes: const {},
      commentCount: 0,
      isMostHelpful: false,
    );

class _Lists implements MovieListRepository {
  final posted = <String>[];

  @override
  Future<MovieList> fetchList(int id) async => const MovieList(
        id: 9,
        name: 'samalapa list',
        owner: _owner,
        isMine: false,
        filmCount: 3,
        films: _films,
      );

  @override
  Future<List<ListComment>> fetchComments(int id) async => const [
        ListComment(id: 1, author: _owner, body: 'Great picks'),
      ];

  @override
  Future<ListComment> postComment(
    int id, {
    String body = '',
    int? parentId,
    XFile? image,
  }) async {
    posted.add(body);
    return ListComment(id: 2, author: _owner, body: body, isMine: true);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _Films extends FindRepository {
  @override
  Future<Movie> fetchDetail(String filmId) async => Movie(
        id: filmId,
        title: 'Rag Doll',
        year: 2023,
        genres: const ['Drama', 'Sport'],
        runtime: 102,
        overview: 'A boxer fights her way back.',
      );
}

class _Reviews implements ReviewRepository {
  final asked = <String>[];

  @override
  Future<List<Take>> fetchTakes(String filmId) async {
    asked.add(filmId);
    return filmId == 'tt1'
        ? [
            _take(1, 'A knockout'),
            _take(2, 'Too long'),
            _take(3, 'Loved it'),
            _take(4, 'Fourth take'),
          ]
        : const [];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Future<void> _pump(WidgetTester tester, Widget child,
    {Size size = const Size(1300, 1000)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  ));
  await tester.pump();
}

void main() {
  testWidgets('covers, title and the card itself open the list',
      (tester) async {
    var opened = 0;
    await _pump(
      tester,
      ExploreMovieListCard(
        list: _list,
        repository: _Lists(),
        reviews: _Reviews(),
        onOpenList: () => opened++,
      ),
    );
    await tester.tap(find.byKey(const ValueKey('movie-list-poster-0')));
    await tester.tap(find.byKey(const ValueKey('movie-list-poster-1')));
    await tester.tap(find.byKey(const Key('explore-list-title-9')));
    // Beside the name, where nothing else is.
    final card = tester.getRect(find.byKey(const Key('explore-list-9')));
    final title =
        tester.getRect(find.byKey(const Key('explore-list-title-9')));
    await tester.tapAt(Offset(card.right - 20, title.center.dy));
    await tester.tapAt(Offset(card.center.dx, card.top + 4));
    expect(opened, 5);
    // The buttons keep their own taps.
    await tester.tap(find.byKey(const Key('explore-list-like-9')));
    await tester.pump();
    expect(opened, 5);
  });

  testWidgets('a film of a list pops up with its takes', (tester) async {
    final reviews = _Reviews();
    await _pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showListFilmPopup(context,
              list: _list, index: 0, lists: _Lists(), reviews: reviews),
          child: const Text('open'),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byKey(const ValueKey('list-film-popup')), findsOneWidget);
    expect(find.text('The Kid'), findsOneWidget);
    expect(reviews.asked, ['tt1']);
    expect(find.text(_en.filmTakeCount(4)), findsOneWidget);
    // The latest two takes are previewed, then "See all".
    expect(find.text('A knockout'), findsOneWidget);
    expect(find.text('Too long'), findsOneWidget);
    expect(find.text('Loved it'), findsNothing);
    expect(find.text(_en.listFilmSeeAllTakes(4)), findsOneWidget);
  });

  testWidgets(
      'a film with no takes invites the first take and shows its details',
      (tester) async {
    final opened = <Widget>[];
    await _pump(
      tester,
      ListFilmPopup(
        list: _list,
        index: 1,
        lists: _Lists(),
        reviews: _Reviews(),
        films: _Films(),
        onOpenPage: opened.add,
      ),
    );
    await tester.pump();

    // The second cover is the third film: the second has no poster.
    expect(find.text('Rag Doll'), findsOneWidget);
    expect(find.text('A boxer fights her way back.'), findsOneWidget);
    expect(find.textContaining('2023'), findsOneWidget);
    // No takes yet: an invitation to write the first one.
    expect(find.text(_en.listFilmFirstTake), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('list-film-popup-write')));
    expect(opened.single, isA<FilmDetailScreen>());
    expect((opened.single as FilmDetailScreen).start, FilmPageStart.writeTake);
  });

  testWidgets('the comment button opens the Explore comment sheet',
      (tester) async {
    final lists = _Lists();
    await _pump(
      tester,
      ExploreMovieListCard(
        list: _list,
        repository: lists,
        reviews: _Reviews(),
        onOpenList: () => fail('comments should not open the list page'),
      ),
    );

    await tester.tap(find.byKey(const Key('explore-list-comments-9')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byKey(const ValueKey('explore-thread-sheet')), findsOneWidget);
    expect(find.text('Great picks'), findsOneWidget);
    // Wide window: the collection sits beside its comments.
    expect(find.byKey(const ValueKey('explore-thread-post')), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('explore-thread-sheet')),
        matching: find.byType(TextField),
      ),
      'Nice list',
    );
    // The send button enables on the frame after typing.
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('explore-thread-send')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(lists.posted, ['Nice list']);
    expect(find.text('Nice list'), findsOneWidget);
    expect(find.text(_en.exploreReplyCount(2)), findsOneWidget);
  });
}
