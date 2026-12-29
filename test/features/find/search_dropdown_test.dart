import 'package:film_wise_mobile/core/session.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/browse/data/browse_repository.dart';
import 'package:film_wise_mobile/features/browse/domain/browse_option.dart';
import 'package:film_wise_mobile/features/browse/views/browse_films_screen.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/topic_person.dart';
import 'package:film_wise_mobile/features/find/data/find_repository.dart';
import 'package:film_wise_mobile/features/find/data/movie.dart';
import 'package:film_wise_mobile/features/find/data/recent_searches_store.dart';
import 'package:film_wise_mobile/features/find/data/suggestion.dart';
import 'package:film_wise_mobile/features/find/views/widgets/search_dropdown.dart';
import 'package:film_wise_mobile/features/person/views/person_screen.dart';
import 'package:film_wise_mobile/features/profile/views/profile_screen.dart';
import 'package:film_wise_mobile/features/social/data/social_models.dart';
import 'package:film_wise_mobile/features/social/data/social_repository.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

class _Finder extends FindRepository {
  final asked = <String>[];
  bool fail = false;

  @override
  Future<List<Suggestion>> suggest(
    String query, {
    SuggestionKind? kind,
  }) async {
    asked.add('$query ${kind?.name ?? 'all'}');
    if (fail) throw Exception('offline');
    const all = <Suggestion>[
      PersonSuggestion(TopicPerson(id: 'nm1', name: 'Tom Hanks', job: 'Actor')),
      FilmSuggestion(Movie(id: 'tt1', title: 'Tombstone', year: 1993)),
    ];
    return [
      for (final row in all)
        if (row.name.toLowerCase().contains(query) &&
            switch (kind) {
              SuggestionKind.film => row is FilmSuggestion,
              SuggestionKind.person => row is PersonSuggestion,
              null => true,
            })
          row,
    ];
  }
}

class _Members extends SocialRepository {
  final asked = <String>[];

  @override
  Future<List<SocialUser>> searchUsers(String query) async {
    asked.add(query);
    return [
      for (final (id, name) in ['tomas', 'tommy', 'tomoko', 'tomi'].indexed)
        if (name.contains(query)) SocialUser(id: id, username: name),
    ];
  }
}

class _Browse implements BrowseRepository {
  bool fail = false;

  @override
  Future<List<BrowseGenre>> fetchGenres() async => fail
      ? throw Exception('offline')
      : const [BrowseGenre(id: 4, name: 'Comedy')];

  @override
  Future<MovieSearchPage> fetchFilms({
    int page = 1,
    int? year,
    int? serviceId,
    int? genreId,
    String? language,
    String? country,
  }) async =>
      const MovieSearchPage(
          page: 1, totalPages: 1, totalResults: 0, results: []);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Recent extends RecentSearchesStore {
  _Recent(this.words);
  List<String> words;

  @override
  Future<List<String>> load() async => words;
  @override
  Future<List<String>> add(String term) async => words = [term, ...words];
  @override
  Future<List<String>> clear() async => words = const [];
}

Finder _key(String key) => find.byKey(ValueKey(key));
final _panel = _key('search-panel');

void main() {
  late _Finder finder;
  late _Members members;
  late _Browse browse;
  late _Recent recent;
  late List<String> seeAll;
  late FocusNode focus;

  setUp(() {
    Session.token = 'token';
    finder = _Finder();
    members = _Members();
    browse = _Browse();
    recent = _Recent(const []);
    seeAll = [];
    focus = FocusNode();
  });
  tearDown(() => Session.token = '');

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> pump(
    WidgetTester tester, {
    double width = 1280,
    double height = 900,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final page = GlobalKey();
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        key: page,
        body: Column(
          children: [
            Center(
              child: SizedBox(
                width: 480,
                child: SearchDropdown(
                  focusNode: focus,
                  pageContext: () => page.currentContext!,
                  onSeeAll: seeAll.add,
                  finder: finder,
                  social: members,
                  browse: browse,
                  recent: recent,
                ),
              ),
            ),
            const Expanded(child: Center(child: Text('the page'))),
          ],
        ),
      ),
    ));
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.tap(_key(key));
    await settle(tester);
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(_key('calm-search'), text);
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);
  }

  testWidgets('a click opens ways to browse; a click outside closes them',
      (tester) async {
    recent.words = ['Heat'];
    await pump(tester);
    expect(_panel, findsNothing);
    expect(find.text('/'), findsOneWidget);
    await tap(tester, 'calm-search');
    expect(find.text('/'), findsNothing);
    expect(_panel, findsOneWidget);
    // The panel hangs under the field, over the page.
    expect(tester.getTopLeft(_panel).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(_key('calm-search')).dy));
    for (final name in [
      'popular',
      'year',
      'genre',
      'streaming',
      'country',
      'language',
    ]) {
      expect(_key('search-browse-$name'), findsOneWidget, reason: name);
    }
    expect(_key('search-recent-Heat'), findsOneWidget);
    await tester.tapAt(const Offset(20, 880));
    await settle(tester);
    expect(_panel, findsNothing);
    expect(focus.hasFocus, isFalse);
  });

  testWidgets('a category opens inside the panel, then its films',
      (tester) async {
    await pump(tester);
    await tap(tester, 'calm-search');
    await tap(tester, 'search-browse-genre');
    expect(_key('search-choice-Comedy'), findsOneWidget);
    expect(_key('search-browse-year'), findsNothing);
    await tap(tester, 'search-category-back');
    expect(_key('search-browse-year'), findsOneWidget);
    await tap(tester, 'search-browse-genre');
    await tap(tester, 'search-choice-Comedy');
    expect(_panel, findsNothing);
    expect(
        tester
            .widget<BrowseFilmsScreen>(find.byType(BrowseFilmsScreen))
            .genreId,
        4);
  });

  testWidgets('a category that fails can be tried again', (tester) async {
    browse.fail = true;
    await pump(tester);
    await tap(tester, 'calm-search');
    await tap(tester, 'search-browse-genre');
    browse.fail = false;
    await tap(tester, 'search-category-retry');
    expect(_key('search-choice-Comedy'), findsOneWidget);
  });

  testWidgets('typing suggests films, crew and members together',
      (tester) async {
    await pump(tester);
    await type(tester, 'tom');
    expect(finder.asked, ['tom all']);
    expect(members.asked, ['tom']);
    expect(_key('subject-nm1'), findsOneWidget);
    expect(_key('subject-tt1'), findsOneWidget);
    // Three members at first; the Members filter has them all.
    expect(_key('search-member-2'), findsOneWidget);
    expect(_key('search-member-3'), findsNothing);
    await tap(tester, 'search-scope-members');
    expect(_key('search-member-3'), findsOneWidget);
    expect(_key('subject-tt1'), findsNothing);
    await tap(tester, 'search-scope-films');
    expect(finder.asked.last, 'tom film');
    expect(_key('subject-nm1'), findsNothing);
    expect(_key('subject-tt1'), findsOneWidget);
  });

  testWidgets('arrows and Enter open a result, which is remembered',
      (tester) async {
    await pump(tester);
    await type(tester, 'tom');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(
        tester.widget<PersonScreen>(find.byType(PersonScreen)).personId, 'nm1');
    expect(_panel, findsNothing);
    expect(recent.words, ['Tom Hanks']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a member opens their profile; "See all" keeps the words',
      (tester) async {
    await pump(tester);
    await type(tester, 'tom');
    // Up from the first row goes round to the last.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(seeAll, ['tom']);
    await type(tester, 'tomi');
    await tap(tester, 'search-member-3');
    expect(tester.widget<ProfileScreen>(find.byType(ProfileScreen)).userId, 3);
  });

  testWidgets('a short window keeps the marked row and "See all" in sight',
      (tester) async {
    await pump(tester, height: 320);
    await type(tester, 'tom');
    final panel = tester.getRect(_panel);
    Rect row(String key) => tester.getRect(_key(key));
    expect(panel.bottom, lessThanOrEqualTo(320));
    expect(row('search-see-all').bottom, lessThanOrEqualTo(panel.bottom));
    // Tom Hanks, Tombstone, then three members.
    for (var i = 0; i < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    }
    await settle(tester);
    expect(row('search-member-2').bottom,
        lessThanOrEqualTo(row('search-see-all').top));
  });

  testWidgets('Escape steps back, then empties, then closes', (tester) async {
    await pump(tester);
    await tap(tester, 'calm-search');
    await tap(tester, 'search-browse-genre');
    Future<void> escape() async {
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(tester);
    }

    await escape();
    expect(_key('search-browse-year'), findsOneWidget);
    await type(tester, 'tom');
    await escape();
    expect(_key('search-browse-year'), findsOneWidget);
    await escape();
    expect(_panel, findsNothing);
  });

  testWidgets('says when nothing is found or the search fails', (tester) async {
    await pump(tester);
    await type(tester, 'zzz');
    expect(find.text(_en.composerNothingFound('zzz')), findsOneWidget);
    finder.fail = true;
    await type(tester, 'yyy');
    expect(find.text(_en.topicSearchFailed), findsOneWidget);
  });

  testWidgets('recent words can be used again or cleared', (tester) async {
    recent.words = ['tom'];
    await pump(tester);
    await tap(tester, 'calm-search');
    await tap(tester, 'search-recent-tom');
    expect(_key('subject-tt1'), findsOneWidget);
    await tap(tester, 'search-clear');
    await tap(tester, 'search-heading-action');
    expect(_key('search-recent-tom'), findsNothing);
    expect(_panel, findsOneWidget);
  });

  testWidgets('guests search films and crew only', (tester) async {
    Session.token = '';
    await pump(tester, width: 860);
    await type(tester, 'tom');
    expect(members.asked, isEmpty);
    expect(_key('search-scope-members'), findsNothing);
    expect(_key('subject-tt1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
