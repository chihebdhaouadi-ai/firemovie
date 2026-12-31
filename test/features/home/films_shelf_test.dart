import 'package:film_wise_mobile/core/session.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/find/views/film_detail_screen.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/films_shelf.dart';
import 'package:film_wise_mobile/features/popular/data/popular_film.dart';
import 'package:film_wise_mobile/features/popular/data/popular_repository.dart';
import 'package:film_wise_mobile/features/upcoming/data/upcoming_film.dart';
import 'package:film_wise_mobile/features/upcoming/data/upcoming_repository.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

class _Popular implements PopularRepository {
  _Popular({this.week = const [], this.friends});

  final List<PopularFilm> week;

  /// Null fails, as a server without the list does.
  final List<PopularFilm>? friends;
  int friendsAsked = 0;

  @override
  Future<List<PopularFilm>> fetchThisWeek() async => week;

  @override
  Future<List<PopularFilm>> fetchWithFriends() async {
    friendsAsked++;
    return friends ?? (throw Exception('404'));
  }
}

class _Upcoming implements UpcomingRepository {
  _Upcoming([this.films = const []]);

  final List<UpcomingFilm> films;

  @override
  Future<List<UpcomingFilm>> fetchUpcoming() async => films;
}

const _heat = PopularFilm(filmId: 'tt1', title: 'Heat', year: 1995, adds: 3);
const _alien = PopularFilm(filmId: 'tt2', title: 'Alien', friends: 2);

UpcomingFilm _coming(String title, {String? filmId}) => UpcomingFilm(
      id: title.length,
      title: title,
      posterUrl: '',
      releaseDate: DateTime(2027, 6, 30),
      description: '',
      filmId: filmId,
    );

Future<void> _pump(
  WidgetTester tester,
  _Popular popular, {
  List<UpcomingFilm> upcoming = const [],
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: Scaffold(
      body: ListView(children: [
        FilmsShelf(popular: popular, upcoming: _Upcoming(upcoming)),
      ]),
    ),
  ));
  await tester.pump();
  await tester.pump();
}

Finder _tab(FilmsShelfTab tab) =>
    find.byKey(ValueKey('films-shelf-${tab.name}'));

/// A tab can stand off the end of a phone's row.
Future<void> _open(WidgetTester tester, FilmsShelfTab tab) async {
  await tester.ensureVisible(_tab(tab));
  await tester.pump();
  await tester.tap(_tab(tab));
}

void main() {
  setUp(() => Session.token = 'token');
  tearDown(() => Session.token = '');

  testWidgets('three words switch between the lists', (tester) async {
    await _pump(
      tester,
      _Popular(week: [_heat], friends: [_alien]),
      upcoming: [_coming('Shrek 5', filmId: 'tt3')],
    );
    expect(find.text('Heat'), findsOneWidget);
    expect(find.text('1995'), findsOneWidget);

    await _open(tester, FilmsShelfTab.friends);
    await tester.pump();
    expect(find.text('Heat'), findsNothing);
    expect(find.text('Alien'), findsOneWidget);
    expect(find.text(_en.shelfFriendCount(2)), findsOneWidget);

    await _open(tester, FilmsShelfTab.soon);
    await tester.pump();
    expect(find.text('Shrek 5'), findsOneWidget);
    expect(find.text('Jun 30, 2027'), findsOneWidget);
  });

  testWidgets('a film that is not out yet opens its page', (tester) async {
    await _pump(tester, _Popular(),
        upcoming: [_coming('Shrek 5', filmId: 'tt3')]);
    await tester.tap(find.byKey(const ValueKey('films-shelf-tt3')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      tester.widget<FilmDetailScreen>(find.byType(FilmDetailScreen)).movie.id,
      'tt3',
    );
  });

  testWidgets('lists that fail or are empty take their word with them',
      (tester) async {
    await _pump(tester, _Popular(week: [_heat]));
    expect(_tab(FilmsShelfTab.popular), findsOneWidget);
    expect(_tab(FilmsShelfTab.friends), findsNothing);
    expect(_tab(FilmsShelfTab.soon), findsNothing);
  });

  testWidgets('without any film there is no shelf', (tester) async {
    await _pump(tester, _Popular());
    expect(find.byKey(const ValueKey('films-shelf')), findsNothing);
  });

  testWidgets('without friends it offers to find some', (tester) async {
    await _pump(tester, _Popular(week: [_heat], friends: []));
    await _open(tester, FilmsShelfTab.friends);
    await tester.pump();
    expect(find.text(_en.shelfFriendsEmpty), findsOneWidget);
    expect(
        find.byKey(const ValueKey('films-shelf-find-friends')), findsOneWidget);
  });

  testWidgets('guests are not asked about friends', (tester) async {
    Session.token = '';
    final popular = _Popular(week: [_heat], friends: [_alien]);
    await _pump(tester, popular);
    expect(popular.friendsAsked, 0);
    expect(_tab(FilmsShelfTab.friends), findsNothing);
  });

  testWidgets('says what the row covers, only when it is so', (tester) async {
    UpcomingFilm due(String title, int days) => UpcomingFilm(
          id: days,
          title: title,
          posterUrl: '',
          releaseDate: DateTime.now().add(Duration(days: days)),
          description: '',
          filmId: 'tt$days',
        );
    final span = find.descendant(
        of: find.byKey(const ValueKey('films-shelf-span')),
        matching: find.byType(Text));
    await _pump(tester, _Popular(week: [_heat], friends: [_alien]),
        upcoming: [due('Soon', 9), due('Later', 90)]);
    expect(tester.widget<Text>(span).data, _en.shelfThisWeek);
    await _open(tester, FilmsShelfTab.friends);
    await tester.pump();
    expect(tester.widget<Text>(span).data, _en.shelfThisWeek);
    await _open(tester, FilmsShelfTab.soon);
    await tester.pump();
    expect(tester.widget<Text>(span).data, _en.shelfThisMonth);
    expect(find.text('Soon'), findsOneWidget);
    expect(find.text('Later'), findsNothing);

    // A quiet week and a month without films show more, and do not say so.
    await tester.pumpWidget(const SizedBox());
    await _pump(
        tester,
        _Popular(week: [
          _heat
        ], friends: const [
          PopularFilm(
              filmId: 'tt2', title: 'Alien', friends: 2, thisWeek: false)
        ]),
        upcoming: [due('Later', 90)]);
    await _open(tester, FilmsShelfTab.friends);
    await tester.pump();
    expect(span, findsNothing);
    await _open(tester, FilmsShelfTab.soon);
    await tester.pump();
    expect(find.text('Later'), findsOneWidget);
    expect(span, findsNothing);
  });

  testWidgets('an arrow says the row goes on, and moves it', (tester) async {
    final next = find.byKey(const ValueKey('films-shelf-next'));
    final back = find.byKey(const ValueKey('films-shelf-back'));
    final many = [
      for (var i = 0; i < 11; i++)
        PopularFilm(filmId: 'tt$i', title: 'Film $i'),
    ];
    await _pump(tester, _Popular(week: many), size: const Size(1100, 800));
    await tester.pumpAndSettle();
    expect(next, findsOneWidget);
    expect(back, findsNothing);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(back, findsOneWidget);
    expect(next, findsNothing);
    // A row that fits has none.
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, _Popular(week: [_heat]), size: const Size(1100, 800));
    await tester.pumpAndSettle();
    expect(next, findsNothing);
  });

  testWidgets('large text fits on small phones', (tester) async {
    final popular = _Popular(week: [_heat], friends: [_alien]);
    await _pump(tester, popular, size: const Size(320, 568), textScale: 2);
    expect(tester.takeException(), isNull);
  });
}
