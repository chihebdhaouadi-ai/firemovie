import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/api_review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/data/take_actions_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/find/data/api_client.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/my_takes_section.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';

import '../film_reviews/review_test_support.dart';

class _Reviews extends Mock implements ApiReviewRepository {}

class _Actions extends Mock implements TakeActionsRepository {}

final _en = lookupAppLocalizations(const Locale('en'));

FeedItem _item(int id, String body, {bool archived = false}) => FeedItem(
      film: const Film(imdbId: 'tt1', title: 'Arrival'),
      take: Take(
        id: id,
        authorId: 1,
        authorName: 'ana',
        isMine: true,
        reaction: null,
        body: body,
        votes: const {},
        myVotes: const {},
        commentCount: 0,
        isMostHelpful: false,
        archived: archived,
      ),
    );

void main() {
  testWidgets('what was put away waits folded up under the takes',
      (tester) async {
    final reviews = _Reviews();
    final actions = _Actions();
    when(reviews.fetchMyTakes)
        .thenAnswer((_) async => [_item(1, 'For everyone')]);
    when(actions.archivedTakes)
        .thenAnswer((_) async => [_item(2, 'For me', archived: true)]);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
            child: MyTakesSection(reviews: reviews, actions: actions)),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('For everyone'), findsOneWidget);
    expect(find.textContaining('For me'), findsNothing);

    await tester.tap(find.text(_en.takesArchived(1)));
    await tester.pumpAndSettle();
    expect(find.textContaining('For me'), findsOneWidget);
    expect(find.text(_en.takesArchivedNote), findsOneWidget);
  });

  test('a server without an archive has nothing in it', () async {
    final asked = <Uri>[];
    final actions = ApiTakeActionsRepository(
      client: ApiClient(
        httpClient: MockClient((request) async {
          asked.add(request.url);
          return jsonResponse([
            {
              ...takeJson(id: 1, isMine: true),
              'film': {'film_id': 'tt1', 'title': 'Arrival'},
            },
            {
              ...takeJson(id: 2, isMine: true, archived: true),
              'film': {'film_id': 'tt1', 'title': 'Arrival'},
            },
          ]);
        }),
      ),
    );
    final items = await actions.archivedTakes();
    expect(asked.single.queryParameters, {'archived': '1'});
    expect([for (final item in items) item.take.id], [2]);
  });
}
