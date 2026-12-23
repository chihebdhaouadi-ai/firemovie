import 'package:film_wise_mobile/core/auth/auth_cubit.dart';
import 'package:film_wise_mobile/core/auth/auth_gate.dart';
import 'package:film_wise_mobile/core/auth/auth_token_store.dart';
import 'package:film_wise_mobile/core/session.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/review_stance.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take_tag.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/topic_vote.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/topic_detail_screen.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/profile/views/profile_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

final _en = lookupAppLocalizations(const Locale('en'));

class _Store implements AuthTokenStore {
  @override
  Future<void> clear() async {}
  @override
  Future<String?> read() async => null;
  @override
  Future<void> write(String token) async {}
}

class _Reviews implements ReviewRepository {
  final sent = <String>[];
  int loads = 0;

  @override
  Future<List<TakeComment>> fetchComments(int takeId) async {
    loads++;
    return const [
      TakeComment(
        id: 5,
        authorId: 8,
        authorName: 'ana',
        body: 'An answer',
        isWriter: false,
      ),
    ];
  }

  @override
  Future<Take> setTopicVote(int takeId, TopicVote kind,
      {required bool active}) async {
    sent.add('heart $active');
    return _take;
  }

  @override
  Future<TakeComment> setCommentVote(int commentId, TopicVote kind,
      {required bool active}) async {
    sent.add('vote');
    return (await fetchComments(0)).single.withMyVote(kind);
  }

  @override
  Future<TakeComment> postComment(int takeId,
      {required String body,
      int? parentId,
      ReviewStance? stance,
      XFile? image}) async {
    sent.add('reply');
    return TakeComment(
      id: 6,
      authorId: 1,
      authorName: 'me',
      body: body,
      isWriter: false,
      isMine: true,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _take = Take(
  id: 42,
  authorId: 7,
  authorName: 'maya',
  isMine: false,
  reaction: null,
  body: 'Is it a comedy?',
  votes: {},
  myVotes: {},
  commentCount: 1,
  isMostHelpful: false,
  tag: TakeTag.question,
);

/// Pumps [page] for a guest. The login page is a stand-in whose button signs
/// in the way the real one does.
Future<void> _pump(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(1280, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = AuthCubit(store: _Store());
  addTearDown(auth.close);
  addTearDown(() {
    Session.token = '';
    Session.isGuest = false;
  });
  await auth.restore();
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: page,
    // The sign-in card's glow never rests otherwise.
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: child!,
    ),
    onGenerateRoute: (settings) => MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (context) => Scaffold(
        body: Column(children: [
          Text((settings.arguments! as LoginRouteArgs).reason!),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              await auth.signIn('token');
              navigator.pop(const LoginOutcome(isNewAccount: false));
            },
            child: const Text('sign me in'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('never mind'),
          ),
        ]),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

Widget _discussion(_Reviews reviews) => TopicDetailScreen(
      item:
          const FeedItem(film: Film(imdbId: 'tt1', title: 'Heat'), take: _take),
      repository: reviews,
    );

void main() {
  test('the cubit says who is a guest', () async {
    final auth = AuthCubit(store: _Store());
    addTearDown(auth.close);
    expect(Session.isGuest, isFalse);
    await auth.restore();
    expect(Session.isGuest, isTrue);
    await auth.signIn('token');
    expect(Session.isGuest, isFalse);
    await auth.signOut();
    expect(Session.isGuest, isTrue);
    Session.isGuest = false;
  });

  testWidgets('a guest reads a discussion without being asked anything',
      (tester) async {
    final reviews = _Reviews();
    await _pump(tester, _discussion(reviews));
    expect(find.text('An answer'), findsOneWidget);
    expect(find.text('sign me in'), findsNothing);
    // Translating is a member's service.
    expect(find.text(_en.reviewTranslate), findsNothing);
  });

  testWidgets('a heart asks to sign in, then goes through', (tester) async {
    final reviews = _Reviews();
    await _pump(tester, _discussion(reviews));
    await tester.tap(find.byKey(const Key('take-heart-42')));
    await tester.pumpAndSettle();
    expect(find.text(_en.authReasonReact), findsOneWidget);
    expect(reviews.sent, isEmpty);
    await tester.tap(find.text('sign me in'));
    await tester.pumpAndSettle();
    expect(reviews.sent, ['heart true']);
  });

  testWidgets('signing in loads the replies again, with your own votes',
      (tester) async {
    final reviews = _Reviews();
    await _pump(tester, _discussion(reviews));
    final before = reviews.loads;
    await tester.tap(find.byKey(const Key('take-heart-42')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('sign me in'));
    await tester.pumpAndSettle();
    expect(reviews.loads, greaterThan(before));
  });

  testWidgets('turning back does nothing', (tester) async {
    final reviews = _Reviews();
    await _pump(tester, _discussion(reviews));
    await tester.tap(find.byKey(const ValueKey('discussion-like-5')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('never mind'));
    await tester.pumpAndSettle();
    expect(reviews.sent, isEmpty);
    expect(find.text('An answer'), findsOneWidget);
  });

  testWidgets('going to write asks first and returns to the field',
      (tester) async {
    final reviews = _Reviews();
    await _pump(tester, _discussion(reviews));
    await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
    await tester.pumpAndSettle();
    expect(find.text(_en.authReasonReply), findsOneWidget);
    await tester.tap(find.text('sign me in'));
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode!.hasFocus, isTrue);
    await tester.enterText(find.byType(TextField), 'Yes');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(reviews.sent, ['reply']);
  });

  testWidgets('sending to a friend asks first', (tester) async {
    await _pump(tester, _discussion(_Reviews()));
    await tester.tap(find.byKey(const ValueKey('discussion-send')));
    await tester.pumpAndSettle();
    expect(find.text(_en.authReasonShare), findsOneWidget);
  });

  testWidgets('a profile says it is for members', (tester) async {
    await _pump(tester, const ProfileScreen(userId: 7));
    expect(find.text(_en.authProfilesTitle), findsOneWidget);
    await tester.tap(find.text(_en.authSignIn));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(_en.authReasonPeople), findsOneWidget);
  });
}
