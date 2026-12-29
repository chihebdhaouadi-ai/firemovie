import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take_tag.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list_repository.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/profile_saved_grid.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Reviews implements ReviewRepository {
  _Reviews(this.items);

  final List<FeedItem> items;

  @override
  Future<List<FeedItem>> fetchSavedTakes() async => items;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

FeedItem _post(int id, String body, TakeTag tag) => FeedItem(
      film: const Film(imdbId: 'tt1', title: 'Heat'),
      take: Take(
        id: id,
        authorId: 9,
        authorName: 'ana',
        isMine: false,
        reaction: null,
        body: body,
        votes: const {},
        myVotes: const {},
        commentCount: 0,
        isMostHelpful: false,
        tag: tag,
      ),
    );

Future<void> _pump(WidgetTester tester, List<FeedItem> items) async {
  await tester.pumpWidget(MaterialApp(
    key: UniqueKey(),
    theme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(
        child: ProfileSavedGrid(
          reviews: _Reviews(items),
          movieLists: FakeMovieListRepository(),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  testWidgets('saved takes and saved topics are apart', (tester) async {
    await _pump(tester, [
      _post(1, 'A verdict', TakeTag.review),
      _post(2, 'A question', TakeTag.question),
      _post(3, 'A poll', TakeTag.poll),
    ]);
    expect(find.text('${en.profileFilterTakes} 1'), findsOneWidget);
    expect(find.text('${en.exploreFilterTopics} 2'), findsOneWidget);
    expect(find.text('A verdict'), findsOneWidget);
    expect(find.text('A question'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('saved-topics')));
    await tester.pumpAndSettle();
    expect(find.text('A verdict'), findsNothing);
    expect(find.text('A question'), findsOneWidget);
    expect(find.text('A poll'), findsOneWidget);
  });

  testWidgets('only kinds that are there', (tester) async {
    await _pump(tester, [_post(2, 'A question', TakeTag.question)]);
    expect(find.byKey(const ValueKey('saved-takes')), findsNothing);
    expect(find.text('A question'), findsOneWidget);
    await _pump(tester, const []);
    expect(find.text(en.profileSavedHint), findsOneWidget);
  });
}
