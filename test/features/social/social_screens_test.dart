import 'dart:convert';

import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/find/data/api_client.dart';
import 'package:film_wise_mobile/features/find/data/find_repository.dart';
import 'package:film_wise_mobile/features/find/data/movie.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/calm_controls.dart';
import 'package:film_wise_mobile/features/social/data/social_models.dart';
import 'package:film_wise_mobile/features/social/data/social_repository.dart';
import 'package:film_wise_mobile/features/social/views/movie_suggestion_screen.dart';
import 'package:film_wise_mobile/features/social/views/notifications_screen.dart';
import 'package:film_wise_mobile/features/social/views/user_search_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final _en = lookupAppLocalizations(const Locale('en'));

const _json = {'content-type': 'application/json'};

SocialRepository _repo(http.Client client) =>
    SocialRepository(client: ApiClient(httpClient: client));

Map<String, dynamic> _notif(int id, {String kind = 'friend_request'}) => {
      'id': id,
      'kind': kind,
      'actor': {'id': 9, 'username': 'kira', 'avatar': null},
      'friend_request_id': 5,
      'read': false,
      'created_at': '2026-10-19T10:00:00Z',
    };

Widget _app(Widget home) => MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );

void main() {
  group('SocialRepository', () {
    test('searchUsers sends the query and parses avatars', () async {
      late Uri seen;
      final client = MockClient((request) async {
        seen = request.url;
        return http.Response(
          jsonEncode([
            {'id': 9, 'username': 'kira', 'avatar': 'https://cdn.test/a.png'},
          ]),
          200,
          headers: _json,
        );
      });

      final users = await _repo(client).searchUsers('ki');

      expect(seen.path, '/api/social/users/search');
      expect(seen.queryParameters['q'], 'ki');
      expect(users.single.username, 'kira');
      expect(users.single.avatarUrl, 'https://cdn.test/a.png');
    });

    test('acceptFriendRequest completes on 204', () async {
      late http.Request sent;
      final client = MockClient((request) async {
        sent = request;
        return http.Response('', 204);
      });

      await _repo(client).acceptFriendRequest(5);

      expect(sent.method, 'POST');
      expect(sent.url.path, '/api/social/friend-requests/5/accept');
    });

    test('notifications drops kinds the app does not know', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'unread_count': 1,
            'results': [_notif(1), _notif(2, kind: 'mystery')],
          }),
          200,
          headers: _json,
        );
      });

      final page = await _repo(client).notifications();

      expect(page.unreadCount, 1);
      expect(page.items.map((item) => item.id), [1]);
      expect(page.items.single.kind, NotificationKind.friendRequest);
      expect(page.items.single.friendRequestId, 5);
    });
  });

  group('UserSearchScreen', () {
    Future<void> pumpSearch(
      WidgetTester tester,
      http.Client client, {
      ValueChanged<SocialUser>? onOpenUser,
    }) {
      return tester.pumpWidget(
        _app(
          UserSearchScreen(
            repository: _repo(client),
            onOpenUser: onOpenUser ?? (_) {},
          ),
        ),
      );
    }

    testWidgets('one character shows the hint and sends no request',
        (tester) async {
      var calls = 0;
      final client = MockClient((request) async {
        calls++;
        return http.Response('[]', 200, headers: _json);
      });
      await pumpSearch(tester, client);
      await tester.pump();

      expect(find.text(_en.searchPeopleMinChars), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'a');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.text(_en.searchPeopleMinChars), findsOneWidget);
      expect(calls, 0);
    });

    testWidgets('rapid typing sends one request for the final query',
        (tester) async {
      var calls = 0;
      String? lastQuery;
      final client = MockClient((request) async {
        calls++;
        lastQuery = request.url.queryParameters['q'];
        return http.Response('[]', 200, headers: _json);
      });
      await pumpSearch(tester, client);

      await tester.enterText(find.byType(TextField), 'al');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(find.byType(TextField), 'ali');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(find.byType(TextField), 'alic');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(calls, 1);
      expect(lastQuery, 'alic');
    });

    testWidgets('results are listed and tapping one opens that user',
        (tester) async {
      final opened = <SocialUser>[];
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode([
            {'id': 9, 'username': 'alice', 'avatar': null},
          ]),
          200,
          headers: _json,
        );
      });
      await pumpSearch(tester, client, onOpenUser: opened.add);

      await tester.enterText(find.byType(TextField), 'al');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.text(_en.searchPeopleResults), findsOneWidget);
      expect(find.text('alice', findRichText: true), findsOneWidget);

      await tester.tap(find.text('alice', findRichText: true));
      await tester.pumpAndSettle();

      expect(opened.single.id, 9);
    });

    testWidgets('empty search results show the redesigned empty state',
        (tester) async {
      final client = MockClient((request) async {
        return http.Response('[]', 200, headers: _json);
      });
      await pumpSearch(tester, client);

      await tester.enterText(find.byType(TextField), 'nobody');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.text(_en.searchPeopleResults), findsOneWidget);
      expect(find.text(_en.searchPeopleEmpty), findsOneWidget);
    });
  });

  group('NotificationsScreen', () {
    Future<void> pumpNotifications(
      WidgetTester tester,
      http.Client client,
    ) {
      return tester.pumpWidget(
        _app(
          NotificationsScreen(
            repository: _repo(client),
            onOpenUser: (_) {},
            onOpenTake: (_, __) {},
          ),
        ),
      );
    }

    Map<String, dynamic> takeNotif(int id,
            {String kind = 'take_shared', bool read = false}) =>
        {
          'id': id,
          'kind': kind,
          'actor': {'id': 3, 'username': 'sim', 'avatar': null},
          'take': {
            'id': 70 + id,
            'film_id': 'tt0137523',
            'tag': 'question',
            'body': 'Are we free?',
            'spoiler': false,
          },
          'message': kind == 'take_shared' ? 'koi' : '',
          'read': read,
          'created_at': DateTime.now()
              .subtract(const Duration(hours: 3))
              .toUtc()
              .toIso8601String(),
        };

    /// Serves [results] and records every call; [onCall] can answer others.
    MockClient serve(
      List<Map<String, dynamic>> results,
      List<String> calls, {
      http.Response? Function(http.Request)? onCall,
    }) =>
        MockClient((request) async {
          calls.add('${request.method} ${request.url.path}');
          if (request.url.path == '/api/social/notifications') {
            return http.Response(
              jsonEncode({
                'unread_count': results.where((r) => r['read'] != true).length,
                'results': results,
              }),
              200,
              headers: _json,
            );
          }
          return onCall?.call(request) ?? http.Response('', 204);
        });

    testWidgets('parts with something in them narrow the list down',
        (tester) async {
      final list = takeNotif(3, kind: 'list_mention')
        ..['take'] = null
        ..['list'] = {'id': 9, 'name': 'Rainy night'};
      await pumpNotifications(tester,
          serve([takeNotif(1), takeNotif(2, kind: 'take_mention'), list], []));
      await tester.pumpAndSettle();
      Finder card(int id) => find.byKey(ValueKey('notification-$id'));
      expect(find.textContaining('Rainy night', findRichText: true),
          findsOneWidget);
      // Nothing came about challenges, so there is no way to look for it.
      expect(
          find.byKey(const Key('notifications-part-challenges')), findsNothing);

      await tester.tap(find.byKey(const Key('notifications-part-answers')));
      await tester.pumpAndSettle();
      expect([
        for (final id in [1, 2, 3]) card(id).evaluate().length
      ], [
        0,
        1,
        1
      ]);
      await tester.tap(find.byKey(const Key('notifications-part-friends')));
      await tester.pumpAndSettle();
      expect([
        for (final id in [1, 2, 3]) card(id).evaluate().length
      ], [
        1,
        0,
        0
      ]);
    });

    testWidgets('new ones first, then by day, with how many are unread',
        (tester) async {
      final calls = <String>[];
      tester.view.physicalSize = const Size(900, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpNotifications(
        tester,
        serve([
          _notif(1),
          takeNotif(2),
          takeNotif(3, kind: 'take_mention'),
          takeNotif(4, read: true),
        ], calls),
      );
      await tester.pumpAndSettle();

      expect(find.text(_en.notificationFriendRequest('kira')), findsOneWidget);
      expect(find.text(_en.notificationsGroupNew), findsOneWidget);
      // Three hours ago is today, or this week just after midnight.
      final now = DateTime.now();
      final today = now.subtract(const Duration(hours: 3)).day == now.day;
      expect(find.text(today ? _en.activityToday : _en.leaderboardPeriodWeek),
          findsOneWidget);
      expect(find.text(_en.reviewQuote('koi')), findsNWidgets(2));
      expect(
          find.text(today
              ? _en.notificationsTimeHours(3)
              : _en.notificationsTimeYesterday),
          findsNWidgets(3));
      // Opening the list does not mark everything read.
      expect(calls, isNot(contains('POST /api/social/notifications/read')));
      expect(
          find.descendant(
              of: find.byKey(const Key('notifications-part-all')),
              matching: find.text('3')),
          findsOneWidget);
    });

    testWidgets(
        'opening a card marks only it read; Mark all read clears the rest',
        (tester) async {
      final calls = <String>[];
      await pumpNotifications(
          tester, serve([takeNotif(2), takeNotif(3)], calls));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('notification-unread-2')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('notice-open-2')));
      await tester.pumpAndSettle();
      expect(calls, contains('POST /api/social/notifications/2/read'));
      expect(find.byKey(const Key('notification-unread-2')), findsNothing);
      expect(find.byKey(const Key('notification-unread-3')), findsOneWidget);

      await tester.tap(find.byKey(const Key('notifications-mark-all')));
      await tester.pumpAndSettle();
      expect(calls, contains('POST /api/social/notifications/read'));
      expect(find.byKey(const Key('notification-unread-3')), findsNothing);
      final markAll = tester
          .widget<CalmPill>(find.byKey(const Key('notifications-mark-all')));
      expect(markAll.onTap, isNull);
    });

    testWidgets('accept posts the response and says you are now friends',
        (tester) async {
      final calls = <String>[];
      await pumpNotifications(tester, serve([_notif(1)], calls));
      await tester.pumpAndSettle();

      await tester.tap(find.text(_en.friendAccept));
      await tester.pumpAndSettle();

      expect(calls, contains('POST /api/social/friend-requests/5/accept'));
      expect(find.text(_en.notificationsNowFriends), findsOneWidget);
      expect(find.text(_en.friendAccept), findsNothing);
    });

    testWidgets('a request already answered shows no buttons, just friends',
        (tester) async {
      final calls = <String>[];
      await pumpNotifications(
          tester, serve([_notif(1)..['friend_request_id'] = null], calls));
      await tester.pumpAndSettle();

      expect(find.text(_en.notificationFriendRequest('kira')), findsOneWidget);
      expect(find.text(_en.notificationsNowFriends), findsOneWidget);
      expect(find.text(_en.friendAccept), findsNothing);
    });

    testWidgets('decline can be undone, and is only sent once the toast closes',
        (tester) async {
      final calls = <String>[];
      await pumpNotifications(tester, serve([_notif(1)], calls));
      await tester.pumpAndSettle();

      await tester.tap(find.text(_en.friendDecline));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text(_en.notificationFriendRequest('kira')), findsNothing);
      expect(
          find.text(_en.notificationsRequestDeclined('kira')), findsOneWidget);

      await tester.tap(find.text(_en.notificationsUndo));
      await tester.pumpAndSettle();
      expect(find.text(_en.notificationFriendRequest('kira')), findsOneWidget);
      expect(
          calls, isNot(contains('POST /api/social/friend-requests/5/decline')));

      await tester.tap(find.text(_en.friendDecline));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(calls, contains('POST /api/social/friend-requests/5/decline'));
      expect(find.text(_en.notificationFriendRequest('kira')), findsNothing);
    });

    testWidgets('a request that no longer exists is removed with a notice',
        (tester) async {
      final calls = <String>[];
      await pumpNotifications(
        tester,
        serve([_notif(1)], calls, onCall: (request) {
          if (request.url.path == '/api/social/friend-requests/5/accept') {
            return http.Response(
              jsonEncode({'detail': 'Not found.', 'code': 'not_found'}),
              404,
              headers: _json,
            );
          }
          return null;
        }),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(_en.friendAccept));
      await tester.pumpAndSettle();

      expect(find.text(_en.friendRequestGone), findsOneWidget);
      expect(find.text(_en.notificationFriendRequest('kira')), findsNothing);
    });
  });

  group('movie suggestions', () {
    Map<String, dynamic> friendsJson(List<Map<String, dynamic>> friends) => {
          'following': <Object>[],
          'followers': <Object>[],
          'friends': friends,
        };

    Map<String, dynamic> user(int id, String name) =>
        {'id': id, 'username': name, 'avatar': null};

    CheckboxListTile checkbox(WidgetTester tester, String label) =>
        tester.widget<CheckboxListTile>(
          find.widgetWithText(CheckboxListTile, label),
        );

    FilledButton sendButton(WidgetTester tester) => tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, _en.suggestionSend),
        );

    Future<void> pumpSuggest(
      WidgetTester tester,
      http.Client client, {
      Set<int> preselected = const {},
    }) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        _app(
          MovieSuggestionScreen(
            socialRepository: _repo(client),
            findRepository:
                FindRepository(client: ApiClient(httpClient: client)),
            preselectedUserIds: preselected,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    test('notifications carry the suggested film and comment', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'unread_count': 1,
            'results': [
              {
                'id': 3,
                'kind': 'movie_suggestion',
                'actor': user(9, 'kira'),
                'friend_request_id': null,
                'read': false,
                'suggestion': {
                  'film_id': 603,
                  'film_title': 'The Matrix',
                  'film_year': 1999,
                  'film_poster_url': '',
                  'comment': 'Watch this one',
                },
              },
            ],
          }),
          200,
          headers: _json,
        );
      });

      final item = (await _repo(client).notifications()).items.single;

      expect(item.kind, NotificationKind.movieSuggestion);
      expect(item.suggestion!.filmId, '603');
      expect(item.suggestion!.title, 'The Matrix');
      expect(item.suggestion!.year, 1999);
      expect(item.suggestion!.posterUrl, isNull);
      expect(item.suggestion!.comment, 'Watch this one');
    });

    test('sendMovieSuggestion posts the film, comment and recipients',
        () async {
      late http.Request sent;
      final client = MockClient((request) async {
        sent = request;
        return http.Response(jsonEncode({'sent': 2}), 201, headers: _json);
      });

      final count = await _repo(client).sendMovieSuggestion(
        movie: const Movie(id: '603', title: 'The Matrix', year: 1999),
        comment: 'Watch this',
        recipientIds: [9, 10],
      );

      expect(count, 2);
      expect(sent.method, 'POST');
      expect(sent.url.path, '/api/social/movie-suggestions');
      final body = jsonDecode(sent.body) as Map<String, dynamic>;
      expect(body['film_id'], '603');
      expect(body['film_title'], 'The Matrix');
      expect(body['film_year'], 1999);
      expect(body['film_poster_url'], '');
      expect(body['comment'], 'Watch this');
      expect(body['recipient_ids'], [9, 10]);
    });

    testWidgets('friends load with the given friend preselected and send waits',
        (tester) async {
      final client = MockClient((request) async {
        if (request.url.path == '/api/social/me/connections') {
          return http.Response(
            jsonEncode(friendsJson([user(9, 'kira'), user(10, 'milo')])),
            200,
            headers: _json,
          );
        }
        return http.Response('[]', 200, headers: _json);
      });

      await pumpSuggest(tester, client, preselected: {9});

      expect(checkbox(tester, 'kira').value, isTrue);
      expect(checkbox(tester, 'milo').value, isFalse);
      expect(sendButton(tester).onPressed, isNull);
    });

    testWidgets('without friends the glass look leads to finding them',
        variant: TargetPlatformVariant.only(TargetPlatform.iOS),
        (tester) async {
      var friends = <Map<String, dynamic>>[];
      final client = MockClient((request) async => http.Response(
            request.url.path == '/api/social/me/connections'
                ? jsonEncode(friendsJson(friends))
                : '[]',
            200,
            headers: _json,
          ));
      await pumpSuggest(tester, client);
      expect(find.text(_en.suggestionNoFriends), findsOneWidget);
      // Nothing to send while there is nobody to send it to.
      expect(find.text(_en.suggestionSend), findsNothing);
      await tester.tap(find.byKey(const ValueKey('suggestion-find-friends')));
      await tester.pumpAndSettle();
      expect(find.byType(UserSearchScreen), findsOneWidget);

      // Someone said yes meanwhile.
      friends = [user(9, 'kira')];
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('kira'), findsOneWidget);
      expect(find.text(_en.suggestionSend), findsOneWidget);
    });

    testWidgets('friends are found by name, and stay chosen', (tester) async {
      final client = MockClient((request) async => http.Response(
            jsonEncode(friendsJson([user(9, 'kira'), user(10, 'milo')])),
            200,
            headers: _json,
          ));
      await pumpSuggest(tester, client, preselected: {9});
      final field = find.byKey(const ValueKey('suggestion-find-friend'));
      await tester.enterText(field, 'MIL');
      await tester.pumpAndSettle();
      expect(find.text('milo'), findsOneWidget);
      expect(find.text('kira'), findsNothing);
      expect(find.text(_en.suggestionSelectAll), findsNothing);
      await tester.enterText(field, 'nobody');
      await tester.pumpAndSettle();
      expect(find.text(_en.suggestionNoFriendFound), findsOneWidget);
      await tester.enterText(field, '');
      await tester.pumpAndSettle();
      expect(checkbox(tester, 'kira').value, isTrue);
    });

    testWidgets('select all toggles every friend', (tester) async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode(friendsJson([user(9, 'kira'), user(10, 'milo')])),
          200,
          headers: _json,
        );
      });

      await pumpSuggest(tester, client);

      await tester.tap(find.text(_en.suggestionSelectAll));
      await tester.pump();
      expect(checkbox(tester, 'kira').value, isTrue);
      expect(checkbox(tester, 'milo').value, isTrue);
      expect(checkbox(tester, _en.suggestionSelectAll).value, isTrue);

      await tester.tap(find.text(_en.suggestionSelectAll));
      await tester.pump();
      expect(checkbox(tester, 'kira').value, isFalse);
      expect(checkbox(tester, 'milo').value, isFalse);
    });

    testWidgets('without friends the screen says to add friends first',
        (tester) async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode(friendsJson(const [])),
          200,
          headers: _json,
        );
      });

      await pumpSuggest(tester, client);

      expect(find.text(_en.suggestionNoFriends), findsOneWidget);
    });

    testWidgets(
        'search, pick a movie, add a comment and send posts the suggestion',
        (tester) async {
      final sent = <Map<String, dynamic>>[];
      final client = MockClient((request) async {
        switch (request.url.path) {
          case '/api/social/me/connections':
            return http.Response(
              jsonEncode(friendsJson([user(9, 'kira'), user(10, 'milo')])),
              200,
              headers: _json,
            );
          case '/api/films/search':
            return http.Response(
              jsonEncode({
                'page': 1,
                'total_pages': 1,
                'total_results': 1,
                'results': [
                  {
                    'film_id': 603,
                    'title': 'The Matrix',
                    'year': 1999,
                    'poster_url': null,
                  },
                ],
              }),
              200,
              headers: _json,
            );
          case '/api/social/movie-suggestions':
            sent.add(jsonDecode(request.body) as Map<String, dynamic>);
            return http.Response(jsonEncode({'sent': 2}), 201, headers: _json);
        }
        return http.Response('[]', 200, headers: _json);
      });

      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push<bool>(
                  MaterialPageRoute<bool>(
                    builder: (_) => MovieSuggestionScreen(
                      socialRepository: _repo(client),
                      findRepository: FindRepository(
                        client: ApiClient(httpClient: client),
                      ),
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'matrix');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tester.tap(find.text('The Matrix'));
      await tester.pumpAndSettle();

      await tester.tap(find.text(_en.suggestionSelectAll));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'Watch this tonight');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, _en.suggestionSend));
      await tester.pumpAndSettle();

      expect(sent.single['film_id'], '603');
      expect(sent.single['comment'], 'Watch this tonight');
      expect(sent.single['recipient_ids'], [9, 10]);
      expect(find.byType(MovieSuggestionScreen), findsNothing);
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets(
        'a recipient who is no longer a friend keeps the screen open with a notice',
        (tester) async {
      final client = MockClient((request) async {
        switch (request.url.path) {
          case '/api/social/me/connections':
            return http.Response(
              jsonEncode(friendsJson([user(9, 'kira')])),
              200,
              headers: _json,
            );
          case '/api/films/search':
            return http.Response(
              jsonEncode({
                'page': 1,
                'total_pages': 1,
                'total_results': 1,
                'results': [
                  {
                    'film_id': 603,
                    'title': 'The Matrix',
                    'year': 1999,
                    'poster_url': null
                  },
                ],
              }),
              200,
              headers: _json,
            );
          case '/api/social/movie-suggestions':
            return http.Response(
              jsonEncode({'detail': 'Not friends.', 'code': 'not_friends'}),
              400,
              headers: _json,
            );
        }
        return http.Response('[]', 200, headers: _json);
      });

      await pumpSuggest(tester, client, preselected: {9});
      await tester.enterText(find.byType(TextField).first, 'matrix');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tester.tap(find.text('The Matrix'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, _en.suggestionSend));
      await tester.pumpAndSettle();

      expect(find.text(_en.suggestionNotFriends), findsOneWidget);
      expect(find.text(_en.suggestionFailed), findsNothing);
      expect(find.byType(MovieSuggestionScreen), findsOneWidget);
    });
  });
}
