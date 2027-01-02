import 'package:film_wise_mobile/core/widgets/brand.dart';
import 'package:film_wise_mobile/features/find/views/widgets/film/film_facts.dart';
import 'package:film_wise_mobile/core/session.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/find/data/find_repository.dart';
import 'package:film_wise_mobile/features/find/data/in_memory_lists_repository.dart';
import 'package:film_wise_mobile/features/find/data/movie.dart';
import 'package:film_wise_mobile/features/find/data/recent_searches_store.dart';
import 'package:film_wise_mobile/features/find/views/find_film_screen.dart';
import 'package:film_wise_mobile/features/find/views/widgets/empty_error_views.dart';
import 'package:film_wise_mobile/features/find/views/widgets/result_tile.dart';
import 'package:film_wise_mobile/features/profile/views/profile_screen.dart';
import 'package:film_wise_mobile/features/social/data/social_models.dart';
import 'package:film_wise_mobile/features/social/data/social_repository.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

class _Films extends FindRepository {
  _Films({this.perPage = 0, this.pages = 1});

  final int perPage;
  final int pages;
  bool failMore = false;
  final asked = <int>[];

  @override
  Future<MovieSearchPage> search(String query, {int page = 1}) async {
    asked.add(page);
    if (page > 1 && failMore) throw const NetworkFailure('down');
    return MovieSearchPage(
      page: page,
      totalPages: pages,
      totalResults: perPage * pages,
      results: [
        for (var i = 0; i < perPage; i++)
          Movie(id: 'tt$page$i', title: 'Film $page-$i', year: 2000),
      ],
    );
  }
}

class _People extends SocialRepository {
  _People([this.names = const []]);

  final List<String> names;
  bool fail = false;
  final asked = <String>[];

  @override
  Future<List<SocialUser>> searchUsers(String query) async {
    asked.add(query);
    if (fail) throw Exception('offline');
    return [
      for (final (i, name) in names.indexed) SocialUser(id: i, username: name),
    ];
  }
}

class _NoRecent extends RecentSearchesStore {
  @override
  Future<List<String>> load() async => const [];
  @override
  Future<List<String>> add(String term) async => const [];
}

Future<void> _pump(
  WidgetTester tester,
  _Films films,
  _People people, {
  Size size = const Size(1280, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    key: UniqueKey(),
    theme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: FindFilmScreen(
      repository: films,
      listsRepository: InMemoryListsRepository(),
      recentStore: _NoRecent(),
      social: people,
    ),
  ));
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => Session.token = 'token');
  tearDown(() => Session.token = '');

  testWidgets('one search shows people first, then films', (tester) async {
    final people = _People(['ana', 'anais', 'anabel', 'anatole']);
    await _pump(tester, _Films(perPage: 2), people);
    await _type(tester, 'ana');
    expect(people.asked, ['ana']);
    expect(find.text('anabel'), findsOneWidget);
    // Three at first; the rest are a click away.
    expect(find.text('anatole'), findsNothing);
    expect(
      tester.getTopLeft(find.text('anabel')).dy,
      lessThan(tester.getTopLeft(find.byType(ResultTile).first).dy),
    );
    await tester.tap(find.byKey(const ValueKey('search-all-people')));
    await tester.pumpAndSettle();
    expect(find.text('anatole'), findsOneWidget);
    expect(find.byType(ResultTile), findsNothing);

    await tester.tap(find.byKey(const ValueKey('search-tab-films')));
    await tester.pumpAndSettle();
    expect(find.text('ana'), findsOneWidget); // what was typed
    expect(find.text('anabel'), findsNothing);
    expect(find.byType(ResultTile), findsNWidgets(2));
  });

  testWidgets('a person opens their profile', (tester) async {
    await _pump(tester, _Films(), _People(['ana']));
    await _type(tester, 'an');
    await tester.tap(find.byKey(const ValueKey('search-person-0')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.widget<ProfileScreen>(find.byType(ProfileScreen)).userId, 0);
  });

  testWidgets('people without films, films without people, neither',
      (tester) async {
    await _pump(tester, _Films(), _People(['zoe']));
    await _type(tester, 'zoe');
    expect(find.text(_en.searchNoFilms('zoe')), findsOneWidget);
    expect(find.byType(EmptyResults), findsNothing);

    await _pump(tester, _Films(), _People());
    await _type(tester, 'qqqq');
    expect(find.byType(EmptyResults), findsOneWidget);
    expect(find.text(_en.searchTabPeople), findsOneWidget); // only the tab
  });

  testWidgets('a failed people search says so and can be repeated',
      (tester) async {
    final people = _People(['ana'])..fail = true;
    await _pump(tester, _Films(perPage: 1), people);
    await _type(tester, 'ana');
    expect(find.text(_en.searchPeopleFailed), findsOneWidget);
    expect(find.byType(ResultTile), findsOneWidget);
    people.fail = false;
    await tester.tap(find.byKey(const ValueKey('search-people-retry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('search-person-0')), findsOneWidget);
  });

  testWidgets('more films load near the end; a failed try waits for a click',
      (tester) async {
    final films = _Films(perPage: 10, pages: 3)..failMore = true;
    await _pump(tester, films, _People());
    await _type(tester, 'film');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(films.asked, [1, 2]);
    films.failMore = false;
    await tester.tap(find.text(_en.findLoadMore));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -4000));
    await tester.pumpAndSettle();
    expect(films.asked, [1, 2, 2, 3]);
  });

  testWidgets('guests search films only', (tester) async {
    Session.token = '';
    final people = _People(['ana']);
    await _pump(tester, _Films(perPage: 1), people);
    await _type(tester, 'ana');
    expect(people.asked, isEmpty);
    expect(find.byKey(const ValueKey('search-tab-people')), findsNothing);
    expect(find.byType(ResultTile), findsOneWidget);
  });

  testWidgets('phones find people too', (tester) async {
    final people = _People(['ana']);
    await _pump(tester, _Films(perPage: 1), people, size: const Size(390, 844));
    await _type(tester, 'ana');
    expect(people.asked, ['ana']);
    expect(find.byKey(const ValueKey('search-tab-people')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'the glass look: results on cards, and the bee when nobody is '
      'found',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS), (tester) async {
    final people = _People(['ana', 'anais']);
    await _pump(tester, _Films(perPage: 2), people);
    await _type(tester, 'ana');
    final film = find.byType(ResultTile).first;
    expect(find.ancestor(of: film, matching: find.byType(DecoratedSliver)),
        findsOneWidget);
    expect(
        find.ancestor(
            of: find.text('anais'), matching: find.byType(CardGround)),
        findsOneWidget);
    // Both cards have the edges of the search above them.
    final card = tester.getRect(find.byType(CardGround));
    expect(tester.getRect(film).left, greaterThan(card.left));
    expect(tester.getRect(film).right, lessThan(card.right));

    final nobody = _People();
    await _pump(tester, _Films(perPage: 2), nobody);
    await _type(tester, 'ana');
    await tester.tap(find.byKey(const ValueKey('search-tab-people')));
    await tester.pumpAndSettle();
    expect(find.byType(FindMessageView), findsOneWidget);
    expect(find.byType(BrandLogo), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
