import 'package:film_wise_mobile/features/find/data/suggestion.dart';
import 'package:film_wise_mobile/features/find/data/movie.dart';
import 'package:film_wise_mobile/features/find/data/find_repository.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/home/bloc/home_bloc.dart';
import 'package:film_wise_mobile/features/home/bloc/home_screen_event.dart';
import 'package:film_wise_mobile/features/home/bloc/home_screen_state.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/home/data/home_repository.dart';
import 'package:film_wise_mobile/features/home/views/edit_film_list_screen.dart';
import 'package:film_wise_mobile/features/home/views/random_pick_screen.dart';
import 'package:film_wise_mobile/features/home/views/tabs/films_tab.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list_repository.dart';
import 'package:film_wise_mobile/features/movie_lists/presentation/movie_list_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

class _Finder extends FindRepository {
  @override
  Future<List<Suggestion>> suggest(String query,
          {SuggestionKind? kind}) async =>
      const [FilmSuggestion(Movie(id: 'tt2543164', title: 'Arrival'))];
}

void main() {
  testWidgets('Collections: the top 5, then one shelf at a time',
      (tester) async {
    final bloc = _bloc();
    await _pumpTab(tester, bloc, top5: [_dune], watched: _films(3));

    expect(find.text(_en.homeTop5Title), findsOneWidget);
    expect(find.byKey(const ValueKey('top5-1')), findsOneWidget);
    for (final free in [2, 3, 4, 5]) {
      expect(find.byKey(ValueKey('top5-add-$free')), findsOneWidget);
    }
    // Only the shelf that is open shows its films; its count is in the name.
    expect(find.text('${_en.homeWatchedTitle} 3'), findsOneWidget);
    expect(find.byKey(const ValueKey('wall-tt2')), findsOneWidget);

    await _tap(tester, const ValueKey('shelf-watchlist'));
    expect(find.byKey(const ValueKey('wall-tt2')), findsNothing);
    expect(find.text(_en.collectionsWatchlistEmpty), findsOneWidget);
  });

  testWidgets('Edit stands right beside the words, on their line',
      (tester) async {
    final bloc = _bloc();
    await _pumpTab(tester, bloc, top5: [_dune]);
    final words = tester.getRect(find.text(_en.homeTop5Title));
    final edit = tester.getRect(find.byKey(const ValueKey('top5-edit')));
    expect(edit.left - words.right, inInclusiveRange(8, 24));
    expect(words.center.dy, inInclusiveRange(edit.top, edit.bottom));
  });

  testWidgets('favourites are changed in place', (tester) async {
    final repository = FakeHomeRepository(seed: {
      HomeList.top5: [_dune],
    });
    final bloc = HomeBloc(
      repository: repository,
      gateway: FakePointsGateway(),
      isSignedIn: () => true,
    )..add(const HomeStarted());
    addTearDown(bloc.close);
    await tester.pumpWidget(_app(
      bloc,
      Scaffold(
        body: SingleChildScrollView(
          child: BlocBuilder<HomeBloc, HomeScreenState>(
            builder: (context, state) => state is HomeLoaded
                ? FilmsTab(
                    movieLists: FakeMovieListRepository(),
                    finder: _Finder(),
                    state: state,
                  )
                : const SizedBox(),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    final cross = find.byKey(const ValueKey('top5-remove-1'));
    expect(cross, findsNothing);
    await _tap(tester, const ValueKey('top5-edit'));
    expect(find.text(_en.exploreFilterDone), findsOneWidget);
    await tester.tap(cross);
    await tester.pumpAndSettle();
    expect(await repository.fetch(HomeList.top5), isEmpty);

    await _tap(tester, const ValueKey('top5-add-1'));
    await tester.enterText(
        find.byKey(const ValueKey('subject-search')), 'arrival');
    await tester.pumpAndSettle();
    await _tap(tester, const ValueKey('subject-tt2543164'));
    expect(find.byKey(const ValueKey('top5-finder')), findsNothing);
    expect((await repository.fetch(HomeList.top5)).single.title, 'Arrival');
  });

  testWidgets('favourites are small, and still larger than the shelves',
      (tester) async {
    for (final (width, across) in const [(390.0, 3), (1000.0, 5)]) {
      await _pumpTab(tester, _bloc(),
          size: Size(width, 1600), top5: _films(5), watched: _films(9));
      Rect place(int i) => tester.getRect(find.byKey(ValueKey('top5-$i')));
      expect(place(across).top, place(1).top);
      for (var i = 1; i <= 5; i++) {
        expect(place(i).height / place(i).width, closeTo(1.5, .03));
        expect(place(i).width, lessThanOrEqualTo(132));
      }
      final watched = tester.getSize(find.byKey(const ValueKey('wall-tt1')));
      expect(watched.width, lessThan(place(1).width), reason: '$width');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('shelves show films only, without adding or editing',
      (tester) async {
    await _pumpTab(tester, _bloc(), watched: _films(2), watchlist: _films(2));
    for (final shelf in ['watched', 'watchlist']) {
      await _tap(tester, ValueKey('shelf-$shelf'));
      expect(find.byKey(const ValueKey('wall-tt1')), findsOneWidget);
      expect(find.text(_en.homeSectionEmptyAction), findsNothing);
      expect(find.text(_en.collectionsEdit), findsNothing);
    }
  });

  testWidgets('a long shelf is folded and can be searched', (tester) async {
    await _pumpTab(tester, _bloc(), watched: _films(30));
    expect(find.byKey(const ValueKey('wall-tt24')), findsOneWidget);
    expect(find.byKey(const ValueKey('wall-tt25')), findsNothing);

    // Searching looks through all of it.
    await tester.enterText(
        find.byKey(const ValueKey('shelf-search')), 'film 29');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('wall-tt29')), findsOneWidget);
    expect(find.byKey(const ValueKey('wall-tt1')), findsNothing);
    await tester.enterText(
        find.byKey(const ValueKey('shelf-search')), 'nothing');
    await tester.pumpAndSettle();
    expect(find.text(_en.listSearchEmpty), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('shelf-search')), '');
    await tester.pumpAndSettle();
    await _tap(tester, const ValueKey('shelf-all'));
    expect(find.byKey(const ValueKey('wall-tt30')), findsOneWidget);
  });

  testWidgets('a short shelf can be searched too, a single film not',
      (tester) async {
    await _pumpTab(tester, _bloc(), watched: _films(5), watchlist: _films(1));
    expect(find.byKey(const ValueKey('shelf-search')), findsOneWidget);
    await _tap(tester, const ValueKey('shelf-watchlist'));
    expect(find.byKey(const ValueKey('shelf-search')), findsNothing);
    expect(find.byKey(const ValueKey('shelf-random')), findsNothing);
  });

  testWidgets('Watched can choose a film, as the watchlist does',
      (tester) async {
    await _pumpTab(tester, _bloc(), watched: _films(3), watchlist: _films(3));
    await _tap(tester, const ValueKey('shelf-watchlist'));
    expect(find.byKey(const ValueKey('shelf-random')), findsOneWidget);
    await _tap(tester, const ValueKey('shelf-watched'));
    await tester.tap(find.byKey(const ValueKey('shelf-random')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(RandomPickScreen), findsOneWidget);
  });

  testWidgets('My lists shows yours, not the ones you saved', (tester) async {
    const ana = ListPerson(id: 2, username: 'ana');
    MovieList list(int id, String name, {bool mine = false}) => MovieList(
          id: id,
          name: name,
          owner: ana,
          isMine: mine,
          filmCount: 2,
          saved: !mine,
        );
    await _pumpTab(
      tester,
      _bloc(),
      lists: FakeMovieListRepository(
        mine: [list(1, 'Heists', mine: true)],
        friends: [list(2, 'Ana picks')],
      ),
    );
    await _tap(tester, const ValueKey('shelf-lists'));

    expect(find.byKey(const Key('new-movie-list')), findsOneWidget);
    expect(find.text('Heists'), findsOneWidget);
    expect(find.text(_en.savedListsTitle), findsNothing);
    expect(find.text('Ana picks'), findsNothing);

    await _tap(tester, const ValueKey('shelf-list-1'));
    expect(find.byType(MovieListScreen), findsOneWidget);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    for (final width in const [320.0, 1000.0]) {
      testWidgets(
          'every shelf fits ${width.round()} px in ${locale.languageCode}',
          (tester) async {
        await _pumpTab(tester, _bloc(),
            size: Size(width, 900),
            locale: locale,
            top5: _films(2),
            watched: _films(20),
            watchlist: _films(20));
        for (final shelf in CollectionShelf.values.take(3)) {
          await _tap(tester, ValueKey('shelf-${shelf.name}'));
          expect(tester.takeException(), isNull, reason: shelf.name);
        }
      });
    }
  }

  testWidgets(
      'the edit page numbers Top 5, removes films and stops adding '
      'at five', (tester) async {
    final films = [
      for (var i = 1; i <= 5; i++) Film(imdbId: 'tt$i', title: 'Film $i'),
    ];
    final bloc = HomeBloc(
      repository: FakeHomeRepository(seed: {HomeList.top5: films}),
      gateway: FakePointsGateway(),
    )..add(const HomeStarted());
    addTearDown(bloc.close);
    await tester.pumpWidget(_app(
      bloc,
      EditFilmListScreen(list: HomeList.top5, title: _en.homeTop5Title),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Film 1'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text(_en.homeEditListFull), findsOneWidget);
    expect(find.byKey(const Key('edit-list-add')), findsNothing);

    await tester.tap(find.byKey(const Key('edit-list-remove-tt3')));
    await tester.pumpAndSettle();

    expect(find.text('Film 3'), findsNothing);
    expect(find.byKey(const Key('edit-list-add')), findsOneWidget);
  });

  testWidgets('the menu shares the list as text', (tester) async {
    final films = [
      for (var i = 1; i <= 2; i++) Film(imdbId: 'tt$i', title: 'Film $i'),
    ];
    final bloc = HomeBloc(
      repository: FakeHomeRepository(seed: {
        HomeList.watched: [...films]
      }),
      gateway: FakePointsGateway(),
    )..add(const HomeStarted());
    addTearDown(bloc.close);
    String? shared;
    await tester.pumpWidget(_app(
      bloc,
      EditFilmListScreen(
        list: HomeList.watched,
        title: _en.homeWatchedTitle,
        share: (text) async => shared = text,
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('edit-list-menu')));
    await tester.pumpAndSettle();
    // Random is a Watchlist feature.
    expect(find.byKey(const Key('edit-list-random')), findsNothing);
    await tester.tap(find.text(_en.homeListShare));
    await tester.pumpAndSettle();

    expect(
      shared,
      '${_en.homeListShareText(_en.homeWatchedTitle)}\n1. Film 1\n2. Film 2',
    );
  });

  testWidgets(
      'Watchlist edit shows the grid, and Pick at random opens the '
      'reel of films', (tester) async {
    final films = [
      for (var i = 1; i <= 3; i++) Film(imdbId: 'tt$i', title: 'Film $i'),
    ];
    final bloc = HomeBloc(
      repository: FakeHomeRepository(seed: {
        HomeList.watchlist: [...films]
      }),
      gateway: FakePointsGateway(),
    )..add(const HomeStarted());
    addTearDown(bloc.close);
    await tester.pumpWidget(_app(
      bloc,
      EditFilmListScreen(
        list: HomeList.watchlist,
        title: _en.homeWatchlistTitle,
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('edit-list-remove-tt1')), findsOneWidget);
    expect(find.byKey(const Key('lens-field')), findsNothing);

    await tester.tap(find.byKey(const Key('edit-list-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_en.homeListRandom));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(RandomPickScreen), findsOneWidget);
    expect(find.byKey(const Key('random-wall')), findsOneWidget);
    // The wall never settles, so there is nothing to wait for.
  });

  testWidgets('covers in Collections have no remove button', (tester) async {
    await _pumpTab(tester, _bloc(), top5: [_dune], watched: [_dune]);
    expect(find.byTooltip(_en.homeRemoveFilm('Dune')), findsNothing);
  });
}

const _dune = Film(imdbId: 'tt0', title: 'Dune');

List<Film> _films(int count) => [
      for (var i = 1; i <= count; i++) Film(imdbId: 'tt$i', title: 'Film $i'),
    ];

HomeBloc _bloc() {
  final bloc = HomeBloc(
    repository: FakeHomeRepository(),
    gateway: FakePointsGateway(),
  )..add(const HomeStarted());
  addTearDown(bloc.close);
  return bloc;
}

Widget _app(HomeBloc bloc, Widget child, {Locale? locale}) => MaterialApp(
      locale: locale,
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider.value(value: bloc, child: child),
    );

Future<void> _tap(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

Future<void> _pumpTab(
  WidgetTester tester,
  HomeBloc bloc, {
  Size size = const Size(800, 1400),
  Locale? locale,
  List<Film> top5 = const [],
  List<Film> watched = const [],
  List<Film> watchlist = const [],
  MovieListRepository? lists,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(
    bloc,
    locale: locale,
    Scaffold(
      body: SingleChildScrollView(
        child: FilmsTab(
          movieLists: lists ?? FakeMovieListRepository(),
          state: HomeLoaded(sections: {
            HomeList.top5: SectionContent(top5),
            HomeList.watched: SectionContent(watched),
            HomeList.watchlist: SectionContent(watchlist),
          }),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}
