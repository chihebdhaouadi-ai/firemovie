import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/theme/home_look.dart';
import 'package:film_wise_mobile/features/film_reviews/data/review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/review_stance.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take_tag.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/topic_vote.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/topic_detail_screen.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/widgets/wide_discussion.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

final _en = lookupAppLocalizations(const Locale('en'));

TakeComment _reply(
  int id,
  String body, {
  int? to,
  int likes = 0,
  bool mine = false,
  bool writer = false,
}) =>
    TakeComment(
      id: id,
      authorId: mine ? 1 : 50 + id,
      authorName: mine ? 'me' : 'person$id',
      body: body,
      isWriter: writer,
      parentId: to,
      isMine: mine,
      likes: likes,
      createdAt: DateTime(2026, 12, 1).add(Duration(hours: id)),
    );

/// 1 (2 likes) has answers 2 and 3, 3 has answer 4; 5 is newer, unliked.
List<TakeComment> _thread() => [
      _reply(1, 'First opinion', likes: 2),
      _reply(2, 'Answer one', to: 1),
      _reply(3, 'Answer two', to: 1, writer: true),
      _reply(4, 'Deep answer', to: 3),
      _reply(5, 'Late opinion'),
    ];

class _Reviews implements ReviewRepository {
  _Reviews(this.comments);

  List<TakeComment> comments;
  bool failVotes = false;
  final sent = <String>[];

  @override
  Future<List<TakeComment>> fetchComments(int takeId) async => [...comments];

  @override
  Future<TakeComment> postComment(
    int takeId, {
    required String body,
    int? parentId,
    ReviewStance? stance,
    XFile? image,
  }) async {
    sent.add('$parentId: $body');
    return _reply(90 + sent.length, body, to: parentId, mine: true);
  }

  @override
  Future<TakeComment> setCommentVote(
    int commentId,
    TopicVote kind, {
    required bool active,
  }) async {
    if (failVotes) throw Exception('offline');
    sent.add('${kind.name} $commentId $active');
    return comments
        .firstWhere((comment) => comment.id == commentId)
        .withMyVote(active ? kind : null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Take _take({bool spoiler = false, String title = ''}) => Take(
      id: 42,
      authorId: 7,
      authorName: 'maya',
      isMine: false,
      reaction: null,
      title: title,
      body: 'Jackie Brown is better than Pulp Fiction.',
      votes: const {},
      myVotes: const {},
      commentCount: 5,
      isMostHelpful: false,
      tag: TakeTag.discussion,
      spoiler: spoiler,
    );

Future<_Reviews> _pump(
  WidgetTester tester, {
  List<TakeComment>? comments,
  Take? take,
  Size size = const Size(1280, 900),
  int? replyTo,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final reviews = _Reviews(comments ?? _thread());
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: TopicDetailScreen(
      item: FeedItem(
        film: const Film(imdbId: 'tt0110912', title: 'Pulp Fiction'),
        take: take ?? _take(),
      ),
      repository: reviews,
      replyToCommentId: replyTo,
    ),
  ));
  await tester.pumpAndSettle();
  return reviews;
}

Finder _key(String key) => find.byKey(ValueKey(key));

/// The reply J and K are on, by its soft background.
int? _current(WidgetTester tester) {
  for (final widget
      in tester.widgetList<AnimatedContainer>(find.byType(AnimatedContainer))) {
    final key = widget.key;
    if (key is ValueKey<String> &&
        key.value.startsWith('discussion-reply-') &&
        (widget.decoration! as BoxDecoration).color == HomeLook.soft) {
      return int.parse(key.value.split('-').last);
    }
  }
  return null;
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

List<int> _ids(List<ReplyRow> rows) => [for (final r in rows) r.comment.id];

void main() {
  group('reading order', () {
    test('Top puts the best liked conversation first, answers in order', () {
      final rows = replyRows(_thread(), byTop: true);
      expect(_ids(rows), [1, 2, 3, 4, 5]);
      expect([for (final r in rows) r.depth], [0, 1, 1, 2, 0]);
      expect(rows.first.answers, 3);
    });

    test('Newest puts the latest conversation first', () {
      expect(_ids(replyRows(_thread(), byTop: false)), [5, 1, 2, 3, 4]);
    });

    test('folding hides everything under a reply', () {
      expect(_ids(replyRows(_thread(), byTop: true, folded: {1})), [1, 5]);
      expect(
          _ids(replyRows(_thread(), byTop: true, folded: {3})), [1, 2, 3, 5]);
    });

    test('an answer to a reply that is gone stands on its own', () {
      final rows = replyRows([_reply(8, 'Orphan', to: 77)], byTop: true);
      expect(rows.single.depth, 0);
    });
  });

  testWidgets('shows the post large, then every reply set in under its parent',
      (tester) async {
    await _pump(tester);
    final headline = tester.widget<SelectableText>(_key('discussion-body'));
    // Well above the replies, without shouting.
    expect(headline.style!.fontSize, 28);
    expect(find.text(_en.exploreReplyCount(5)), findsOneWidget);
    double left(int id) => tester.getTopLeft(_key('discussion-reply-$id')).dx;
    expect(left(2), greaterThan(left(1)));
    expect(left(4), greaterThan(left(3)));
    expect(left(5), left(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the order can be switched, and a conversation folded',
      (tester) async {
    await _pump(tester, size: const Size(1280, 2000));
    double top(int id) => tester.getTopLeft(_key('discussion-reply-$id')).dy;
    expect(top(1), lessThan(top(5)));
    await tester.tap(_key('discussion-sort-newest'));
    await tester.pumpAndSettle();
    expect(top(5), lessThan(top(1)));

    await tester.tap(_key('discussion-fold-1'));
    await tester.pumpAndSettle();
    expect(_key('discussion-reply-2'), findsNothing);
    expect(find.text(_en.reviewShowReplies(3)), findsOneWidget);
  });

  testWidgets('J and K step through the replies and stop at the ends',
      (tester) async {
    await _pump(tester);
    expect(_current(tester), isNull);
    await _press(tester, LogicalKeyboardKey.keyJ);
    expect(_current(tester), 1);
    await _press(tester, LogicalKeyboardKey.keyJ);
    await _press(tester, LogicalKeyboardKey.keyJ);
    expect(_current(tester), 3);
    await _press(tester, LogicalKeyboardKey.keyK);
    expect(_current(tester), 2);
    for (var i = 0; i < 9; i++) {
      await _press(tester, LogicalKeyboardKey.keyJ);
    }
    expect(_current(tester), 5);
    // The current reply is on screen.
    expect(tester.getRect(_key('discussion-reply-5')).top, lessThan(900));
  });

  testWidgets('R answers the current reply; Escape leaves without answering it',
      (tester) async {
    final reviews = await _pump(tester);
    await _press(tester, LogicalKeyboardKey.keyJ);
    await _press(tester, LogicalKeyboardKey.keyJ);
    await _press(tester, LogicalKeyboardKey.keyR);
    expect(find.text(_en.reviewReplyingTo('person2')), findsOneWidget);
    // Letters are text now, not shortcuts.
    await _press(tester, LogicalKeyboardKey.keyJ);
    expect(_current(tester), 2);

    await _press(tester, LogicalKeyboardKey.escape);
    expect(find.text(_en.reviewReplyingTo('person2')), findsNothing);
    await _press(tester, LogicalKeyboardKey.keyR);
    await tester.enterText(find.byType(TextField), 'Good point');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(reviews.sent, ['2: Good point']);
    // It lands under what it answers, as the current reply.
    expect(_current(tester), 91);
    expect(
      tester.getTopLeft(_key('discussion-reply-91')).dx,
      greaterThan(tester.getTopLeft(_key('discussion-reply-2')).dx),
    );
  });

  testWidgets('browser shortcuts and dialogs keep the keys', (tester) async {
    await _pump(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
        isFalse);

    showDialog<void>(
      context: tester.element(find.byType(WideDiscussion)),
      builder: (_) => const AlertDialog(title: Text('on top')),
    ).ignore();
    await tester.pumpAndSettle();
    await _press(tester, LogicalKeyboardKey.keyJ);
    expect(_current(tester), isNull);
  });

  testWidgets('a vote shows at once and goes back when refused',
      (tester) async {
    final reviews = await _pump(tester);
    Finder count(String text) => find.descendant(
        of: _key('discussion-like-1'), matching: find.text(text));
    await tester.tap(_key('discussion-like-1'));
    await tester.pumpAndSettle();
    expect(reviews.sent, ['like 1 true']);
    expect(count('3'), findsOneWidget);

    reviews.failVotes = true;
    await tester.ensureVisible(_key('discussion-dislike-2'));
    await tester.tap(_key('discussion-dislike-2'));
    await tester.pumpAndSettle();
    expect(find.text(_en.reviewVoteFailed), findsOneWidget);
    expect(
      find.descendant(
          of: _key('discussion-dislike-2'), matching: find.text('1')),
      findsNothing,
    );
  });

  testWidgets('a spoiler stays covered on its own page too', (tester) async {
    await _pump(tester, take: _take(spoiler: true));
    expect(_key('discussion-body'), findsNothing);
    await tester.tap(_key('calm-spoiler'));
    await tester.pumpAndSettle();
    expect(_key('discussion-body'), findsOneWidget);
  });

  testWidgets('opens at the reply that mentioned you, ready to answer',
      (tester) async {
    await _pump(tester, replyTo: 4);
    expect(_current(tester), 4);
    expect(find.text(_en.reviewReplyingTo('person4')), findsOneWidget);
  });

  testWidgets('says so when nobody has answered yet', (tester) async {
    await _pump(tester, comments: []);
    expect(find.text(_en.topicBeFirst), findsOneWidget);
    expect(_key('discussion-sort-top'), findsNothing);
    expect(_key('discussion-keys'), findsNothing);
  });

  testWidgets('phones have the same page, one column', (tester) async {
    await _pump(tester, size: const Size(390, 844));
    expect(find.byType(WideDiscussion), findsOneWidget);
    expect(find.byKey(const ValueKey('discussion-about')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
