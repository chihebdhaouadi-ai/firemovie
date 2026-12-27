import 'dart:convert';

import 'package:film_wise_mobile/core/routing/app_router.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/find/data/api_client.dart';
import 'package:film_wise_mobile/features/home/bloc/home_bloc.dart';
import 'package:film_wise_mobile/features/home/bloc/home_screen_event.dart';
import 'package:film_wise_mobile/features/home/data/home_repository.dart';
import 'package:film_wise_mobile/features/home/views/home_screen.dart';
import 'package:film_wise_mobile/features/messaging/data/messaging_models.dart';
import 'package:film_wise_mobile/features/messaging/data/messaging_repository.dart';
import 'package:film_wise_mobile/features/messaging/views/chat_screen.dart';
import 'package:film_wise_mobile/features/messaging/views/inbox_tab.dart';
import 'package:film_wise_mobile/features/profile/data/profile_repository.dart';
import 'package:film_wise_mobile/features/profile/views/profile_screen.dart';
import 'package:film_wise_mobile/features/social/data/social_repository.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final _en = lookupAppLocalizations(const Locale('en'));

const _me = ChatUser(id: 7, username: 'cinephile');

Conversation _chat(int id, ChatUser with_) => Conversation(
      id: id,
      kind: ConversationKind.direct,
      title: with_.username,
      members: [_me, with_],
      updatedAt: DateTime.utc(2026, 11, id),
    );

final _client = MockClient((request) async {
  final path = request.url.path;
  final body = path == '/api/account/profile'
      ? {'id': 7, 'username': 'cinephile'}
      : {
          'id': 9,
          'username': 'otheruser',
          'friendship': 'friends',
          'stats': {'watched': 0, 'watchlist': 0, 'reviews': 0},
        };
  return http.Response(jsonEncode(body), 200,
      headers: {'content-type': 'application/json'});
});

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  for (final (name, size) in const [
    ('a wide window', Size(1440, 900)),
    ('a phone', Size(390, 844)),
  ]) {
    // First as a fresh app, then with the Inbox already used.
    for (final used in [false, true]) {
      testWidgets(
          'Chat opens the Inbox on that friend, $name'
          '${used ? ', Inbox used before' : ''}', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final messaging = FakeMessagingRepository(me: _me, conversations: [
          _chat(10, const ChatUser(id: 9, username: 'otheruser')),
          _chat(11, const ChatUser(id: 3, username: 'someone else')),
        ]);
        final bloc = HomeBloc(
          repository: FakeHomeRepository(),
          gateway: FakePointsGateway(),
        )..add(const HomeStarted());
        addTearDown(bloc.close);
        final root = GlobalKey<NavigatorState>();
        final api = ApiClient(httpClient: _client);
        final router = AppRouter(
          navigatorKey: root,
          isSignedIn: () => true,
          pageFor: (_) => null,
          onGenerateRoute: (settings) => MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => HomeScreen(messaging: messaging),
          ),
        );
        await tester.pumpWidget(BlocProvider.value(
          value: bloc,
          child: MaterialApp.router(
            theme: AppTheme.dark(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: RouterConfig<PageTrail>(
              routerDelegate: router,
              routeInformationParser: const PageTrailParser(),
              routeInformationProvider: PageTrailProvider(router: router),
            ),
          ),
        ));
        await _settle(tester);
        if (used) {
          router.openRoot('/inbox');
          await _settle(tester);
        }

        // Where the app opens profiles at this size.
        tester
            .stateList<NavigatorState>(find.byType(Navigator))
            .last
            .push(MaterialPageRoute<void>(
              builder: (_) => ProfileScreen(
                userId: 9,
                messaging: messaging,
                repository: ProfileRepository(client: api),
                socialRepository: SocialRepository(client: api),
              ),
            ));
        await _settle(tester);
        // No films side bar beside it.
        expect(find.byKey(const ValueKey('desktop-right-rail')), findsNothing);
        await tester.tap(find.text(_en.profileChat));
        await _settle(tester);

        expect(find.byType(ProfileScreen), findsNothing);
        final chat = tester.widget<ChatScreen>(find.byType(ChatScreen));
        expect(chat.conversation.id, 10);
        if (size.width > 800) {
          // The list stays beside it, with this chat marked.
          expect(chat.embedded, isTrue);
          expect(find.byKey(const Key('inbox-list-pane')), findsOneWidget);
          expect(find.byKey(const ValueKey('conversation-11')), findsOneWidget);
        } else {
          root.currentState!.pop();
          await _settle(tester);
          expect(find.byType(InboxTab), findsOneWidget);
          expect(find.byKey(const ValueKey('conversation-11')), findsOneWidget);
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 20));
      });
    }
  }
}
