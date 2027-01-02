import 'package:film_wise_mobile/core/auth/auth_cubit.dart';
import 'package:film_wise_mobile/core/auth/auth_token_store.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/messaging/data/messaging_models.dart';
import 'package:film_wise_mobile/features/messaging/data/messaging_repository.dart';
import 'package:film_wise_mobile/features/messaging/views/chat_drafts.dart';
import 'package:film_wise_mobile/features/messaging/views/chat_screen.dart';
import 'package:film_wise_mobile/features/profile/data/profile_models.dart';
import 'package:film_wise_mobile/features/profile/data/profile_repository.dart';
import 'package:film_wise_mobile/features/social/data/social_models.dart';
import 'package:film_wise_mobile/features/social/data/social_repository.dart';
import 'package:film_wise_mobile/features/social/views/notices/notice_host.dart';
import 'package:film_wise_mobile/features/social/views/notices/notice_leads.dart';
import 'package:film_wise_mobile/features/social/views/notices/notice_copy.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/realtime/fake_realtime.dart';
import 'notice_samples.dart';

final _en = lookupAppLocalizations(const Locale('en'));
const _me = ChatUser(id: 1, username: 'me');
const _omar = ChatUser(id: 3, username: 'Omar');
const _lina = ChatUser(id: 4, username: 'Lina');

/// Everything a card can be asked for, without a server.
class _Social extends Fake implements SocialRepository {
  final cards = <int, Map<String, dynamic>>{};
  final done = <String>[];
  NotificationSwitches switches = const NotificationSwitches();

  @override
  Future<NotificationItem?> notification(int id) async =>
      cards[id] == null ? null : NotificationItem.fromJson(cards[id]!);

  @override
  Future<NotificationSwitches> notificationSwitches() async => switches;

  @override
  Future<void> keepFilm(int id) async => done.add('keep $id');

  @override
  Future<void> markNotificationRead(int id) async => done.add('read $id');
}

class _Profile extends Fake implements ProfileRepository {
  @override
  Future<UserProfile> fetchMe() async => const UserProfile(
      id: 1, username: 'me', watched: 0, watchlist: 0, reviews: 0);
}

Conversation _chat({
  int id = 7,
  ConversationKind kind = ConversationKind.direct,
  String title = 'Omar',
  ChatMessage? last,
  bool muted = false,
  GroupVoteState? vote,
}) =>
    Conversation(
      id: id,
      kind: kind,
      title: title,
      members: const [_me, _omar, _lina],
      updatedAt: DateTime(2027),
      lastMessage: last,
      muted: muted,
      vote: vote,
    );

ChatMessage _message(
  String body, {
  MessageKind kind = MessageKind.text,
  ChatUser by = _omar,
  String? event,
  String? target,
  ChatPoll? poll,
}) =>
    ChatMessage(
      id: 1,
      body: body,
      sender: by,
      createdAt: DateTime(2027),
      kind: kind,
      event: event,
      eventTarget: target,
      poll: poll,
    );

void main() {
  late _Social social;
  late FakeMessagingRepository chats;
  late FakeRealtime live;
  final navigator = GlobalKey<NavigatorState>();

  Future<void> pump(WidgetTester tester,
      {List<Conversation> conversations = const []}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    social = _Social();
    chats = FakeMessagingRepository(me: _me, conversations: conversations);
    live = FakeRealtime();
    NotificationSwitches.current.value = null;
    NoticeHost.chats.value = const [];
    final store = InMemoryAuthTokenStore()..write('tok');
    final auth = AuthCubit(store: store);
    await auth.restore();
    live.service.start();
    await tester.pump();
    live.last
      ..open()
      ..accept(1);
    await tester.pumpWidget(BlocProvider.value(
      value: auth,
      child: MaterialApp(
        navigatorKey: navigator,
        theme: AppTheme.dark().copyWith(platform: TargetPlatform.iOS),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => NoticeHost(
          navigatorKey: navigator,
          social: social,
          messaging: chats,
          profile: _Profile(),
          realtime: live.service,
          child: child!,
        ),
        home: const Scaffold(body: Text('Explore')),
      ),
    ));
    await tester.pump();
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> hear(WidgetTester tester, String event,
      [Map<String, dynamic> data = const {}]) async {
    live.last.event(event, data);
    await settle(tester);
  }

  Future<void> close(WidgetTester tester) async {
    live.service.stop();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  }

  final banner = find.byKey(const ValueKey('notice-banner'));
  Finder says(String text) => find.descendant(
      of: banner, matching: find.text(text, findRichText: true));

  group('cards', () {
    testWidgets('a loud one comes down, and goes by itself', (tester) async {
      await pump(tester);
      social.cards[4] = everyCard[3];
      await hear(tester, 'notification.created', {'id': 4, 'loud': true});
      expect(says(_en.noticeSentTake('Omar', 'Dune')), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await settle(tester);
      expect(banner, findsNothing);
      await close(tester);
    });

    testWidgets('a quiet one, or one from an older server, does not',
        (tester) async {
      await pump(tester);
      social.cards[4] = everyCard[3];
      await hear(tester, 'notification.created', {'id': 4, 'loud': false});
      await hear(tester, 'notification.created', {'id': 4});
      // Gone again before it could be read.
      await hear(tester, 'notification.created', {'id': 5, 'loud': true});
      expect(banner, findsNothing);
      await close(tester);
    });

    testWidgets('a film is added from the banner, which says so',
        (tester) async {
      await pump(tester);
      social.cards[3] = everyCard[2];
      await hear(tester, 'notification.created', {'id': 3, 'loud': true});
      await tester.tap(find.byKey(const ValueKey('notice-banner-act')));
      await settle(tester);
      expect(social.done, containsAll(['keep 3', 'read 3']));
      expect(says(_en.noticeKeptTold('Sara')), findsOneWidget);
      // Not away from the page.
      expect(find.text('Explore'), findsOneWidget);
      await close(tester);
    });

    testWidgets('a mouse holds it by pointing at it, not by resting there',
        (tester) async {
      await pump(tester);
      social.cards[4] = everyCard[3];
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      const there = Offset(195, 40);
      await mouse.addPointer(location: there);
      await hear(tester, 'notification.created', {'id': 4, 'loud': true});
      expect(tester.getRect(banner).contains(there), isTrue);
      await tester.pump(const Duration(seconds: 6));
      await settle(tester);
      expect(banner, findsNothing);

      await hear(tester, 'notification.created', {'id': 4, 'loud': true});
      await mouse.moveTo(there + const Offset(6, 0));
      await tester.pump(const Duration(seconds: 20));
      await settle(tester);
      expect(banner, findsOneWidget);
      await mouse.moveTo(const Offset(195, 700));
      await tester.pump(const Duration(seconds: 6));
      await settle(tester);
      expect(banner, findsNothing);
      await close(tester);
    });

    testWidgets('answered with a mouse on it, it still goes', (tester) async {
      await pump(tester);
      social.cards[3] = everyCard[2];
      await hear(tester, 'notification.created', {'id': 3, 'loud': true});
      final button =
          tester.getCenter(find.byKey(const ValueKey('notice-banner-act')));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(195, 700));
      await mouse.moveTo(button);
      await mouse.down(button);
      await mouse.up();
      await settle(tester);
      expect(says(_en.noticeKeptTold('Sara')), findsOneWidget);
      await mouse.moveTo(button + const Offset(2, 0));
      await tester.pump(const Duration(milliseconds: 2200));
      await settle(tester);
      expect(banner, findsNothing);
      await close(tester);
    });

    testWidgets('pushed up, it is gone', (tester) async {
      await pump(tester);
      social.cards[4] = everyCard[3];
      await hear(tester, 'notification.created', {'id': 4, 'loud': true});
      await tester.drag(banner, const Offset(0, -80));
      await settle(tester);
      expect(banner, findsNothing);
      await close(tester);
    });

    testWidgets('one after the other', (tester) async {
      await pump(tester);
      social.cards
        ..[4] = everyCard[3]
        ..[5] = everyCard[4];
      await hear(tester, 'notification.created', {'id': 4, 'loud': true});
      await hear(tester, 'notification.created', {'id': 5, 'loud': true});
      expect(says(_en.noticeSentTake('Omar', 'Dune')), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await settle(tester);
      expect(says(_en.noticeWatchedYours('Sara', 'Heat')), findsOneWidget);
      await close(tester);
    });
  });

  group('chats', () {
    final sent = {'conversation': 7, 'message': 1, 'sender': 3};

    testWidgets('a message, and a second one on the same banner',
        (tester) async {
      await pump(tester,
          conversations: [_chat(last: _message('Are we still on?'))]);
      await hear(tester, 'message.created', sent);
      expect(says('Omar'), findsOneWidget);
      expect(says('Are we still on?'), findsOneWidget);
      await hear(tester, 'message.created', sent);
      expect(says(_en.noticeNewMessages(2)), findsOneWidget);
      await close(tester);
    });

    testWidgets('nothing for a muted chat, for my own words, or switched off',
        (tester) async {
      await pump(tester,
          conversations: [_chat(last: _message('Hi'), muted: true)]);
      await hear(tester, 'message.created', sent);
      expect(banner, findsNothing);
      await close(tester);

      await pump(tester, conversations: [_chat(last: _message('Hi'))]);
      await hear(tester, 'message.created', {...sent, 'sender': 1});
      expect(banner, findsNothing);
      social.switches = const NotificationSwitches(chats: false);
      await hear(tester, 'message.created', sent);
      expect(banner, findsNothing);
      await close(tester);
    });

    testWidgets('a new group says who made it', (tester) async {
      await pump(tester, conversations: [
        _chat(kind: ConversationKind.group, title: 'Film club'),
      ]);
      await hear(tester, 'conversation.created', {'conversation': 7, 'by': 3});
      expect(says(_en.noticeAddedYou('Omar', 'Film club')), findsOneWidget);
      expect(says('Omar, Lina'), findsOneWidget);
      await close(tester);
    });

    testWidgets('who reacted, and how', (tester) async {
      await pump(tester,
          conversations: [_chat(last: _message('Alien.', by: _me))]);
      await hear(tester, 'message.reacted',
          {'conversation': 7, 'message': 1, 'user': 3, 'emoji': '🔥'});
      expect(says(_en.noticeReacted('Omar')), findsOneWidget);
      expect(says('🔥 Alien.'), findsOneWidget);
      await close(tester);
    });

    testWidgets('an hour before a vote closes, once', (tester) async {
      await pump(tester);
      NoticeHost.chats.value = [
        _chat(
          kind: ConversationKind.group,
          title: 'Film club',
          vote: GroupVoteState(
            stage: GroupVoteStage.keep,
            startedById: 3,
            endsAt: DateTime.now().add(const Duration(minutes: 90)),
          ),
        ),
      ];
      await tester.pump(const Duration(minutes: 20));
      expect(banner, findsNothing);
      await tester.pump(const Duration(minutes: 11));
      await settle(tester);
      expect(says(_en.noticeHourToVote), findsOneWidget);
      expect(says(_en.noticeShouldStay('Film club')), findsOneWidget);
      await close(tester);
    });

    test('what each line in a group says', () {
      ({
        String title,
        List<String> names,
        String body,
        String said,
        String? label
      })? news(ChatMessage message,
              {ConversationKind kind = ConversationKind.group}) =>
          chatNews(_en, _chat(kind: kind, title: 'Film club'), message, _me.id);
      ChatMessage line(String event, [String? target]) =>
          _message('', kind: MessageKind.system, event: event, target: target);

      expect(
          news(_message('I vote for Alien.'))!.body, 'Omar: I vote for Alien.');
      expect(news(line('added', 'me'))!.title,
          _en.noticeAddedYou('Omar', 'Film club'));
      expect(news(line('added', 'Lina')), isNull);
      expect(
          news(line('vote_started'))!.title, _en.noticeShouldStay('Film club'));
      expect(news(line('vote_keep'))!.title, _en.noticeWhoOwns('Film club'));
      expect(news(line('vote_owner_won', 'me'))!.title,
          _en.noticeGroupYours('Film club'));
      expect(news(line('left')), isNull);
      expect(news(line('pinned'))!.body, _en.sysPinned('Omar'));
      // These have a card under the bell already.
      expect(news(_message('', kind: MessageKind.take)), isNull);
      expect(news(_message('', kind: MessageKind.challenge)), isNull);
    });
  });

  testWidgets('Pick an evening opens the chat with a few words in it',
      (tester) async {
    await pump(tester, conversations: [_chat()]);
    ChatDrafts.instance.clear();
    final match = NotificationItem.fromJson(
        everyCard.singleWhere((card) => card['kind'] == 'film_match'))!;
    await NoticeLeads(social: social, messaging: chats, profile: _Profile())
        .act(navigator.currentContext!, match, NoticeAct.movieNight);
    await settle(tester);
    expect(find.byType(ChatScreen), findsOneWidget);
    expect(find.text(_en.noticeDraftNight('Dune')), findsOneWidget);
    ChatDrafts.instance.clear();
    await close(tester);
  });
}
