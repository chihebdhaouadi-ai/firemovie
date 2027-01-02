import 'dart:async';
import 'dart:convert';

import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/api_review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/data/take_actions_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/film_reviews/presentation/widgets/take_form.dart';
import 'package:film_wise_mobile/features/find/data/api_client.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list_repository.dart';
import 'package:film_wise_mobile/features/profile/data/challenge_repository.dart';
import 'package:film_wise_mobile/features/social/data/social_models.dart';
import 'package:film_wise_mobile/features/social/data/social_repository.dart';
import 'package:film_wise_mobile/features/social/views/notices/notice_bell.dart';
import 'package:film_wise_mobile/features/social/views/notices/notice_card.dart';
import 'package:film_wise_mobile/features/social/views/notices/notice_coming.dart';
import 'package:film_wise_mobile/features/social/views/notices/notice_copy.dart';
import 'package:film_wise_mobile/features/social/views/notices/notice_face.dart';
import 'package:film_wise_mobile/features/social/views/notices/notification_settings.dart';
import 'package:film_wise_mobile/features/social/views/notifications_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';

import 'notice_samples.dart';

final _en = lookupAppLocalizations(const Locale('en'));
const _json = {'content-type': 'application/json; charset=utf-8'};
const _list = '/api/social/notifications';

class _Actions extends Mock implements TakeActionsRepository {}

/// The server: the cards it has, and every call made to it.
class _Server {
  _Server(this.cards, {this.wait});

  List<Map<String, dynamic>> cards;

  /// The list is not answered before this is.
  Completer<void>? wait;
  final calls = <String>[];
  final bodies = <String, Object?>{};

  /// Paths that answer with an error, and its code.
  final broken = <String, String>{};
  Map<String, bool> switches = {
    'friends': true,
    'answers': true,
    'common': true,
    'challenges': true,
    'chats': true,
    'me': true,
    'film_match': false,
  };

  late final client = MockClient((request) async {
    final path = request.url.path;
    calls.add('${request.method} $path');
    if (request.body.isNotEmpty) bodies[path] = jsonDecode(request.body);
    if (path == _list) await wait?.future;
    if (broken[path] case final code?) {
      return http.Response(jsonEncode({'detail': '-', 'code': code}), 404,
          headers: _json);
    }
    final Object? answer = switch (path) {
      _list => {
          'unread_count': cards.where((card) => card['read'] != true).length,
          'results': cards,
        },
      '$_list/settings' => switches = {
          ...switches,
          if (request.method == 'PATCH')
            ...(jsonDecode(request.body) as Map).cast<String, bool>(),
        },
      _ when path.contains('/comments/') => {
          'id': 90,
          'author_id': 1,
          'author_name': 'me',
          'author': person(omar),
          'body': 'x',
          'created_at': '2027-01-01T10:00:00Z',
        },
      _ when path.startsWith('/api/challenges/') => {
          'key': 'godfather',
          'name': 'The Godfather',
          'total': 3,
          'watched': 0,
          'joined': true,
          'films': <Object>[],
        },
      _ when path.contains('/poll/') => {
          'id': 70,
          'film_id': '',
          'author_id': 4,
          'author_name': 'Lina',
          'tag': 'poll',
          'body': '',
          'created_at': '2027-01-01T10:00:00Z',
        },
      _ => null,
    };
    return answer == null
        ? http.Response('', 204)
        : http.Response.bytes(utf8.encode(jsonEncode(answer)), 200,
            headers: _json);
  });

  ApiClient get api => ApiClient(httpClient: client);
}

Widget _app(Widget home, {Locale? locale, bool dark = true}) => MaterialApp(
      theme: (dark ? AppTheme.dark() : AppTheme.light())
          .copyWith(platform: TargetPlatform.iOS),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );

Future<_Server> _pump(
  WidgetTester tester,
  List<Map<String, dynamic>> cards, {
  Size size = const Size(390, 3000),
  Locale? locale,
  bool dark = true,
  Completer<void>? wait,
  TakeActionsRepository? takes,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final before = AppPalette.current;
  AppPalette.current = AppThemeMode.paletteFor(
      dark ? ThemeMode.dark : ThemeMode.light, Brightness.dark);
  addTearDown(() => AppPalette.current = before);
  final server = _Server(cards, wait: wait);
  await tester.pumpWidget(_app(
    locale: locale,
    dark: dark,
    NotificationsScreen(
      repository: SocialRepository(client: server.api),
      challenges: ChallengeRepository(client: server.api),
      reviews: ApiReviewRepository(client: server.api),
      lists: ApiMovieListRepository(client: server.api),
      takes: takes,
      onOpenUser: (_) {},
      onOpenTake: (_, __) {},
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(seconds: 2));
  return server;
}

/// Pictures such as the popcorn go on moving, so nothing here waits for
/// stillness.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

/// Takes the page away, with its clock.
Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 8));
}

Finder _card(int id) => find.byKey(ValueKey('notification-$id'));
Finder _act(int id) => find.byKey(ValueKey('notice-act-$id'));
Finder _done(int id) => find.byKey(ValueKey('notice-done-$id'));

void main() {
  group('words', () {
    test('every kind the server sends has a sample here', () {
      final kinds = {for (final card in everyCard) card['kind']};
      expect({for (final kind in NotificationKind.values) kind.apiValue},
          {...kinds, NotificationKind.bucketShaky.apiValue});
    });

    test('every card says something in every language', () {
      for (final locale in AppLocalizations.supportedLocales) {
        final l10n = lookupAppLocalizations(locale);
        for (final json in [...everyCard, pollCard]) {
          final item = NotificationItem.fromJson(json)!;
          final copy = noticeCopy(l10n, item);
          final reason = '$locale ${item.kind}';
          expect(copy.title, isNotEmpty, reason: reason);
          expect(copy.title, isNot(contains('{')), reason: reason);
          expect(copy.body, isNot(contains('{')), reason: reason);
          // No full stop after a title of one sentence.
          if (item.kind != NotificationKind.oppositeFeeling) {
            expect(copy.title, isNot(matches(RegExp(r'[^.]\.$'))),
                reason: reason);
          }
          if (copy.act != null) expect(copy.label, isNotEmpty, reason: reason);
          // Whoever did it is named, except beside the answer itself.
          if (item.actor case final actor?
              when item.kind != NotificationKind.firstAnswer &&
                  item.kind != NotificationKind.challengeLastOne) {
            expect(copy.title, contains(actor.username), reason: reason);
          }
        }
      }
    });

    test('one, two and many people', () {
      NotificationItem likes(List<SocialUser> people, int count) =>
          NotificationItem.fromJson(cardJson(1, 'take_likes',
              by: people.first,
              people: people,
              more: {'take': takeJson(), 'people_count': count}))!;
      expect(noticeWho(_en, likes([lina], 1)), 'Lina');
      expect(noticeWho(_en, likes([lina, omar], 2)), 'Lina and Omar');
      expect(noticeWho(_en, likes([lina, omar, sara], 5)), 'Lina and 4 others');
    });

    test('a card whose subject is gone is left out', () {
      expect(NotificationItem.fromJson(cardJson(1, 'take_likes')), isNull);
      expect(NotificationItem.fromJson(cardJson(1, 'list_saves')), isNull);
      expect(NotificationItem.fromJson(cardJson(1, 'released')), isNull);
      expect(NotificationItem.fromJson(cardJson(1, 'tomorrow')), isNull);
    });

    test('names stand out, the longer one first', () {
      final spans = strongNames('Sara K and Sara liked it', ['Sara', 'Sara K']);
      expect([
        for (final span in spans.cast<TextSpan>())
          (span.text, span.style?.fontWeight)
      ], [
        ('Sara K', FontWeight.w600),
        (' and ', null),
        ('Sara', FontWeight.w600),
        (' liked it', null),
      ]);
    });

    test('a name stands out as a word, not inside another', () {
      String marked(String text, List<String> names) => [
            for (final span in strongNames(text, names).cast<TextSpan>())
              span.style == null ? span.text : '[${span.text}]',
          ].join();
      expect(marked('ed liked your take on Jaws', ['ed', 'ed', 'Jaws']),
          '[ed] liked your take on [Jaws]');
      // Where the language puts it inside one, it is found there, once.
      expect(marked('Saras Liste: Saras Filme', ['Sara']),
          '[Sara]s Liste: Saras Filme');
      expect(
          marked('SaraさんがHeatを見ました', ['Sara', 'Heat']), '[Sara]さんが[Heat]を見ました');
      expect(marked('Никто', ['Sara']), 'Никто');
    });
  });

  group('every card fits', () {
    for (final (size, dark, locale) in const [
      (Size(320, 15000), true, Locale('de')),
      (Size(390, 15000), false, Locale('fr')),
      (Size(390, 15000), true, Locale('ar')),
      (Size(1300, 15000), true, Locale('ru')),
      (Size(1300, 15000), false, Locale('en')),
    ]) {
      testWidgets('at ${size.width} in $locale', (tester) async {
        // Anything that runs over its place fails the test by itself.
        await _pump(tester, [...everyCard, pollCard],
            size: size, dark: dark, locale: locale);
        expect(find.byType(NoticeCard), findsNWidgets(everyCard.length + 1));
        await _close(tester);
      });
    }

    testWidgets('with very large letters', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pump(tester, everyCard, size: const Size(390, 30000));
      expect(find.byType(NoticeCard), findsNWidgets(everyCard.length));
      await _close(tester);
    });
  });

  group('answered on the card', () {
    testWidgets('following back', (tester) async {
      final server = await _pump(tester, [everyCard[0]]);
      await tester.tap(_act(1));
      await _settle(tester);
      expect(
          server.calls, contains('POST /api/social/friend-requests/5/accept'));
      expect(tester.widget<Text>(_done(1)).data, _en.notificationsNowFriends);
      expect(_act(1), findsNothing);
      await _close(tester);
    });

    testWidgets('a recommended film goes on To Watch and the friend knows',
        (tester) async {
      final server = await _pump(tester, [everyCard[2]]);
      await tester.tap(_act(3));
      await _settle(tester);
      expect(server.calls, contains('POST $_list/3/keep'));
      expect(tester.widget<Text>(_done(3)).data, _en.noticeKeptTold('Sara'));
      // Done is read as well.
      expect(server.calls, contains('POST $_list/3/read'));
      await _close(tester);
    });

    testWidgets('joining a challenge', (tester) async {
      final card = everyCard.singleWhere((card) => card['kind'] == 'challenge');
      final server = await _pump(tester, [card]);
      await tester.tap(_act(33));
      await _settle(tester);
      expect(server.calls, contains('POST /api/challenges/godfather/join/'));
      expect(tester.widget<Text>(_done(33)).data, _en.noticeYouAreIn);
      await _close(tester);
    });

    testWidgets('a poll turns into its result', (tester) async {
      final server = await _pump(tester, [pollCard]);
      expect(find.text('50%'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('notice-option-2')));
      await _settle(tester);
      expect(server.bodies['/api/takes/takes/70/poll/'], {'option_id': 2});
      // Two votes each now.
      expect(find.text('50%'), findsNWidgets(2));
      await _close(tester);
    });

    testWidgets('a vote that fails is taken back', (tester) async {
      final server = await _pump(tester, [pollCard]);
      server.broken['/api/takes/takes/70/poll/'] = 'server';
      await tester.tap(find.byKey(const ValueKey('notice-option-2')));
      await _settle(tester);
      expect(find.text('50%'), findsNothing);
      expect(find.text(_en.friendActionFailed), findsOneWidget);
      await _close(tester);
    });

    testWidgets('a comment is answered without leaving', (tester) async {
      final card =
          everyCard.singleWhere((card) => card['kind'] == 'comment_reply');
      final server = await _pump(tester, [card], size: const Size(390, 844));
      await tester.tap(_act(13));
      await _settle(tester);
      expect(find.byKey(const ValueKey('notice-reply')), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Told you.');
      // The button comes up once there is something to send.
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('notice-reply-send')));
      await _settle(tester);
      expect(server.bodies['/api/takes/takes/70/comments/'],
          containsPair('body', 'Told you.'));
      expect(server.bodies['/api/takes/takes/70/comments/'],
          containsPair('parent_id', 5));
      expect(find.byKey(const ValueKey('notice-reply')), findsNothing);
      // The answer stands under what it answers.
      expect(find.text('Told you.'), findsOneWidget);
      expect(tester.widget<Text>(_done(13)).data, _en.noticeYouReplied);
      await _close(tester);
    });

    testWidgets('words that give it away are shown when asked for',
        (tester) async {
      await _pump(
          tester,
          [
            cardJson(13, 'comment_reply', more: {
              'take': takeJson(spoiler: true),
              ...wordsJson('He dies.', spoiler: true),
            }),
          ],
          size: const Size(390, 844));
      await tester.tap(_act(13));
      await _settle(tester);
      expect(find.textContaining('He dies'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('notice-reply-uncover')));
      await _settle(tester);
      expect(find.text('He dies.'), findsOneWidget);
      await _close(tester);
    });

    testWidgets('an answer that does not go out stays, and the sheet says why',
        (tester) async {
      final card =
          everyCard.singleWhere((card) => card['kind'] == 'comment_reply');
      final server = await _pump(tester, [card], size: const Size(390, 844));
      server.broken['/api/takes/takes/70/comments/'] = 'server_error';
      await tester.tap(_act(13));
      await _settle(tester);
      await tester.enterText(find.byType(TextField), 'Told you.');
      // The button comes up once there is something to send.
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('notice-reply-send')));
      await _settle(tester);
      final sheet = find.byKey(const ValueKey('notice-reply'));
      expect(
          find.descendant(
              of: sheet, matching: find.text(_en.reviewCommentFailed)),
          findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text('Told you.')),
          findsOneWidget);
      await _close(tester);
    });

    testWidgets('Edit opens the editor, or the take once its hour is over',
        (tester) async {
      final actions = _Actions();
      Take take(Duration age) => Take(
            id: 70,
            authorId: 1,
            authorName: 'me',
            isMine: true,
            reaction: null,
            body: 'The sand is the main character.',
            votes: const {},
            myVotes: const {},
            commentCount: 0,
            isMostHelpful: false,
            createdAt: DateTime.now().subtract(age),
          );
      void answer(Duration age) =>
          when(() => actions.fetchTake(70)).thenAnswer((_) async =>
              FeedItem(film: const Film(imdbId: 'tt1160419'), take: take(age)));
      answer(const Duration(hours: 23, minutes: 20));
      final card =
          everyCard.singleWhere((card) => card['kind'] == 'edit_closing');
      await _pump(tester, [card], size: const Size(390, 844), takes: actions);
      await tester.tap(_act(55));
      await _settle(tester);
      expect(find.byType(TakeForm), findsOneWidget);
      await _close(tester);

      answer(const Duration(hours: 25));
      await _pump(tester, [card], size: const Size(390, 844), takes: actions);
      await tester.tap(_act(55));
      await _settle(tester);
      expect(find.byType(TakeForm), findsNothing);
      await _close(tester);
    });

    testWidgets('a comment on a list is answered there', (tester) async {
      final card =
          everyCard.singleWhere((card) => card['kind'] == 'list_comment');
      final server = await _pump(tester, [card], size: const Size(390, 844));
      await tester.tap(_act(24));
      await _settle(tester);
      await tester.enterText(find.byType(TextField), 'Next time.');
      // The button comes up once there is something to send.
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('notice-reply-send')));
      await _settle(tester);
      expect(server.calls, contains('POST /api/movie-lists/9/comments/'));
      await _close(tester);
    });
  });

  group('taking a card off', () {
    testWidgets('pushed aside it goes, and Undo brings it back',
        (tester) async {
      final server = await _pump(tester, [everyCard[4], everyCard[5]]);
      await tester.drag(_card(5), const Offset(-320, 0));
      await _settle(tester);
      expect(_card(5), findsNothing);
      await tester.tap(find.text(_en.notificationsUndo));
      await _settle(tester);
      expect(_card(5), findsOneWidget);
      expect(server.calls, isNot(contains('DELETE $_list/5')));

      await tester.drag(_card(5), const Offset(-320, 0));
      await _settle(tester);
      await tester.pump(const Duration(seconds: 6));
      await _settle(tester);
      expect(server.calls, contains('DELETE $_list/5'));
      await _close(tester);
    });

    testWidgets('No thanks to a challenge is told to the server',
        (tester) async {
      final card = everyCard.singleWhere((card) => card['kind'] == 'challenge');
      final server = await _pump(tester, [card]);
      await tester.tap(find.byKey(const ValueKey('notice-decline-33')));
      await _settle(tester);
      await tester.pump(const Duration(seconds: 6));
      await _settle(tester);
      expect(
          server.calls, contains('DELETE /api/challenges/godfather/invite/'));
      expect(server.calls, contains('DELETE $_list/33'));
      // Nothing is left, and the page says so.
      expect(find.text(_en.notificationsEmptyHint), findsOneWidget);
      await _close(tester);
    });

    testWidgets('held, it offers to be quieter', (tester) async {
      final server = await _pump(tester, [everyCard[9]]);
      await tester.longPress(find.byKey(const ValueKey('notice-open-10')));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('notice-menu-fewer')));
      await _settle(tester);
      expect(server.bodies['$_list/settings'], {'answers': false});
      expect(
          find.text(_en.noticeQuietNow(_en.noticeSetAnswers)), findsOneWidget);
      await _close(tester);
    });

    testWidgets('one with a clock goes when its time is up', (tester) async {
      final soon = cardJson(70, 'edit_closing',
          by: null,
          left: const Duration(milliseconds: 1),
          more: {'take': takeJson(), 'film': filmJson('tt1', 'Dune')});
      await _pump(tester, [soon, everyCard[4]]);
      expect(_card(70), findsOneWidget);
      await tester.pump(const Duration(minutes: 1));
      await _settle(tester);
      expect(_card(70), findsNothing);
      expect(_card(5), findsOneWidget);
      await _close(tester);
    });
  });

  group('while it loads', () {
    for (final (size, letters, locale) in const [
      (Size(390, 1400), 1.0, Locale('en')),
      (Size(320, 1400), 1.0, Locale('de')),
      (Size(390, 2400), 2.0, Locale('fr')),
      (Size(390, 1400), 1.0, Locale('ar')),
      (Size(1300, 1400), 1.0, Locale('en')),
    ]) {
      testWidgets(
          'shapes stand where the cards will, at ${size.width} in $locale, '
          'letters x$letters', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = letters;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final wait = Completer<void>();
        await _pump(tester, everyCard, size: size, locale: locale, wait: wait);
        expect(find.byType(NoticeCard), findsNothing);
        final shape =
            tester.getRect(find.byKey(const ValueKey('notice-coming-0')));
        wait.complete();
        await _settle(tester);
        expect(find.byType(NoticesComing), findsNothing);
        final card = tester.getRect(find.byType(NoticeCard).first);
        expect(card.top, closeTo(shape.top, .5));
        expect(card.left, shape.left);
        expect(card.width, shape.width);
        await _close(tester);
      });
    }

    testWidgets('the cards fade in on the grounds that were there',
        (tester) async {
      final wait = Completer<void>();
      await _pump(tester, [cardJson(1, 'friend_accepted')], wait: wait);
      wait.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final ground = find.descendant(
          of: find.byType(NoticeLanding), matching: find.byType(DecoratedBox));
      final onItsWay = ground.evaluate().length;
      await _settle(tester);
      expect(ground.evaluate().length, onItsWay - 1);
      await _close(tester);
    });
  });

  group('a card that is there stays as it is', () {
    double seen(WidgetTester tester, int id) => tester
        .widget<FadeTransition>(find
            .ancestor(of: _card(id), matching: find.byType(FadeTransition))
            .first)
        .opacity
        .value;

    testWidgets('when a new one comes in above it', (tester) async {
      final old = [
        for (var id = 1; id < 5; id++) cardJson(id, 'friend_accepted'),
      ];
      final server = await _pump(tester, old, size: const Size(390, 844));
      final before = tester.state(find
          .ancestor(of: _card(2), matching: find.byType(NoticeLanding))
          .first);
      server.cards = [cardJson(9, 'friend_accepted'), ...old];
      await tester.fling(find.byKey(const ValueKey('notifications-list')),
          const Offset(0, 320), 1200);
      for (var i = 0; i < 40 && _card(9).evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(_card(9), findsOneWidget);
      expect(seen(tester, 2), 1);
      expect(
          tester.state(find
              .ancestor(of: _card(2), matching: find.byType(NoticeLanding))
              .first),
          same(before));
      await _close(tester);
    });

    testWidgets('when it is scrolled back to', (tester) async {
      await _pump(tester, everyCard, size: const Size(390, 844));
      final first = everyCard.first['id'] as int;
      final list = find.byKey(const ValueKey('notifications-list'));
      await tester.drag(list, const Offset(0, -3000));
      await tester.pump();
      expect(_card(first), findsNothing);
      await tester.drag(list, const Offset(0, 3000));
      await tester.pump();
      expect(seen(tester, first), 1);
      await _close(tester);
    });
  });

  group('pulled down', () {
    Future<void> pull(WidgetTester tester) async {
      await tester.fling(find.byKey(const ValueKey('notifications-list')),
          const Offset(0, 320), 1200);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
    }

    testWidgets('the cards stay, and what is new comes in on top',
        (tester) async {
      final old = cardJson(1, 'friend_accepted');
      final server = await _pump(tester, [old], size: const Size(390, 844));
      server
        ..wait = Completer<void>()
        ..cards = [cardJson(2, 'friend_accepted'), old];
      await pull(tester);
      expect(_card(1), findsOneWidget);
      expect(find.byType(NoticesComing), findsNothing);
      server.wait!.complete();
      await _settle(tester);
      expect(
          tester.getRect(_card(2)).top, lessThan(tester.getRect(_card(1)).top));
      await _close(tester);
    });

    testWidgets('without the server the cards stay, and it says so',
        (tester) async {
      final server = await _pump(tester, [cardJson(1, 'friend_accepted')],
          size: const Size(390, 844));
      server.broken[_list] = 'server_error';
      await pull(tester);
      await _settle(tester);
      expect(_card(1), findsOneWidget);
      expect(find.text(_en.notificationsFailed), findsOneWidget);
      await _close(tester);
    });

    testWidgets('Undo still brings back what was pushed aside before',
        (tester) async {
      final server = await _pump(
          tester, [cardJson(1, 'friend_accepted'), cardJson(2, 'find_people')],
          size: const Size(390, 844));
      await tester.drag(_card(1), const Offset(-300, 0));
      await _settle(tester);
      expect(_card(1), findsNothing);
      server.calls.clear();
      await pull(tester);
      await tester.pump(const Duration(milliseconds: 400));
      expect(server.calls, contains('GET $_list'));
      expect(_card(1), findsNothing);
      await tester.tap(find.text(_en.notificationsUndo));
      await _settle(tester);
      expect(_card(1), findsOneWidget);
      await _close(tester);
    });
  });

  testWidgets('the open part stays when its last card goes', (tester) async {
    await _pump(
        tester,
        [
          cardJson(1, 'friend_accepted'),
          cardJson(2, 'find_people', more: {'read': true}),
        ],
        size: const Size(390, 844));
    final friends = find.byKey(const ValueKey('notifications-part-friends'));
    await tester.tap(friends);
    await _settle(tester);
    expect(
        find.descendant(of: friends, matching: find.text('1')), findsOneWidget);
    await tester.drag(_card(1), const Offset(-300, 0));
    await _settle(tester);
    // The number goes with the card, not with the toast.
    expect(
        find.descendant(of: friends, matching: find.text('1')), findsNothing);
    await _close(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a face whose photo does not come has its letter on a ground',
      (tester) async {
    Color? ground() => (tester
            .widget<Container>(find
                .ancestor(of: find.text('O'), matching: find.byType(Container))
                .first)
            .decoration as BoxDecoration?)
        ?.color;
    await tester.pumpWidget(
        _app(const Center(child: NoticeFace(name: 'omar', size: 24))));
    final without = ground();
    expect(without, isNotNull);
    await tester.pumpWidget(_app(const Center(
        child: NoticeFace(
            name: 'omar', size: 24, url: 'https://x.org/omar.jpg'))));
    await tester.pump(const Duration(seconds: 1));
    expect(ground(), without);
  });

  testWidgets('words keep their own direction on an Arabic page',
      (tester) async {
    await _pump(
        tester,
        [
          cardJson(1, 'comment_reply',
              more: {'take': takeJson(), ...wordsJson('Told you.')}),
          cardJson(2, 'comment_reply',
              more: {'take': takeJson(), ...wordsJson('قلت لك.')}),
        ],
        locale: const Locale('ar'));
    final ar = lookupAppLocalizations(const Locale('ar'));
    TextDirection? of(String words) =>
        tester.widget<Text>(find.text(ar.reviewQuote(words))).textDirection;
    expect(of('Told you.'), TextDirection.ltr);
    expect(of('قلت لك.'), TextDirection.rtl);
    await _close(tester);
  });

  testWidgets('spoilers stay covered', (tester) async {
    await _pump(tester, [
      cardJson(1, 'take_comment', more: {
        'take': takeJson(spoiler: true),
        ...wordsJson('He dies.', spoiler: true),
      }),
    ]);
    expect(find.textContaining('He dies'), findsNothing);
    expect(find.text(_en.spoilerAlert), findsOneWidget);
    await _close(tester);
  });

  group('the switches', () {
    testWidgets('turn at once and are saved by name', (tester) async {
      final server =
          await _pump(tester, [everyCard[4]], size: const Size(390, 1400));
      await tester.tap(find.byKey(const Key('notifications-settings')));
      await _settle(tester);
      bool on(String name) => tester
          .widget<NoticeSwitch>(find.byKey(ValueKey('notice-switch-$name')))
          .on;
      expect(on('chats'), isTrue);
      expect(on('film_match'), isFalse);
      await tester.tap(find.byKey(const ValueKey('notice-switch-film_match')));
      await _settle(tester);
      expect(on('film_match'), isTrue);
      expect(server.switches['film_match'], isTrue);

      server.broken['$_list/settings'] = 'server';
      await tester.tap(find.byKey(const ValueKey('notice-switch-me')));
      await _settle(tester);
      // It could not be saved, so it turned back, and the sheet says so.
      expect(on('me'), isTrue);
      expect(
          find.descendant(
              of: find.byKey(const ValueKey('notification-settings')),
              matching: find.text(_en.profileSaveFailed)),
          findsOneWidget);
      await _close(tester);
    });
  });

  testWidgets('the bell rings when the number goes up, not down',
      (tester) async {
    Widget bell(int count) => _app(
        Center(child: BellSwing(count: count, child: const Icon(Icons.abc))));
    double turned() => tester
        .widget<Transform>(find.descendant(
            of: find.byType(BellSwing), matching: find.byType(Transform)))
        .transform
        .storage[1]
        .abs();
    await tester.pumpWidget(bell(1));
    await tester.pumpWidget(bell(2));
    await tester.pump(const Duration(milliseconds: 90));
    expect(turned(), greaterThan(.1));
    await tester.pump(const Duration(seconds: 2));
    expect(turned(), lessThan(.001));
    await tester.pumpWidget(bell(0));
    await tester.pump(const Duration(milliseconds: 90));
    expect(turned(), lessThan(.001));
  });
}
