import 'dart:ui' show PointerDeviceKind;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/calm_poster.dart';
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
  testWidgets('shows the covers, title, owner and actions', (tester) async {
    await _pump(tester, _list(), repo: _Repo());

    final card = find.byType(MovieListCard);
    expect(tester.getSize(card).width, movieListCardWidth);
    expect(find.text("DiCaprio's Best"), findsOneWidget);
    final metadata = find.text(
      '${_en.listBy('@cinephile')} · ${_en.listFilmCount(3)}',
    );
    expect(metadata, findsOneWidget);

    final collage = tester.getRect(find.byType(PosterRow));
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

  testWidgets('shows every cover whole, the first in front', (tester) async {
    await _pump(
      tester,
      _list(filmCount: 10, posters: List.filled(5, '')),
      repo: _Repo(),
    );

    for (var i = 0; i < 5; i++) {
      expect(find.byKey(ValueKey('movie-list-poster-$i')), findsOneWidget);
    }
    // No cover hides behind a number: the count is in words below.
    expect(find.text('+6'), findsNothing);
    final covers = [
      for (var i = 0; i < 5; i++)
        tester.getRect(find.byKey(ValueKey('movie-list-poster-$i'))),
    ];
    for (final cover in covers) {
      expect(cover.height / cover.width, closeTo(1.5, .01));
    }
    expect(covers[1].left, lessThan(covers[0].right));
    expect(covers[4].right,
        closeTo(tester.getRect(find.byType(PosterRow)).right, .5));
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
    // On the card and in the message.
    expect(find.byIcon(BootstrapIcons.bookmark_fill), findsNWidgets(2));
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

    await tester.tap(find.byType(PosterRow));
    await tester.tap(find.byKey(const Key('movie-list-comments-5')));
    expect(opened, 2);
  });

  testWidgets('the cover under the mouse comes to the front', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: SizedBox(
          width: 300,
          child: PosterRow(posters: List.filled(4, '')),
        ),
      ),
    ));
    List<Key?> order() => tester
        .widget<Stack>(find
            .descendant(
                of: find.byType(PosterRow), matching: find.byType(Stack))
            .first)
        .children
        .map((child) => child.key)
        .toList();
    expect(order().last, const ValueKey('movie-list-poster-0'));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester
        .getRect(find.byKey(const ValueKey('movie-list-poster-2')))
        .center);
    await tester.pump();
    expect(order().last, const ValueKey('movie-list-poster-2'));
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(order().last, const ValueKey('movie-list-poster-0'));
  });

  testWidgets('the row has a shade at its end when the list goes on',
      (tester) async {
    for (final direction in TextDirection.values) {
      for (final (total, goesOn) in [(13, true), (4, false), (0, false)]) {
        await tester.pumpWidget(MaterialApp(
          home: Directionality(
            textDirection: direction,
            child: Center(
              child: SizedBox(
                width: 340,
                child: PosterRow(posters: List.filled(4, ''), total: total),
              ),
            ),
          ),
        ));
        // Only the shade: no number.
        expect(find.textContaining('+'), findsNothing);
        final shade = find.descendant(
            of: find.byType(CoverShade), matching: find.byType(DecoratedBox));
        expect(shade, goesOn ? findsOneWidget : findsNothing);
        if (!goesOn) continue;
        final row = tester.getRect(find.byType(PosterRow));
        final end = tester.getRect(shade);
        expect(
          direction == TextDirection.ltr
              ? row.right - end.right
              : end.left - row.left,
          closeTo(0, 3),
        );
      }
    }
  });
}
