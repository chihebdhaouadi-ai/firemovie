import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/film_reaction.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/calm_posts.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Reviews implements ReviewRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Every feeling stays inside the card, whatever it is called.
void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('feelings fit on a small phone in $locale', (tester) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final feeling in FilmReaction.values) {
        await tester.pumpWidget(MaterialApp(
          theme: AppTheme.dark(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: CalmTakeCard(
                item: FeedItem(
                  film: const Film(imdbId: 'tt1', title: 'Heat'),
                  take: Take(
                    id: 1,
                    authorId: 2,
                    authorName: 'ana',
                    isMine: false,
                    reaction: feeling,
                    body: 'Words',
                    votes: const {},
                    myVotes: const {},
                    commentCount: 0,
                    isMostHelpful: false,
                  ),
                ),
                reviews: _Reviews(),
                onChanged: (_) {},
              ),
            ),
          ),
        ));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: feeling.name);
      }
    });
  }
}
