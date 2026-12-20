import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list_repository.dart';
import 'package:film_wise_mobile/features/movie_lists/presentation/widgets/movie_list_card.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

const _ana = ListPerson(id: 2, username: 'cinephile');

MovieList _list({
  bool mine = false,
  bool liked = false,
  bool saved = false,
  int filmCount = 3,
  List<String> posters = const [],
}) =>
    MovieList(
      id: 5,
      name: "DiCaprio's Best",
      owner: _ana,
      isMine: mine,
      filmCount: filmCount,
      posters: posters,
      likes: liked ? 2 : 1,
      liked: liked,
      comments: 4,
      saved: saved,
      saves: saved ? 8 : 7,
    );

/// Records hearts and saves; can be told to refuse them.
class _Repo implements MovieListRepository {
  final likes = <bool>[];
  final saves = <bool>[];
  bool fail = false;

  @override
  Future<MovieList> setLike(int id, {required bool active}) async {
    if (fail) throw Exception('refused');
    likes.add(active);
    return _list(liked: active);
  }

  @override
  Future<MovieList> setSaved(int id, {required bool active}) async {
    if (fail) throw Exception('refused');
    saves.add(active);
    return _list(saved: active);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Future<void> _pump(
  WidgetTester tester,
  MovieList list, {
  _Repo? repo,
  VoidCallback? onTap,
}) async {
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Center(
        child: MovieListCard(
          list: list,
          repository: repo,
          onTap: onTap ?? () {},
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows a poster collage, title, owner and actions',
      (tester) async {
    await _pump(tester, _list(), repo: _Repo());

    final card = find.byType(MovieListCard);
    expect(tester.getSize(card).width, movieListCardWidth);
    expect(find.text("DiCaprio's Best"), findsOneWidget);
    final metadata = find.text(
      '${_en.listBy('@cinephile')} · ${_en.listFilmCount(3)}',
    );
    expect(metadata, findsOneWidget);

    final collage = tester.getRect(find.byType(MovieListPosterGrid));
    final title = tester.getRect(find.text("DiCaprio's Best"));
    final heart = tester.getRect(find.byKey(const Key('movie-list-heart-5')));
    expect(title.top, greaterThan(collage.bottom));
    expect(tester.getTopLeft(metadata).dy, greaterThan(title.top));
    expect(heart.top, greaterThan(title.top));

    expect(find.text('1'), findsOneWidget); // hearts
    expect(find.text('4'), findsOneWidget); // comments
    expect(find.text('7'), findsOneWidget); // saves

    // Save floats over the top-right of the collage.
    final save = tester.getRect(find.byKey(const Key('movie-list-save-5')));
    expect(save.right, lessThan(collage.right));
    expect(save.top, greaterThanOrEqualTo(collage.top));
  });

  testWidgets('shows five covers and the remaining film count', (tester) async {
    await _pump(
      tester,
      _list(filmCount: 10, posters: List.filled(5, '')),
      repo: _Repo(),
    );

    for (var i = 0; i < 5; i++) {
      expect(find.byKey(ValueKey('movie-list-poster-$i')), findsOneWidget);
    }
    expect(find.text('+6'), findsOneWidget);
  });

  testWidgets('the heart fills and saves through the repository',
      (tester) async {
    final repo = _Repo();
    await _pump(tester, _list(), repo: repo);

    await tester.tap(find.byKey(const Key('movie-list-heart-5')));
    await tester.pumpAndSettle();

    expect(repo.likes, [true]);
    expect(find.byIcon(BootstrapIcons.heart_fill), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('a refused heart goes back and says so', (tester) async {
    final repo = _Repo()..fail = true;
    await _pump(tester, _list(), repo: repo);

    await tester.tap(find.byKey(const Key('movie-list-heart-5')));
    await tester.pumpAndSettle();

    expect(find.byIcon(BootstrapIcons.heart), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text(_en.reviewVoteFailed), findsOneWidget);
  });

  testWidgets('save bookmarks the list', (tester) async {
    final repo = _Repo();
    await _pump(tester, _list(), repo: repo);

    await tester.tap(find.byKey(const Key('movie-list-save-5')));
    await tester.pumpAndSettle();

    expect(repo.saves, [true]);
    expect(find.byIcon(BootstrapIcons.bookmark_fill), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text(_en.listSavedToast), findsOneWidget);
  });

  testWidgets('owners see how many saved their list but cannot save it',
      (tester) async {
    final repo = _Repo();
    await _pump(tester, _list(mine: true), repo: repo);

    expect(find.text('7'), findsOneWidget);
    expect(find.byTooltip(_en.listSaveCount(7)), findsOneWidget);
    await tester.tap(find.byKey(const Key('movie-list-save-5')));
    await tester.pumpAndSettle();
    expect(repo.saves, isEmpty);
  });

  testWidgets('tapping the posters or comments opens the list', (tester) async {
    var opened = 0;
    await _pump(tester, _list(), repo: _Repo(), onTap: () => opened++);

    await tester.tap(find.byType(MovieListPosterGrid));
    await tester.tap(find.byKey(const Key('movie-list-comments-5')));
    expect(opened, 2);
  });
}
