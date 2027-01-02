import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/messaging/data/messaging_models.dart';
import 'package:film_wise_mobile/features/messaging/data/messaging_repository.dart';
import 'package:film_wise_mobile/features/messaging/views/chat_drafts.dart';
import 'package:film_wise_mobile/features/messaging/views/chat_screen.dart';
import 'package:film_wise_mobile/features/messaging/views/inbox_tab.dart';
import 'package:film_wise_mobile/features/social/data/social_models.dart';
import 'package:film_wise_mobile/features/social/data/social_repository.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _me = ChatUser(id: 1, username: 'me');
const _ana = ChatUser(id: 2, username: 'ana');
const _ben = ChatUser(id: 3, username: 'ben');
final _t = DateTime.utc(2026, 11, 17, 12);

ChatMessage _msg(int id, ChatUser sender, String body) => ChatMessage(
    id: id,
    body: body,
    sender: sender,
    createdAt: _t.add(Duration(minutes: id)));

FakeMessagingRepository _repo() => FakeMessagingRepository(
      me: _me,
      conversations: [
        Conversation(
          id: 10,
          kind: ConversationKind.direct,
          title: 'ana',
          members: const [_me, _ana],
          lastMessage: _msg(1, _ana, 'Seen Heat yet?'),
          unread: 2,
          updatedAt: _t.add(const Duration(minutes: 1)),
        ),
        Conversation(
          id: 11,
          kind: ConversationKind.group,
          title: 'Film club',
          members: const [_me, _ana, _ben],
          lastMessage: _msg(2, _me, 'see you at 6'),
          updatedAt: _t,
        ),
        Conversation(
          id: 12,
          // A private topic from before, as the server still sends it.
          kind: ConversationKind.fromApi('topic'),
          title: 'Noir night',
          members: const [_me, _ben],
          unread: 1,
          updatedAt: _t,
        ),
      ],
      messages: {
        10: [_msg(1, _ana, 'Seen Heat yet?'), _msg(3, _me, 'Not yet')],
      },
    );

class _Friends extends Fake implements SocialRepository {
  @override
  Future<Connections> connections() async => const Connections(
        friends: [
          SocialUser(id: 2, username: 'ana'),
          SocialUser(id: 9, username: 'dana'),
        ],
        following: [],
        followers: [],
      );
}

Widget _app(Widget child) => MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

Future<void> _pumpInbox(WidgetTester tester, MessagingRepository repo,
    {ValueChanged<int>? onUnread}) async {
  await tester.binding.setSurfaceSize(const Size(420, 1000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(_app(InboxTab(
    exitInset: (_) => 0,
    repository: repo,
    meId: _me.id,
    onUnreadChanged: onUnread,
  )));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
}

void main() {
  testWidgets('lists every chat with a preview', (tester) async {
    int? unread;
    await _pumpInbox(tester, _repo(), onUnread: (n) => unread = n);

    expect(find.text('Seen Heat yet?'), findsOneWidget);
    expect(find.text('You: see you at 6'), findsOneWidget);
    expect(find.byKey(const ValueKey('conversation-12')), findsOneWidget);
    expect(unread, 3);
  });

  testWidgets('category filters switch between friends and groups',
      (tester) async {
    await _pumpInbox(tester, _repo());

    // The row scrolls when its words need more room.
    await tester.ensureVisible(find.byKey(const Key('inbox-filter-groups')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('inbox-filter-groups')));
    await tester.pump();
    expect(find.byKey(const ValueKey('conversation-11')), findsOneWidget);
    expect(find.byKey(const ValueKey('conversation-12')), findsOneWidget);
    expect(find.byKey(const ValueKey('conversation-10')), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('inbox-filter-friends')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('inbox-filter-friends')));
    await tester.pump();
    expect(find.byKey(const ValueKey('conversation-10')), findsOneWidget);
    expect(find.byKey(const ValueKey('conversation-11')), findsNothing);

    // Private topics have no folder and cannot be started.
    expect(find.byKey(const Key('inbox-filter-topics')), findsNothing);
    await tester.tap(find.byKey(const Key('inbox-create')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('inbox-create-group')), findsOneWidget);
    expect(find.byKey(const Key('inbox-create-topic')), findsNothing);
  });

  testWidgets('the unread filter and search narrow the list', (tester) async {
    await _pumpInbox(tester, _repo());

    await tester.tap(find.byKey(const Key('inbox-filter-unread')));
    await tester.pump();
    expect(find.byKey(const ValueKey('conversation-10')), findsOneWidget);
    expect(find.byKey(const ValueKey('conversation-11')), findsNothing);

    await tester.enterText(find.byKey(const Key('inbox-search-field')), 'club');
    await tester.pump();
    expect(find.byKey(const ValueKey('conversation-11')), findsOneWidget);
    expect(find.byKey(const ValueKey('conversation-10')), findsNothing);

    // People in a group and words in the last message are found too.
    await tester.enterText(find.byKey(const Key('inbox-search-field')), 'heat');
    await tester.pump();
    expect(find.byKey(const ValueKey('conversation-10')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('inbox-search-field')), 'ben');
    await tester.pump();
    expect(find.byKey(const ValueKey('conversation-11')), findsOneWidget);
    expect(find.byKey(const ValueKey('conversation-10')), findsNothing);

    await tester.tap(find.byKey(const Key('inbox-search-clear')));
    await tester.pump();
    expect(find.byKey(const ValueKey('conversation-11')), findsNothing,
        reason: 'back in the Unread folder');
  });

  testWidgets('searching finds friends without a chat and starts one',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repo = _repo();
    await tester.pumpWidget(_app(InboxTab(
      exitInset: (_) => 0,
      repository: repo,
      social: _Friends(),
      meId: _me.id,
    )));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('inbox-search-field')), 'an');
    await tester.pump();
    await tester.pump();
    // ana has a chat already; dana does not.
    expect(find.byKey(const ValueKey('conversation-10')), findsOneWidget);
    expect(find.byKey(const ValueKey('inbox-friend-2')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('inbox-friend-9')));
    await tester.pumpAndSettle();
    expect(find.byType(ChatScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('words not sent stay as a draft', (tester) async {
    addTearDown(ChatDrafts.instance.clear);
    await _pumpInbox(tester, _repo());
    await tester.tap(find.byKey(const ValueKey('conversation-11')));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const Key('chat-composer')), 'half a thought');
    await tester.tap(find.byKey(const Key('chat-back')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Draft: half a thought', findRichText: true),
        findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('conversation-11')));
    await tester.pumpAndSettle();
    expect(find.text('half a thought'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('with a controller the action row is pinned outside the list',
      (tester) async {
    final controller = InboxActionsController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: InboxPinnedActions(controller: controller),
          ),
          SliverToBoxAdapter(
            child: InboxTab(
              exitInset: (_) => 0,
              repository: _repo(),
              meId: _me.id,
              actionsController: controller,
            ),
          ),
        ]),
      ),
    ));
    await tester.pumpAndSettle();

    final search = find.byType(InboxSearchField);
    expect(search, findsOneWidget);
    expect(find.descendant(of: find.byType(InboxTab), matching: search),
        findsNothing);
    expect(tester.getSize(search).height, inboxActionsHeight);

    // The pinned row still drives the inbox's filters.
    await tester.enterText(find.byKey(const Key('inbox-search-field')), 'ana');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('conversation-12')), findsNothing);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the pinned row stays on top and shrinks as chats scroll',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = InboxActionsController();
    addTearDown(controller.dispose);
    final repo = FakeMessagingRepository(me: _me, conversations: [
      for (var i = 0; i < 25; i++)
        Conversation(
          id: 100 + i,
          kind: ConversationKind.direct,
          title: 'friend $i',
          members: const [_me, _ana],
          updatedAt: _t.subtract(Duration(minutes: i)),
        ),
    ]);
    final bar = InboxActionsBarDelegate(
      controller: controller,
      verticalPadding: 8,
      horizontalPadding: 16,
      background: Colors.black,
    );
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: CustomScrollView(slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: bar,
          ),
          SliverToBoxAdapter(
            child: InboxTab(
              exitInset: (_) => 0,
              repository: repo,
              meId: _me.id,
              actionsController: controller,
            ),
          ),
        ]),
      ),
    ));
    await tester.pumpAndSettle();

    final barBox = find.byKey(const Key('inbox-actions-bar'));
    final search = find.byType(InboxSearchField);
    expect(tester.getSize(barBox).height, bar.maxExtent);
    expect(tester.getSize(search).height, inboxActionsHeight);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();

    // Still at the top, a little smaller, and the chats pass beneath it.
    expect(tester.getTopLeft(barBox).dy, 0);
    expect(tester.getSize(barBox).height, bar.maxExtent);
    expect(tester.getSize(search).height,
        closeTo(inboxActionsHeight * InboxActionsBarDelegate.minScale, 0.01));
    final firstChat = find.byKey(const ValueKey('conversation-100'));
    expect(tester.getBottomLeft(firstChat).dy,
        lessThan(tester.getBottomLeft(barBox).dy));

    // Back at the top it is full size again.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(tester.getSize(search).height, inboxActionsHeight);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a wide window shows the chat beside the list', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_app(InboxTab(
      exitInset: (_) => 0,
      repository: _repo(),
      meId: _me.id,
    )));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.byKey(const Key('chat-pane-empty')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('conversation-10')));
    await tester.pump();
    await tester.pump();

    // The chat opened in the pane, not as a new page.
    expect(find.byKey(const ValueKey('chat-pane-10')), findsOneWidget);
    expect(find.text('Not yet'), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the chat shows messages and sends a new one', (tester) async {
    final repo = _repo();
    final convo = (await repo.conversations()).firstWhere((c) => c.id == 10);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ChatScreen(conversation: convo, repository: repo, meId: _me.id),
    ));
    await tester.pump();
    await tester.pump();

    expect(find.text('Seen Heat yet?'), findsOneWidget);
    expect(find.text('Not yet'), findsOneWidget);

    await tester.enterText(
        find.byKey(const Key('chat-composer')), '  Tonight?  ');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
    await tester.pump();

    expect(find.text('Tonight?'), findsOneWidget);
    final sent = await repo.messages(10);
    expect(sent.last.body, 'Tonight?');

    // Stop the polling timer before the test ends.
    await tester.pumpWidget(const SizedBox());
  });

  /// A chat with [count] messages from ana, the last [unread] of them new.
  Future<FakeMessagingRepository> pumpLong(WidgetTester tester,
      {int count = 40, int unread = 0}) async {
    final repo = FakeMessagingRepository(me: _me, conversations: [
      Conversation(
        id: 10,
        kind: ConversationKind.direct,
        title: 'ana',
        members: const [_me, _ana],
        unread: unread,
        updatedAt: _t,
      ),
    ], messages: {
      10: [
        for (var i = 1; i <= count; i++)
          ChatMessage(
            id: i,
            body: 'line $i',
            sender: _ana,
            createdAt: DateTime(2026, 11, i <= 5 ? 16 : 17, 12, i),
          ),
      ],
    });
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(ChatDrafts.instance.clear);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ChatScreen(
        conversation: (await repo.conversations()).single,
        repository: repo,
        meId: _me.id,
      ),
    ));
    await tester.pumpAndSettle();
    return repo;
  }

  testWidgets('Enter sends; Shift + Enter does not', (tester) async {
    final repo = await pumpLong(tester, count: 2);
    await tester.enterText(find.byKey(const Key('chat-composer')), 'hello');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect((await repo.messages(10)).length, 2);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect((await repo.messages(10)).last.body, 'hello');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('search in a chat counts, jumps and closes', (tester) async {
    await pumpLong(tester);
    await tester.tap(find.byKey(const Key('chat-find')));
    await tester.pumpAndSettle();
    // line 3, 13, 23, 30 to 39.
    await tester.enterText(find.byKey(const Key('chat-find-field')), 'line 3');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('1/11'), findsOneWidget);
    // The newest is first, so one step newer is the oldest.
    await tester.tap(find.byKey(const Key('chat-find-newer')));
    await tester.pumpAndSettle();
    expect(find.text('11/11'), findsOneWidget);
    expect(
      find
          .descendant(
            of: find.byKey(const Key('chat-message-list')),
            matching: find.text('line 3'),
          )
          .hitTestable(),
      findsOneWidget,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('chat-find-field')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('opens at the new messages, with the days between',
      (tester) async {
    await pumpLong(tester, unread: 20);
    expect(
        find.byKey(const Key('chat-new-line')).hitTestable(), findsOneWidget);
    // With its year once that is over.
    expect(find.textContaining('November 16'), findsOneWidget);
    expect(find.textContaining('November 17'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('reading older messages is not interrupted by new ones',
      (tester) async {
    final repo = await pumpLong(tester);
    await tester.drag(
        find.byKey(const Key('chat-message-list')), const Offset(0, 700));
    await tester.pumpAndSettle();
    final scroll = tester
        .widget<SingleChildScrollView>(
            find.byKey(const Key('chat-message-list')))
        .controller!;
    final before = scroll.offset;

    await repo.send(10, 'one more');
    await tester.pump(chatPollInterval);
    await tester.pumpAndSettle();
    expect(scroll.offset, before);
    expect(find.text('1'), findsOneWidget, reason: 'waits under the button');

    await tester.tap(find.byKey(const Key('chat-down')));
    await tester.pumpAndSettle();
    expect(find.text('one more').hitTestable(), findsOneWidget);
    expect(find.byKey(const Key('chat-down')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
