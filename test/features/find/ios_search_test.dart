import 'package:film_wise_mobile/core/session.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/topic_person.dart';
import 'package:film_wise_mobile/features/find/data/find_repository.dart';
import 'package:film_wise_mobile/features/find/data/in_memory_lists_repository.dart';
import 'package:film_wise_mobile/features/find/data/movie.dart';
import 'package:film_wise_mobile/features/find/data/recent_searches_store.dart';
import 'package:film_wise_mobile/features/find/data/suggestion.dart';
import 'package:film_wise_mobile/features/find/views/film_detail_screen.dart';
import 'package:film_wise_mobile/features/find/views/find_film_screen.dart';
import 'package:film_wise_mobile/features/find/views/find_route_args.dart';
import 'package:film_wise_mobile/features/find/views/widgets/result_tile.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/subject_search.dart';
import 'package:film_wise_mobile/features/profile/views/profile_screen.dart';
import 'package:film_wise_mobile/features/social/data/social_models.dart';
import 'package:film_wise_mobile/features/social/data/social_repository.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));
final _ios = TargetPlatformVariant.only(TargetPlatform.iOS);

/// Films and people for suggestions, films alone for the full list.
class _Finder extends FindRepository {
  final suggested = <String>[];
  final searched = <String>[];
  bool fail = false;

  @override
  Future<List<Suggestion>> suggest(String query, {SuggestionKind? kind}) async {
    suggested.add('$query ${kind?.name ?? 'all'}');
    if (fail) throw Exception('offline');
    const all = <Suggestion>[
      PersonSuggestion(TopicPerson(id: 'nm1', name: 'Tom Hanks', job: 'Actor')),
      FilmSuggestion(Movie(id: 'tt1', title: 'Tombstone', year: 1993)),
    ];
    return [
      for (final row in all)
        if (row.name.toLowerCase().contains(query) &&
            (kind != SuggestionKind.person || row is PersonSuggestion))
          row,
    ];
  }

  @override
  Future<MovieSearchPage> search(String query, {int page = 1}) async {
    searched.add(query);
    return MovieSearchPage(
      page: 1,
      totalPages: 1,
      totalResults: 1,
      results: [Movie(id: 'tt9', title: 'All about $query', year: 2000)],
    );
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

class _Recent extends RecentSearchesStore {
  _Recent([this.kept = const []]);

  List<String> kept;

  @override
  Future<List<String>> load() async => kept;
  @override
  Future<List<String>> add(String term) async =>
      kept = [term, ...kept.where((other) => other != term)];
  @override
  Future<List<String>> clear() async => kept = const [];
}

void main() {
  late _Finder finder;
  late _Members members;
  late _Recent recent;

  setUp(() {
    Session.token = 'token';
    finder = _Finder();
    members = _Members();
    recent = _Recent();
  });
  tearDown(() => Session.token = '');

  Finder tab(String name) => find.byKey(ValueKey('search-tab-$name'));

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
    double text = 1,
    AddTarget? target,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      key: UniqueKey(),
      theme: AppTheme.dark(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(text)),
        child: child!,
      ),
      onGenerateRoute: (_) => MaterialPageRoute<void>(
        settings: RouteSettings(arguments: FindFilmRouteArgs(target: target)),
        builder: (_) => FindFilmScreen(
          repository: finder,
          listsRepository: InMemoryListsRepository(),
          recentStore: recent,
          social: members,
        ),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> type(WidgetTester tester, String words) async {
    await tester.enterText(find.byKey(const ValueKey('search-field')), words);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> choose(WidgetTester tester, String name) async {
    await tester.ensureVisible(tab(name));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(tab(name));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 20));
  }

  testWidgets('the tabs are there before a word is typed', variant: _ios,
      (tester) async {
    await pump(tester);
    for (final name in ['all', 'films', 'crew', 'people']) {
      expect(tab(name), findsOneWidget);
    }
    expect(find.text(_en.searchTabCrew), findsOneWidget);
    expect(find.text(_en.searchTabMembers), findsOneWidget);
    expect(find.text(_en.browseSectionDiscover), findsOneWidget);
    await close(tester);
  });

  testWidgets('All suggests films, crew and three members at once',
      variant: _ios, (tester) async {
    await pump(tester);
    await type(tester, 'tom');
    expect(finder.suggested, ['tom all']);
    expect(find.byType(SuggestionRow), findsNWidgets(2));
    expect(find.byKey(const ValueKey('search-person-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('search-person-3')), findsNothing);
    // The long list of films waits until it is wanted.
    expect(finder.searched, isEmpty);
    await close(tester);
  });

  testWidgets('Cast and crew asks for people alone, Members for members',
      variant: _ios, (tester) async {
    await pump(tester);
    await choose(tester, 'crew');
    await type(tester, 'tom');
    expect(finder.suggested, ['tom person']);
    expect(members.asked, isEmpty);
    expect(find.byType(SuggestionRow), findsOneWidget);
    expect(find.byKey(const ValueKey('search-see-all')), findsNothing);

    await choose(tester, 'people');
    expect(members.asked, ['tom']);
    expect(find.byType(SuggestionRow), findsNothing);
    expect(find.byKey(const ValueKey('search-person-3')), findsOneWidget);
    await close(tester);
  });

  testWidgets('"See all" opens Films with the same words and remembers them',
      variant: _ios, (tester) async {
    await pump(tester);
    await type(tester, 'tom');
    final all = find.byKey(const ValueKey('search-see-all'));
    await tester.ensureVisible(all);
    await tester.pump();
    await tester.tap(all);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(finder.searched, ['tom']);
    expect(find.byType(ResultTile), findsOneWidget);
    expect(recent.kept, ['tom']);
    await close(tester);
  });

  testWidgets('Films never shows what other words found', variant: _ios,
      (tester) async {
    await pump(tester);
    await choose(tester, 'films');
    await type(tester, 'tom');
    expect(find.text('All about tom'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('search-field')), 'heat');
    await tester.pump();
    expect(find.text('All about tom'), findsNothing);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('All about heat'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a pick opens its page and is remembered', variant: _ios,
      (tester) async {
    await pump(tester);
    await type(tester, 'tom');
    await tester.tap(find.byKey(const ValueKey('subject-tt1')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(FilmDetailScreen), findsOneWidget);
    expect(recent.kept, ['Tombstone']);
    await close(tester);

    await pump(tester);
    await type(tester, 'tom');
    final member = find.byKey(const ValueKey('search-person-0'));
    await tester.ensureVisible(member);
    await tester.pump();
    await tester.tap(member);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(recent.kept, ['tomas', 'Tombstone']);
    await close(tester);
  });

  testWidgets('recent words suggest again; clearing the field shows them',
      variant: _ios, (tester) async {
    recent = _Recent(['tom']);
    await pump(tester);
    await tester.tap(find.widgetWithText(InputChip, 'tom'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(finder.suggested, ['tom all']);
    await tester.tap(find.byKey(const ValueKey('search-clear')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.widgetWithText(InputChip, 'tom'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a failed search says so and can be repeated; so does nothing',
      variant: _ios, (tester) async {
    finder.fail = true;
    await pump(tester);
    await type(tester, 'tom');
    final retry = find.byKey(const ValueKey('search-suggest-retry'));
    expect(find.text(_en.topicSearchFailed), findsOneWidget);
    finder.fail = false;
    await tester.tap(retry);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(retry, findsNothing);
    expect(find.byType(SuggestionRow), findsNWidgets(2));

    await type(tester, 'zzz');
    expect(find.byKey(const ValueKey('search-nothing')), findsOneWidget);
    await close(tester);
  });

  testWidgets('guests have films, cast and crew, but no members', variant: _ios,
      (tester) async {
    Session.token = '';
    await pump(tester);
    expect(tab('crew'), findsOneWidget);
    expect(tab('people'), findsNothing);
    await type(tester, 'tom');
    expect(members.asked, isEmpty);
    expect(find.byType(SuggestionRow), findsNWidgets(2));
    await close(tester);
  });

  testWidgets('choosing a film for a list searches films alone', variant: _ios,
      (tester) async {
    await pump(tester, target: AddTarget.watchlist);
    expect(tab('all'), findsNothing);
    await type(tester, 'tom');
    expect(finder.suggested, isEmpty);
    expect(finder.searched, ['tom']);
    expect(find.byType(ResultTile), findsOneWidget);
    await close(tester);
  });

  testWidgets('other phones keep their search',
      variant: TargetPlatformVariant.only(TargetPlatform.android),
      (tester) async {
    await pump(tester);
    expect(tab('all'), findsNothing);
    await type(tester, 'tom');
    expect(finder.suggested, isEmpty);
    expect(tab('people'), findsOneWidget);
    expect(tab('crew'), findsNothing);
    await close(tester);
  });

  for (final (size, locale, text) in const [
    (Size(320, 640), Locale('de'), 1.0),
    (Size(390, 844), Locale('ar'), 1.0),
    (Size(390, 844), Locale('ru'), 1.6),
  ]) {
    testWidgets('fits ${size.width} px in $locale at $text', variant: _ios,
        (tester) async {
      await pump(tester, size: size, locale: locale, text: text);
      await type(tester, 'tom');
      expect(tester.takeException(), isNull);
      await choose(tester, 'crew');
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  }
}
