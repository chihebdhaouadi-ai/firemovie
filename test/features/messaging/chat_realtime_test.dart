import 'package:film_wise_mobile/core/realtime/realtime.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/messaging/data/messaging_models.dart';
import 'package:film_wise_mobile/features/messaging/data/messaging_repository.dart';
import 'package:film_wise_mobile/features/messaging/views/chat_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/realtime/fake_realtime.dart';

const _me = ChatUser(id: 1, username: 'me');
const _ana = ChatUser(id: 2, username: 'ana');
final _t = DateTime.utc(2026, 12, 20, 12);

ChatMessage _msg(int id, ChatUser sender, String body) => ChatMessage(
      id: id,
      body: body,
      sender: sender,
      createdAt: _t.add(Duration(minutes: id)),
    );

final _convo = Conversation(
  id: 10,
  kind: ConversationKind.direct,
  title: 'ana',
  members: const [_me, _ana],
  updatedAt: _t,
);

/// Messages as the server has them right now; tests add to [live] to play
/// another member.
class _LiveRepo extends FakeMessagingRepository {
  _LiveRepo() : super(me: _me, conversations: [_convo]);

  final List<ChatMessage> live = [_msg(1, _ana, 'hey')];
  int fetches = 0;

  @override
  Future<List<ChatMessage>> messages(int conversationId, {int? afterId}) async {
    fetches++;
    return [...live];
  }
}

void main() {
  late FakeRealtime fake;

  /// Swaps the app's socket for a fake. Built inside the test body so its
  /// streams live in the widget tester's zone.
  void install() {
    final original = RealtimeService.instance;
    fake = FakeRealtime();
    RealtimeService.instance = fake.service;
    addTearDown(() {
      fake.service.stop();
      RealtimeService.instance = original;
    });
  }

  Future<void> pumpChat(WidgetTester tester, _LiveRepo repo) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ChatScreen(conversation: _convo, repository: repo, meId: _me.id),
    ));
    await tester.pumpAndSettle();
  }

  /// Closes the fake socket (its ping timer) and the screen before the
  /// tester checks for pending timers.
  Future<void> finish(WidgetTester tester) async {
    fake.service.stop();
    await tester.pumpWidget(const SizedBox());
  }

  Future<void> connect(WidgetTester tester) async {
    install();
    fake.service.start();
    await tester.pump();
    fake.last.open();
    await tester.pump();
    fake.last.accept(_me.id);
    await tester.pump();
  }

  testWidgets('a new message from the other member shows up live',
      (tester) async {
    final repo = _LiveRepo();
    await connect(tester);
    await pumpChat(tester, repo);
    expect(find.text('hey'), findsOneWidget);

    repo.live.add(_msg(2, _ana, 'are you there?'));
    fake.last.event('message.created', {'conversation': 10, 'message': 2, 'sender': 2});
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('are you there?'), findsOneWidget);

    // Events for another chat are ignored.
    final before = repo.fetches;
    fake.last.event('message.created', {'conversation': 99, 'message': 3, 'sender': 2});
    await tester.pump(const Duration(milliseconds: 300));
    expect(repo.fetches, before);

    await finish(tester);
  });

  testWidgets('polls while the socket is down', (tester) async {
    install();
    final repo = _LiveRepo();
    await pumpChat(tester, repo);
    final before = repo.fetches;
    await tester.pump(chatPollInterval);
    await tester.pump();
    expect(repo.fetches, greaterThan(before));
    await finish(tester);
  });
}
