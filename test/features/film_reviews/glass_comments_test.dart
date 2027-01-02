import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/data/take_actions_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/review_stance.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take_tag.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/topic_vote.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/topic_detail_screen.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/widgets/comment_tile.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/widgets/reply_bar.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/social/data/social_models.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

final _en = lookupAppLocalizations(const Locale('en'));
final _iphone = TargetPlatformVariant.only(TargetPlatform.iOS);
final _mac = TargetPlatformVariant.only(TargetPlatform.macOS);

const _wide = Size(1280, 900);
const _phone = Size(390, 844);

TakeComment _comment(
  int id,
  String body, {
  int? to,
  int likes = 0,
  bool mine = false,
}) =>
    TakeComment(
      id: id,
      authorId: mine ? 1 : 50 + id,
      authorName: mine ? 'me' : 'person$id',
      body: body,
      isWriter: false,
      parentId: to,
      isMine: mine,
      likes: likes,
      createdAt: DateTime(2026, 12).add(Duration(hours: id)),
    );

/// 1 has the answers 2 and 3, 3 is mine and has the answer 4; 5 is mine.
List<TakeComment> _thread() => [
      _comment(1, 'First opinion', likes: 2),
      _comment(2, 'Answer one', to: 1),
      _comment(3, 'My answer', to: 1, mine: true),
      _comment(4, 'Deep answer', to: 3),
      _comment(5, 'My own opinion', mine: true),
    ];

class _Reviews implements ReviewRepository {
  _Reviews(this.comments);

  final List<TakeComment> comments;
  final sent = <String>[];
  bool fail = false;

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
    if (fail) throw Exception('offline');
    sent.add('$parentId: $body');
    return _comment(90 + sent.length, body, to: parentId, mine: true);
  }

  @override
  Future<TakeComment> setCommentVote(
    int commentId,
    TopicVote kind, {
    required bool active,
  }) async {
    sent.add('${kind.name} $commentId $active');
    return comments
        .firstWhere((comment) => comment.id == commentId)
        .withMyVote(active ? kind : null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Actions implements TakeActionsRepository {
  final edits = <String>[];
  final deleted = <int>[];
  bool fail = false;

  @override
  Future<void> deleteComment(int commentId) async {
    if (fail) throw Exception('offline');
    deleted.add(commentId);
  }

  @override
  Future<TakeComment> editComment(int commentId, {required String body}) async {
    if (fail) throw Exception('offline');
    edits.add('$commentId: $body');
    return TakeComment(
      id: commentId,
      authorId: 1,
      authorName: 'me',
      body: body,
      isWriter: false,
      isMine: true,
      edited: true,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _show(
  WidgetTester tester,
  Widget home, {
  Size size = _wide,
  Locale locale = const Locale('en'),
  bool still = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.dark(),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, page) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: still),
      child: page!,
    ),
    home: home,
  ));
  await tester.pumpAndSettle();
}

Future<(_Reviews, _Actions)> _open(
  WidgetTester tester, {
  Size size = _wide,
  List<TakeComment>? comments,
  Locale locale = const Locale('en'),
  bool still = false,
  bool atReplies = false,
  String words = 'Jackie Brown is better than Pulp Fiction.',
}) async {
  final reviews = _Reviews(comments ?? _thread());
  final actions = _Actions();
  await _show(
    tester,
    size: size,
    locale: locale,
    still: still,
    TopicDetailScreen(
      item: FeedItem(
        film: const Film(imdbId: 'tt0110912', title: 'Pulp Fiction'),
        take: Take(
          id: 42,
          authorId: 7,
          authorName: 'maya',
          isMine: false,
          reaction: null,
          title: '',
          body: words,
          votes: const {},
          myVotes: const {},
          commentCount: 5,
          isMostHelpful: false,
          tag: TakeTag.discussion,
        ),
      ),
      repository: reviews,
      actions: actions,
      openAtReplies: atReplies,
    ),
  );
  return (reviews, actions);
}

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(_key(key));
  await tester.pumpAndSettle();
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

/// From the menu of the comment [id].
Future<void> _do(WidgetTester tester, String what, int id) async {
  await _tap(tester, 'comment-menu-$id');
  await _tap(tester, 'comment-do-$what-$id');
}

Finder _in(String key, String text) =>
    find.descendant(of: _key(key), matching: find.text(text));

Finder get _replyField => find.descendant(
    of: find.byType(ReplyBar), matching: find.byType(TextField));

String _written(WidgetTester tester) =>
    tester.widget<TextField>(_replyField).controller!.text;

void main() {
  group('a comment', () {
    testWidgets('shows only what people do most; the rest is in its menu',
        (tester) async {
      await _open(tester);
      // First ones only, with a way to their answers.
      expect(find.byType(CommentTile), findsNWidgets(2));
      expect(_in('discussion-reply-5', _en.reviewReply), findsOneWidget);
      expect(_in('discussion-reply-5', _en.takeActionEdit), findsNothing);
      expect(_in('discussion-reply-5', _en.takeActionDelete), findsNothing);
      // Nobody likes their own.
      expect(_key('discussion-like-5'), findsNothing);
      expect(_key('discussion-like-1'), findsOneWidget);

      await _tap(tester, 'comment-menu-5');
      for (final what in ['reply', 'copy', 'edit', 'delete']) {
        expect(_key('comment-do-$what-5'), findsOneWidget, reason: what);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await _tap(tester, 'comment-menu-1');
      expect(_key('comment-do-reply-1'), findsOneWidget);
      expect(_key('comment-do-copy-1'), findsOneWidget);
      expect(_key('comment-do-edit-1'), findsNothing);
      expect(_key('comment-do-delete-1'), findsNothing);
    }, variant: _iphone);

    testWidgets('a heart counts at once', (tester) async {
      final (reviews, _) = await _open(tester);
      await _tap(tester, 'discussion-like-1');
      expect(_in('discussion-like-1', '3'), findsOneWidget);
      expect(reviews.sent, ['like 1 true']);
    }, variant: _iphone);

    testWidgets('on a phone it comes forward when it is held', (tester) async {
      await _open(tester, size: _phone);
      await tester.ensureVisible(_key('discussion-reply-5'));
      await tester.pumpAndSettle();
      await tester.longPress(_key('discussion-reply-5'));
      await tester.pumpAndSettle();
      expect(find.text('My own opinion'), findsNWidgets(2));
      expect(_key('comment-do-edit-5'), findsOneWidget);
      // A tap beside it puts it back.
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();
      expect(find.text('My own opinion'), findsOneWidget);
      expect(_key('comment-do-edit-5'), findsNothing);
    }, variant: _iphone);

    testWidgets('its words can be copied', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null));
      await _open(tester);
      await _do(tester, 'copy', 1);
      expect(copied, 'First opinion');
      expect(find.text(_en.chatCopied), findsOneWidget);
    }, variant: _iphone);
  });

  group('changing a comment', () {
    testWidgets('happens where it stands, with the reply box out of the way',
        (tester) async {
      final (_, actions) = await _open(tester);
      await _do(tester, 'edit', 5);
      final field = _key('comment-edit-field');
      expect(
          tester.widget<TextField>(field).controller!.text, 'My own opinion');
      expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue);
      expect(find.byType(Dialog), findsNothing);
      expect(
          tester.widget<FloatingFoot>(find.byType(FloatingFoot)).away, isTrue);
      // Nothing to save yet.
      await _tap(tester, 'comment-edit-save');
      expect(actions.edits, isEmpty);

      await tester.enterText(field, 'Better words');
      await tester.pump();
      await _tap(tester, 'comment-edit-save');
      expect(actions.edits, ['5: Better words']);
      expect(field, findsNothing);
      expect(find.text('Better words'), findsOneWidget);
      expect(find.textContaining(_en.takeEditedMark), findsOneWidget);
      expect(
          tester.widget<FloatingFoot>(find.byType(FloatingFoot)).away, isFalse);
    }, variant: _iphone);

    testWidgets('keeps the words when they could not be saved', (tester) async {
      final (_, actions) = await _open(tester);
      actions.fail = true;
      await _do(tester, 'edit', 5);
      await tester.enterText(_key('comment-edit-field'), 'Better words');
      await tester.pump();
      await _tap(tester, 'comment-edit-save');
      expect(find.text(_en.takeEditFailed), findsOneWidget);
      expect(find.text('Better words'), findsOneWidget);
      actions.fail = false;
      await _tap(tester, 'comment-edit-save');
      expect(actions.edits, ['5: Better words']);
    }, variant: _iphone);

    testWidgets('Escape leaves it as it was, and Undo brings the words back',
        (tester) async {
      await _open(tester);
      await _do(tester, 'edit', 5);
      await tester.enterText(_key('comment-edit-field'), 'Half a thou');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      // The message stays only for a while.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(_key('comment-edit-field'), findsNothing);
      expect(find.text('My own opinion'), findsOneWidget);
      expect(find.text(_en.editDropped), findsOneWidget);
      await tester.tap(find.text(_en.findUndo));
      await tester.pumpAndSettle();
      expect(
          tester.widget<TextField>(_key('comment-edit-field')).controller!.text,
          'Half a thou');
      // Nothing typed, nothing to bring back.
      await tester.enterText(_key('comment-edit-field'), 'My own opinion');
      await _tap(tester, 'comment-edit-cancel');
      expect(_key('comment-edit-field'), findsNothing);
    }, variant: _iphone);

    testWidgets('one at a time', (tester) async {
      await _open(tester);
      await _tap(tester, 'discussion-fold-1');
      await _do(tester, 'edit', 3);
      await _do(tester, 'edit', 5);
      expect(_key('comment-edit-field'), findsOneWidget);
      expect(_key('comment-editor-5'), findsOneWidget);
    }, variant: _iphone);

    testWidgets('Cmd and Enter save', (tester) async {
      final (_, actions) = await _open(tester);
      await _do(tester, 'edit', 5);
      await tester.enterText(_key('comment-edit-field'), 'Quick');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
      expect(actions.edits, ['5: Quick']);
    }, variant: _mac);
  });

  group('deleting a comment', () {
    testWidgets('asks first and shows what goes', (tester) async {
      final (_, actions) = await _open(tester);
      await _do(tester, 'delete', 5);
      expect(find.text(_en.commentDeleteTitle), findsOneWidget);
      // It has no replies, so none are spoken of.
      expect(find.text(_en.commentDeleteAlone), findsOneWidget);
      expect(find.text('My own opinion'), findsNWidgets(2));
      await tester.tap(find.text(_en.takeCancel));
      await tester.pumpAndSettle();
      expect(actions.deleted, isEmpty);
      expect(find.text('My own opinion'), findsOneWidget);
    }, variant: _iphone);

    testWidgets('takes its replies along', (tester) async {
      final (_, actions) = await _open(tester);
      await _tap(tester, 'discussion-fold-1');
      expect(find.text('Deep answer'), findsOneWidget);
      await _do(tester, 'delete', 3);
      expect(find.text(_en.commentDeleteBody), findsOneWidget);
      await _tap(tester, 'delete-yes');
      expect(actions.deleted, [3]);
      expect(find.text('My answer'), findsNothing);
      expect(find.text('Deep answer'), findsNothing);
      expect(find.text('Answer one'), findsOneWidget);
      expect(find.text(_en.exploreReplyCount(3)), findsOneWidget);
    }, variant: _iphone);

    testWidgets('one that was just written folds away without a trace',
        (tester) async {
      await _open(tester, comments: [_comment(1, 'Alone')]);
      await _tap(tester, 'discussion-answer-1');
      await tester.enterText(_replyField, 'Not for long');
      await tester.pumpAndSettle();
      await _tap(tester, 'comment-send');
      expect(find.text('Not for long'), findsOneWidget);
      expect(_key('discussion-fold-1'), findsOneWidget);
      await _do(tester, 'delete', 91);
      await _tap(tester, 'delete-yes');
      expect(find.text('Not for long'), findsNothing);
      // Nor is there anything left to hide.
      expect(_key('discussion-fold-1'), findsNothing);
    }, variant: _iphone);

    testWidgets('a server that says no leaves it where it is', (tester) async {
      final (_, actions) = await _open(tester);
      actions.fail = true;
      await _do(tester, 'delete', 5);
      await _tap(tester, 'delete-yes');
      expect(find.text(_en.takeDeleteFailed), findsOneWidget);
      expect(find.text('My own opinion'), findsOneWidget);
    }, variant: _iphone);
  });

  group('the reply box', () {
    testWidgets('has a button to send once there is something to send',
        (tester) async {
      final (reviews, _) = await _open(tester);
      expect(_key('comment-send'), findsNothing);
      await tester.enterText(_replyField, '   ');
      await tester.pumpAndSettle();
      expect(_key('comment-send'), findsNothing);
      await tester.enterText(_replyField, 'Good point');
      await tester.pumpAndSettle();
      await _tap(tester, 'comment-send');
      expect(reviews.sent, ['null: Good point']);
      expect(_written(tester), isEmpty);
      expect(_key('comment-send'), findsNothing);
      expect(find.text('Good point'), findsOneWidget);
    }, variant: _iphone);

    testWidgets('says who is answered and what they said', (tester) async {
      final (reviews, _) = await _open(tester);
      await _tap(tester, 'discussion-answer-1');
      expect(_in('comment-answering', _en.reviewReplyingTo('person1')),
          findsOneWidget);
      expect(_in('comment-answering', 'First opinion'), findsOneWidget);
      await _tap(tester, 'comment-answer-cancel');
      expect(_key('comment-answering'), findsNothing);

      await _do(tester, 'reply', 1);
      await tester.enterText(_replyField, 'Yes');
      await tester.pumpAndSettle();
      await _tap(tester, 'comment-send');
      expect(reviews.sent, ['1: Yes']);
      // It is there to be seen, in the conversation it belongs to.
      expect(find.text('Yes'), findsOneWidget);
      expect(_key('comment-answering'), findsNothing);
    }, variant: _iphone);

    testWidgets('Enter sends and Shift with Enter starts a line',
        (tester) async {
      final (reviews, _) = await _open(tester);
      await tester.tap(_replyField);
      await tester.enterText(_replyField, 'One');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(reviews.sent, isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(reviews.sent, ['null: One']);
    }, variant: _mac);

    testWidgets('Enter picks a word while one is being put together',
        (tester) async {
      final (reviews, _) = await _open(tester);
      await tester.tap(_replyField);
      tester.widget<TextField>(_replyField).controller!.value =
          const TextEditingValue(
        text: 'かんじ',
        selection: TextSelection.collapsed(offset: 3),
        composing: TextRange(start: 0, end: 3),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(reviews.sent, isEmpty);
    }, variant: _mac);

    testWidgets('the return key of a phone starts a line', (tester) async {
      final (reviews, _) = await _open(tester, size: _phone);
      await tester.tap(_replyField);
      await tester.enterText(_replyField, 'One');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(reviews.sent, isEmpty);
      expect(tester.widget<TextField>(_replyField).textInputAction,
          isNot(TextInputAction.send));
    }, variant: _iphone);

    testWidgets('keeps the words when they could not be sent', (tester) async {
      final (reviews, _) = await _open(tester);
      reviews.fail = true;
      await tester.enterText(_replyField, 'Good point');
      await tester.pumpAndSettle();
      await _tap(tester, 'comment-send');
      expect(
          find.descendant(
              of: find.byType(ReplyBar),
              matching: find.text(_en.reviewCommentFailed)),
          findsOneWidget);
      expect(_written(tester), 'Good point');
    }, variant: _iphone);

    testWidgets('naming a friend leaves the cursor in the words',
        (tester) async {
      final words = TextEditingController();
      final focus = FocusNode();
      addTearDown(words.dispose);
      addTearDown(focus.dispose);
      await _show(
        tester,
        Scaffold(
          body: ReplyBar(
            controller: words,
            focusNode: focus,
            sending: false,
            onSend: () {},
            hint: 'Write',
            mentionFriends: const [
              SocialUser(id: 3, username: 'maya'),
              SocialUser(id: 4, username: 'theo'),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'Look @m');
      await tester.pumpAndSettle();
      expect(_key('mention-4'), findsNothing);
      await tester.tap(_key('mention-3'));
      await tester.pumpAndSettle();
      expect(words.text, 'Look @maya ');
      expect(focus.hasFocus, isTrue);
    }, variant: _mac);
  });

  for (final size in [_wide, _phone]) {
    testWidgets(
        'opened at the replies, they stand clear of the top at '
        '${size.width}', (tester) async {
      await _open(tester,
          size: size, atReplies: true, words: 'A long opinion. ' * 120);
      final heading = tester.getTopLeft(find.text(_en.exploreReplyCount(5)));
      final back = tester.getBottomLeft(_key('discussion-back'));
      expect(heading.dy, greaterThan(size == _phone ? back.dy + 10 : 10));
      expect(heading.dy, lessThan(200));
    }, variant: _iphone);
  }

  testWidgets('words keep their own direction on an Arabic page',
      (tester) async {
    await _open(tester, size: _phone, locale: const Locale('ar'));
    final words = tester.widget<Text>(find.text('First opinion'));
    expect(words.textDirection, TextDirection.ltr);
    expect(words.textAlign, TextAlign.right);
  }, variant: _iphone);

  testWidgets('one that goes with what it answers is no longer changed',
      (tester) async {
    await _open(tester, comments: [
      _comment(1, 'Mine', mine: true),
      _comment(2, 'Mine too', to: 1, mine: true),
    ]);
    await _tap(tester, 'discussion-fold-1');
    await _do(tester, 'edit', 2);
    await _do(tester, 'delete', 1);
    await _tap(tester, 'delete-yes');
    expect(_key('comment-edit-field'), findsNothing);
    expect(
        tester.widget<FloatingFoot>(find.byType(FloatingFoot)).away, isFalse);
    expect(find.text(_en.topicBeFirst), findsOneWidget);
  }, variant: _iphone);

  for (final size in [_wide, _phone]) {
    testWidgets('all of it works without motion, at ${size.width}',
        (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final (reviews, actions) = await _open(tester, size: size, still: true);
      await _do(tester, 'edit', 5);
      await tester.enterText(_key('comment-edit-field'), 'Better words');
      await tester.pump();
      await _tap(tester, 'comment-edit-save');
      expect(actions.edits, ['5: Better words']);
      await _tap(tester, 'discussion-answer-1');
      await tester.enterText(_replyField, 'Yes');
      await tester.pumpAndSettle();
      await _tap(tester, 'comment-send');
      expect(reviews.sent, ['1: Yes']);
      await _do(tester, 'delete', 91);
      await _tap(tester, 'delete-yes');
      expect(actions.deleted, [91]);
      expect(find.text('Yes'), findsNothing);
      expect(tester.takeException(), isNull);
    }, variant: _iphone);
  }

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('it fits a narrow phone in $locale', (tester) async {
      await _open(tester, size: const Size(320, 640), locale: locale);
      await _tap(tester, 'discussion-fold-1');
      await _tap(tester, 'discussion-answer-1');
      await tester.enterText(_replyField, 'Words');
      await tester.pumpAndSettle();
      await _do(tester, 'edit', 3);
      await _tap(tester, 'comment-edit-cancel');
      await _do(tester, 'delete', 3);
      final problem = tester.takeException();
      if (problem != null) {
        fail(problem is FlutterError
            ? problem.toStringDeep().split('\n').take(9).join('\n')
            : '$problem');
      }
      await _tap(tester, 'delete-yes');
    }, variant: _iphone);
  }

  testWidgets('long words and large text fit a narrow phone', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(tester, size: const Size(320, 640), comments: [
      _comment(1, 'Donaudampfschifffahrtsgesellschaftskapitän ' * 6, likes: 12),
      _comment(2, 'An answer', to: 1),
      _comment(3, 'Another', to: 2, mine: true),
      _comment(4, 'And another', to: 3),
      _comment(5, 'Deep down', to: 4, mine: true),
    ]);
    await _tap(tester, 'discussion-fold-1');
    await _do(tester, 'edit', 5);
    expect(tester.takeException(), isNull);
  }, variant: _iphone);
}
