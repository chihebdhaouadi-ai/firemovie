import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/data/take_actions_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take_tag.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/topic_vote.dart';
import 'package:film_wise_mobile/features/home/views/widgets/explore_action_row.dart';
import 'package:film_wise_mobile/features/social/data/social_models.dart';
import 'package:film_wise_mobile/features/social/data/social_repository.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

Take _take({
  bool isMine = false,
  bool isSaved = false,
  int comments = 4,
  bool liked = false,
}) =>
    Take(
      id: 7,
      authorId: 70,
      authorName: 'ana',
      isMine: isMine,
      reaction: null,
      body: 'Is the ending a dream?',
      votes: const {},
      myVotes: const {},
      commentCount: comments,
      isMostHelpful: false,
      tag: TakeTag.question,
      topicVotes: {TopicVote.like: liked ? 3 : 2},
      myTopicVotes: liked ? {TopicVote.like} : {},
      isSaved: isSaved,
    );

class _Reviews implements ReviewRepository {
  final saves = <bool>[];
  final likes = <bool>[];

  @override
  Future<Take> setSaved(int takeId, {required bool active}) async {
    saves.add(active);
    return _take(isSaved: active);
  }

  @override
  Future<Take> setTopicVote(
    int takeId,
    TopicVote kind, {
    required bool active,
  }) async {
    likes.add(active);
    return _take(liked: active);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _Social implements SocialRepository {
  @override
  Future<Connections> connections() async => const Connections(
        following: [],
        followers: [],
        friends: [SocialUser(id: 5, username: 'sam')],
      );

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _Actions implements TakeActionsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Future<void> _pump(
  WidgetTester tester,
  Take take, {
  required _Reviews reviews,
  VoidCallback? onComment,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ExploreActionRow(
          take: take,
          reviews: reviews,
          actions: _Actions(),
          social: _Social(),
          onComment: onComment ?? () {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows heart, comments, send and save, with no up/down votes',
      (tester) async {
    await _pump(tester, _take(), reviews: _Reviews());

    expect(find.byKey(const Key('take-heart-7')), findsOneWidget);
    expect(find.byKey(const Key('explore-comments-7')), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.byTooltip(_en.takeActionShare), findsOneWidget);
    expect(find.byTooltip(_en.takeActionSave), findsOneWidget);
    expect(find.text(_en.reviewVoteUp), findsNothing);
    expect(find.text(_en.reviewVoteDown), findsNothing);

    // Save sits at the far end of the row.
    final row = tester.getRect(find.byType(ExploreActionRow));
    final save = tester.getRect(find.byKey(const Key('explore-save-7')));
    expect(save.right, closeTo(row.right, 1));
  });

  testWidgets('the comment button opens the replies', (tester) async {
    var opened = 0;
    await _pump(tester, _take(),
        reviews: _Reviews(), onComment: () => opened++);

    await tester.tap(find.byKey(const Key('explore-comments-7')));
    expect(opened, 1);
  });

  testWidgets('the heart saves a like through the repository', (tester) async {
    final reviews = _Reviews();
    await _pump(tester, _take(), reviews: reviews);

    await tester.tap(find.byKey(const Key('take-heart-7')));
    await tester.pumpAndSettle();
    expect(reviews.likes, [true]);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('save bookmarks the take and flips to "Remove from saved"',
      (tester) async {
    final reviews = _Reviews();
    await _pump(tester, _take(), reviews: reviews);

    await tester.tap(find.byKey(const Key('explore-save-7')));
    await tester.pumpAndSettle();
    expect(reviews.saves, [true]);
    expect(find.byTooltip(_en.takeActionUnsave), findsOneWidget);
    expect(find.text(_en.takeSavedToast), findsOneWidget);
  });

  testWidgets('authors get no save button on their own take', (tester) async {
    await _pump(tester, _take(isMine: true), reviews: _Reviews());

    expect(find.byKey(const Key('explore-save-7')), findsNothing);
    expect(find.byKey(const Key('explore-send-7')), findsOneWidget);
  });

  testWidgets('send opens the share-to-friends sheet', (tester) async {
    await _pump(tester, _take(), reviews: _Reviews());

    await tester.tap(find.byKey(const Key('explore-send-7')));
    await tester.pumpAndSettle();
    expect(find.text(_en.takeShareTitle), findsOneWidget);
    expect(find.text('sam'), findsOneWidget);
  });
}
