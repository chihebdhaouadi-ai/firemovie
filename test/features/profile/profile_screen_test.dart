import 'dart:convert';
import 'dart:typed_data';

import 'package:film_wise_mobile/core/app_locale.dart';
import 'package:film_wise_mobile/core/widgets/avatar_frame.dart';
import 'package:film_wise_mobile/core/widgets/game_button.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/film_reviews/data/api_review_repository.dart';
import 'package:film_wise_mobile/features/find/data/api_client.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list_repository.dart';
import 'package:film_wise_mobile/features/profile/data/challenge_repository.dart';
import 'package:film_wise_mobile/features/profile/data/profile_repository.dart';
import 'package:film_wise_mobile/features/profile/views/profile_screen.dart';
import 'package:film_wise_mobile/features/profile/views/profile_settings_screen.dart';
import 'package:film_wise_mobile/features/messaging/data/messaging_models.dart';
import 'package:film_wise_mobile/features/messaging/data/messaging_repository.dart';
import 'package:film_wise_mobile/features/messaging/views/chat_screen.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/profile_edit_sheet.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/profile_takes.dart';
import 'package:film_wise_mobile/features/social/data/social_repository.dart';
import 'package:film_wise_mobile/features/social/views/movie_suggestion_screen.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _en = lookupAppLocalizations(const Locale('en'));

const _json = {'content-type': 'application/json'};

final _meBody = jsonEncode({'id': 7, 'username': 'cinephile'});

final _progress = {
  'level': 12,
  'xp': 3850,
  'xp_into_level': 0,
  'xp_for_next_level': 650,
  'reviews': 42,
  'reactions': 1200,
  'comments': 7,
  'achievements': [
    {'key': 'film_critic', 'current': 7, 'target': 10, 'unlocked': false},
    {'key': 'debater', 'current': 31, 'target': 50, 'unlocked': false},
    {
      'key': 'local_cinema',
      'current': 0,
      'target': 20,
      'unlocked': false,
      'available': false,
    },
  ],
  'badges': [
    {'key': 'well_argued', 'current': 31, 'target': 10, 'unlocked': true},
    {'key': 'changed_my_mind', 'current': 3, 'target': 10, 'unlocked': false},
    {
      'key': 'disagree_but_fair',
      'current': 0,
      'target': 10,
      'unlocked': false,
    },
    {'key': 'top_critic', 'current': 0, 'target': 1, 'unlocked': false},
    {'key': 'first_take', 'current': 1, 'target': 1, 'unlocked': true},
  ],
  'frames': [
    {'key': 'bronze', 'current': 0, 'target': 0, 'unlocked': true},
    {'key': 'explorer', 'current': 12, 'target': 10, 'unlocked': true},
    {'key': 'debater', 'current': 31, 'target': 50, 'unlocked': false},
    {'key': 'gold', 'current': 12, 'target': 15, 'unlocked': false},
    {'key': 'legend', 'current': 12, 'target': 30, 'unlocked': false},
  ],
};

final _profileBody = jsonEncode({
  'id': 7,
  'username': 'cinephile',
  'stats': {'watched': 300, 'watchlist': 4, 'reviews': 42},
  'equipped_frame': 'explorer',
  'progress': _progress,
});

final _otherBody = jsonEncode({
  'id': 9,
  'username': 'otheruser',
  'friendship': 'none',
  'stats': {'watched': 10, 'watchlist': 1, 'reviews': 0},
  'equipped_frame': 'explorer',
  'progress': _progress,
});

final _connectionsBody = jsonEncode({'following': [], 'followers': []});

final _notificationsBody = jsonEncode({'unread_count': 0, 'results': []});

ProfileRepository _profiles(http.Client client) =>
    ProfileRepository(client: ApiClient(httpClient: client));

SocialRepository _social(http.Client client) =>
    SocialRepository(client: ApiClient(httpClient: client));

Future<http.Response> _ownApi(http.Request request) async {
  switch (request.url.path) {
    case '/api/account/profile':
      return http.Response(_meBody, 200, headers: _json);
    case '/api/social/me/connections':
      return http.Response(_connectionsBody, 200, headers: _json);
    case '/api/social/notifications':
      return http.Response(_notificationsBody, 200, headers: _json);
    default:
      if (request.url.path.startsWith('/api/takes/me/takes')) {
        return http.Response('[]', 200, headers: _json);
      }
      return http.Response(_profileBody, 200, headers: _json);
  }
}

Future<void> _scrollTo(WidgetTester tester, String text) {
  return tester.scrollUntilVisible(
    find.text(text),
    200,
    scrollable: find.byType(Scrollable).first,
  );
}

/// The names of the tabs, in order.
List<String> _tabs(WidgetTester tester) => [
      for (var i = 0;
          find.byKey(ValueKey('page-tab-$i')).evaluate().isNotEmpty;
          i++)
        tester
            .widget<Text>(find.descendant(
                of: find.byKey(ValueKey('page-tab-$i')),
                matching: find.byType(Text)))
            .data!,
    ];

Future<void> _openTab(WidgetTester tester, int index) async {
  final tab = find.byKey(ValueKey('page-tab-$index'));
  await tester.ensureVisible(tab);
  await tester.tap(tab);
  await tester.pumpAndSettle();
}

/// Settings opens over the page.
Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip(_en.profileSettingsTooltip));
  await tester.pumpAndSettle();
}

Future<void> _pump(
  WidgetTester tester,
  http.Client client, {
  int? userId,
  Future<XFile?> Function()? pickImage,
  MessagingRepository? messaging,
  Locale? locale,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
      home: ProfileScreen(
        userId: userId,
        pickImage: pickImage,
        messaging: messaging,
        repository: _profiles(client),
        socialRepository: _social(client),
        ownFilms: const SizedBox(key: ValueKey('own-films')),
        // Keep profile content on the injected test client.
        reviews: ApiReviewRepository(client: ApiClient(httpClient: client)),
        movieLists:
            ApiMovieListRepository(client: ApiClient(httpClient: client)),
        challenges: ChallengeRepository(
          client: ApiClient(httpClient: client),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('own profile shows supported metrics and profile tabs',
      (tester) async {
    final requests = <String>[];
    final client = MockClient((request) async {
      requests.add(request.url.path);
      return _ownApi(request);
    });
    await _pump(tester, client);
    await tester.pumpAndSettle();

    // How many takes there are is not told beside the followers.
    expect(find.textContaining('42', findRichText: true), findsNothing);
    expect(find.byKey(const Key('profile-followers')), findsOneWidget);

    // Your own collections aren't on the profile, nor are won frames.
    expect(_tabs(tester), [
      _en.navProfile,
      _en.profileSavedTitle,
      _en.activityTab,
      _en.profileTabStats,
    ]);
    // The photo is plain, whatever frame is equipped.
    expect(find.byWidgetPredicate((w) => w is AvatarFrame && w.framed),
        findsNothing);
    // Your takes are in Collections.
    expect(requests, isNot(contains('/api/takes/me/takes/')));
  });

  testWidgets('own profile offers edit controls and no friend or block actions',
      (tester) async {
    final client = MockClient(_ownApi);
    await _pump(tester, client);
    await tester.pumpAndSettle();

    expect(find.byTooltip(_en.profileEditPhoto), findsOneWidget);
    expect(find.byTooltip(_en.profileEditBio), findsOneWidget);
    expect(find.byTooltip(_en.profileMoreTooltip), findsNothing);
    expect(find.text(_en.friendAdd), findsNothing);
    expect(find.byTooltip(_en.profileBack), findsNothing);
    expect(find.byTooltip(_en.profileSearchTooltip), findsNothing);
    expect(find.byTooltip(_en.notificationsTitle), findsNothing);
    expect(find.byTooltip(_en.profileSettingsTooltip), findsOneWidget);
    await _openSettings(tester);
    expect(find.byType(ProfileSettings), findsOneWidget);
    // Recommending starts on a film or a friend, not here.
    expect(find.text(_en.suggestMovieAction), findsNothing);
    for (final row in ['photo', 'cover', 'name', 'bio', 'email', 'password']) {
      expect(find.byKey(Key('account-$row')), findsOneWidget);
    }
    expect(find.text(_en.profileLogout), findsOneWidget);
  });

  testWidgets('own profile language picker selects a language', (tester) async {
    SharedPreferences.setMockInitialValues({});
    addTearDown(() => AppLocale.select(null));
    final client = MockClient(_ownApi);
    await _pump(tester, client);
    await tester.pumpAndSettle();

    await _openSettings(tester);
    final french = find.text('Français');
    await tester.ensureVisible(french);
    await tester.tap(french);
    await tester.pumpAndSettle();

    expect(AppLocale.current.value, const Locale('fr'));
  });

  testWidgets('a failed load shows an error and retry reloads the profile',
      (tester) async {
    var profileCalls = 0;
    final client = MockClient((request) async {
      if (request.url.path == '/api/account/profile') {
        profileCalls++;
        if (profileCalls == 1) {
          return http.Response('{}', 500, headers: _json);
        }
      }
      return _ownApi(request);
    });
    await _pump(tester, client);
    await tester.pumpAndSettle();

    expect(find.text(_en.profileErrorTitle), findsOneWidget);

    await tester.tap(find.text(_en.profileRetry));
    await tester.pumpAndSettle();

    expect(find.text(_en.profileErrorTitle), findsNothing);
    expect(find.text('cinephile'), findsOneWidget);
    expect(profileCalls, 2);
  });

  testWidgets('another user profile offers add friend and no edit controls',
      (tester) async {
    final client = MockClient((request) async {
      return http.Response(_otherBody, 200, headers: _json);
    });
    await _pump(tester, client, userId: 9);
    await tester.pumpAndSettle();

    expect(find.text('otheruser'), findsOneWidget);
    expect(find.text(_en.friendAdd), findsOneWidget);
    expect(find.byTooltip(_en.profileEditPhoto), findsNothing);
    expect(find.byTooltip(_en.profileSearchTooltip), findsNothing);
  });

  /// A server that keeps who follows whom.
  MockClient followServer(String friendship, List<String> asked) {
    var now = friendship;
    return MockClient((request) async {
      if (request.url.path == '/api/social/users/9/follow') {
        asked.add(request.method);
        now = switch ((request.method, now)) {
          ('PUT', 'incoming') => 'friends',
          ('PUT', _) => 'outgoing',
          (_, 'friends') => 'incoming',
          _ => 'none',
        };
        return http.Response(
            jsonEncode({'friendship': now, 'followers': 1}), 200,
            headers: _json);
      }
      return http.Response(
          jsonEncode({
            ...jsonDecode(_otherBody) as Map<String, dynamic>,
            'friendship': now,
          }),
          200,
          headers: _json);
    });
  }

  testWidgets('Follow works at once and Unfollow takes it back',
      (tester) async {
    final asked = <String>[];
    await _pump(tester, followServer('none', asked), userId: 9);
    await tester.pumpAndSettle();
    // Chat and Recommend are for friends.
    expect(find.text(_en.profileChat), findsNothing);
    await tester.tap(find.text(_en.friendAdd));
    await tester.pumpAndSettle();
    expect(find.text(_en.friendAdd), findsNothing);
    await tester.tap(find.text(_en.friendCancelRequest));
    await tester.pumpAndSettle();
    expect(find.text(_en.friendAdd), findsOneWidget);
    expect(asked, ['PUT', 'DELETE']);
  });

  testWidgets('following back makes friends: Follow, Chat, then Recommend',
      (tester) async {
    final asked = <String>[];
    await _pump(tester, followServer('incoming', asked), userId: 9);
    await tester.pumpAndSettle();
    await tester.tap(find.text(_en.friendAccept));
    await tester.pumpAndSettle();
    final places = [
      for (final text in [
        _en.friendCancelRequest,
        _en.profileChat,
        _en.filmSuggest,
      ])
        tester.getTopLeft(find.text(text)),
    ];
    for (var i = 1; i < places.length; i++) {
      expect(places[i].dy > places[i - 1].dy || places[i].dx > places[i - 1].dx,
          isTrue);
    }
    // Ending a friendship asks first.
    await tester.tap(find.text(_en.friendCancelRequest));
    await tester.pumpAndSettle();
    expect(find.text(_en.unfollowConfirm('otheruser')), findsOneWidget);
    await tester.tap(find.byKey(const Key('unfollow-confirm')));
    await tester.pumpAndSettle();
    expect(asked, ['PUT', 'DELETE']);
    expect(find.text(_en.friendAccept), findsOneWidget);
    expect(find.text(_en.profileChat), findsNothing);
  });

  testWidgets('a refused follow goes back and says so', (tester) async {
    final client = MockClient((request) async =>
        request.url.path == '/api/social/users/9/follow'
            ? http.Response('{}', 500, headers: _json)
            : http.Response(_otherBody, 200, headers: _json));
    await _pump(tester, client, userId: 9);
    await tester.pumpAndSettle();
    await tester.tap(find.text(_en.friendAdd));
    await tester.pumpAndSettle();
    expect(find.text(_en.friendActionFailed), findsOneWidget);
    expect(find.text(_en.friendAdd), findsOneWidget);
  });

  testWidgets('public profile renders film shelves and takes from its content',
      (tester) async {
    final client = MockClient((request) async {
      if (request.url.path == '/api/account/users/9/content') {
        return http.Response(
            jsonEncode({
              'shelves': {
                'top_5': [
                  {'film_id': 'tt1234567', 'title': 'First film'}
                ],
                'watched': [
                  {'film_id': 'tt2345678', 'title': 'Watched film'}
                ],
                'watchlist': [],
              },
              'lists': [],
              'takes': [
                {
                  'id': 42,
                  'author_id': 9,
                  'author_name': 'otheruser',
                  'body': 'A memorable scene',
                  'film': {'film_id': 'tt1234567', 'title': 'First film'},
                }
              ],
            }),
            200,
            headers: _json);
      }
      return http.Response(_otherBody, 200, headers: _json);
    });
    await _pump(tester, client, userId: 9);
    await tester.pumpAndSettle();
    expect(find.text(_en.profileTopFive), findsOneWidget);
    expect(find.byKey(const ValueKey('top5-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('wall-tt2345678')), findsOneWidget);
    // Takes is the second tab.
    await _openTab(tester, 1);
    expect(find.text('A memorable scene'), findsOneWidget);
    expect(find.byType(ProfileTakes), findsOneWidget);
    // The film leads, the words follow.
    expect(tester.getTopLeft(find.text('First film').last).dy,
        lessThan(tester.getTopLeft(find.text('A memorable scene')).dy));
  });

  testWidgets('activity is on a friend\'s profile and is asked of no one else',
      (tester) async {
    for (final friendship in ['friends', 'none', 'outgoing', 'incoming']) {
      final asked = <String>[];
      final client = MockClient((request) async {
        asked.add(request.url.path);
        if (request.url.path.endsWith('/activity')) {
          return http.Response(
              jsonEncode({'items': [], 'next': null, 'shared': null}), 200,
              headers: _json);
        }
        return http.Response(
            jsonEncode({
              ...jsonDecode(_otherBody) as Map<String, dynamic>,
              'friendship': friendship,
            }),
            200,
            headers: _json);
      });
      await _pump(tester, client, userId: 9);
      await tester.pumpAndSettle();
      final isFriend = friendship == 'friends';
      expect(_tabs(tester), [
        _en.navProfile,
        _en.profileStatReviews,
        if (isFriend) _en.activityTab,
      ]);
      if (isFriend) await _openTab(tester, 2);
      expect(asked.contains('/api/account/users/9/activity'), isFriend);
      expect(find.text(_en.activityEmpty('otheruser')),
          isFriend ? findsOneWidget : findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the more menu opens the block dialog and No closes it',
      (tester) async {
    final client = MockClient((request) async {
      return http.Response(_otherBody, 200, headers: _json);
    });
    await _pump(tester, client, userId: 9);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(_en.profileMoreTooltip));
    await tester.pumpAndSettle();

    expect(find.text(_en.profileBlockTitle), findsOneWidget);
    expect(find.text(_en.profileBlockReasonHint), findsOneWidget);
    expect(
      tester
          .widget<GameButton>(
            find.widgetWithText(GameButton, _en.profileBlockYes),
          )
          .onPressed,
      isNull,
    );

    await tester.tap(find.text(_en.profileBlockNo));
    await tester.pumpAndSettle();

    expect(find.text(_en.profileBlockTitle), findsNothing);
  });

  testWidgets('a friend profile suggests a movie with that friend preselected',
      (tester) async {
    final client = MockClient((request) async {
      switch (request.url.path) {
        case '/api/social/me/connections':
          return http.Response(
            jsonEncode({
              'following': [],
              'followers': [],
              'friends': [
                {'id': 9, 'username': 'otheruser', 'avatar': null},
                {'id': 10, 'username': 'milo', 'avatar': null},
              ],
            }),
            200,
            headers: _json,
          );
        case '/api/social/notifications':
          return http.Response(_notificationsBody, 200, headers: _json);
        default:
          return http.Response(
            jsonEncode({
              'id': 9,
              'username': 'otheruser',
              'friendship': 'friends',
              'stats': {'watched': 10, 'watchlist': 1, 'reviews': 0},
            }),
            200,
            headers: _json,
          );
      }
    });
    await _pump(tester, client, userId: 9);
    await tester.pumpAndSettle();

    await _scrollTo(tester, _en.filmSuggest);
    await tester.tap(find.text(_en.filmSuggest));
    await tester.pumpAndSettle();

    expect(find.byType(MovieSuggestionScreen), findsOneWidget);
    expect(
      tester
          .widget<CheckboxListTile>(
            find.widgetWithText(CheckboxListTile, 'otheruser'),
          )
          .value,
      isTrue,
    );
    expect(
      tester
          .widget<CheckboxListTile>(
              find.widgetWithText(CheckboxListTile, 'milo'))
          .value,
      isFalse,
    );
  });

  testWidgets(
      'another user profile has the same layout plus their films, read only',
      (tester) async {
    final patches = <String>[];
    final client = MockClient((request) async {
      if (request.method == 'PATCH') patches.add(request.url.path);
      if (request.url.path == '/api/account/users/9/content') {
        return http.Response(
            jsonEncode({'shelves': {}, 'lists': [], 'takes': []}), 200,
            headers: _json);
      }
      return http.Response(_otherBody, 200, headers: _json);
    });
    await _pump(tester, client, userId: 9);
    await tester.pumpAndSettle();

    expect(_tabs(tester), [
      _en.navProfile,
      _en.profileStatReviews,
    ]);
    expect(find.text(_en.profileTheirNoFilms), findsOneWidget);
    // Nothing to edit: no gear, no photo or bio editing, no cover.
    expect(find.byTooltip(_en.profileSettingsTooltip), findsNothing);
    expect(find.byTooltip(_en.profileEditBio), findsNothing);
    expect(find.text(_en.profileAddBio), findsNothing);
    expect(find.byKey(const ValueKey('profile-cover')), findsNothing);

    expect(patches, isEmpty);
  });

  testWidgets('your own profile leaves your top 5 to Collections',
      (tester) async {
    final requests = <String>[];
    final client = MockClient((request) async {
      requests.add(request.url.path);
      return _ownApi(request);
    });
    await _pump(tester, client);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('profile-top5')), findsNothing);
    expect(requests, isNot(contains('/api/account/users/7/content')));
  });

  testWidgets('others see the five faves all the same size, without places',
      (tester) async {
    final client = MockClient(
        (request) async => request.url.path == '/api/account/users/9/content'
            ? http.Response(
                jsonEncode({
                  'shelves': {
                    'top_5': [
                      for (var i = 1; i <= 5; i++)
                        {'film_id': 'tt$i', 'title': 'Film $i'},
                    ],
                  },
                }),
                200,
                headers: _json)
            : http.Response(_otherBody, 200, headers: _json));
    await _pump(tester, client, userId: 9);
    await tester.pumpAndSettle();
    final sizes = {
      for (var i = 1; i <= 5; i++)
        tester
            .getSize(find.byKey(ValueKey('top5-$i')))
            .width
            // The first is large on narrow windows, as in Collections.
            .round(),
    };
    expect(sizes, hasLength(1));
    for (final place in [1, 5]) {
      expect(
        find.descendant(
          of: find.byKey(ValueKey('top5-$place')),
          matching: find.text('$place'),
        ),
        findsNothing,
      );
    }
  });

  testWidgets('the photo stands over the edge of the cover', (tester) async {
    final client =
        MockClient((request) async => request.url.path == '/api/account/users/7'
            ? http.Response(
                jsonEncode({
                  ...jsonDecode(_profileBody) as Map<String, dynamic>,
                  'cover': 'http://example.test/c.png',
                }),
                200,
                headers: _json)
            : await _ownApi(request));
    await _pump(tester, client);
    await tester.pumpAndSettle();
    final cover = tester.getRect(find.byKey(const ValueKey('profile-cover')));
    final photo = tester.getRect(find.byKey(const Key('profile-photo')));
    expect(cover.top, 0);
    expect(photo.top, lessThan(cover.bottom));
    expect(photo.bottom, greaterThan(cover.bottom));
    expect(tester.getRect(find.text('cinephile')).top,
        lessThan(photo.bottom + 30));
    expect(find.byKey(const Key('profile-add-cover')), findsNothing);
  });

  testWidgets('Edit profile saves the bio and closes', (tester) async {
    final bodies = <Object?>[];
    final client = MockClient((request) async {
      if (request.method == 'PATCH') {
        bodies.add(jsonDecode(request.body));
        return http.Response(_profileBody, 200, headers: _json);
      }
      return _ownApi(request);
    });
    await _pump(tester, client);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile-edit-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const Key('profile-bio-field')), ' Films at midnight ');
    final save = find.byKey(const Key('profile-save'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(bodies, [
      {'bio': 'Films at midnight'},
    ]);
    expect(find.byType(ProfileEditSheet), findsNothing);
  });

  testWidgets('a bio that could not be saved stays open and says so',
      (tester) async {
    final client = MockClient((request) async => request.method == 'PATCH'
        ? http.Response('{}', 500, headers: _json)
        : await _ownApi(request));
    await _pump(tester, client);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(_en.profileEditBio));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('profile-bio-field')), 'Hi');
    final save = find.byKey(const Key('profile-save'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('profile-edit-failed')), findsOneWidget);
    expect(find.text('Hi'), findsOneWidget);
  });

  testWidgets('a new cover is uploaded from Edit profile and shows on the page',
      (tester) async {
    var uploads = 0;
    final client = MockClient((request) async {
      if (request.method == 'PATCH') {
        uploads++;
        return http.Response('{}', 200, headers: _json);
      }
      if (request.url.path == '/api/account/users/7' && uploads > 0) {
        return http.Response(
            jsonEncode({
              ...jsonDecode(_profileBody) as Map<String, dynamic>,
              'cover': 'http://example.test/c.png',
            }),
            200,
            headers: _json);
      }
      return _ownApi(request);
    });
    await _pump(tester, client,
        pickImage: () async => XFile.fromData(Uint8List.fromList([1, 2, 3]),
            name: 'c.png', mimeType: 'image/png'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('profile-cover')), findsNothing);

    await tester.tap(find.byKey(const Key('profile-edit-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile-change-cover')));
    // The button behind turns while the choice of covers is open.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const Key('cover-photo')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(uploads, 0);
    await tester.tap(find.byKey(const Key('cover-save')));
    await tester.pumpAndSettle();

    expect(uploads, 1);
    expect(find.text(_en.profileChangeCover), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-cover'), skipOffstage: false),
        findsOneWidget);
  });

  testWidgets('Chat opens the conversation with a friend', (tester) async {
    final client =
        MockClient((request) async => request.url.path == '/api/account/profile'
            ? http.Response(_meBody, 200, headers: _json)
            : http.Response(
                jsonEncode({
                  ...jsonDecode(_otherBody) as Map<String, dynamic>,
                  'friendship': 'friends',
                }),
                200,
                headers: _json));
    await _pump(tester, client,
        userId: 9,
        messaging: FakeMessagingRepository(
            me: const ChatUser(id: 7, username: 'cinephile')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_en.profileChat));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ChatScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  for (final (name, size, locale) in [
    ('a small phone', const Size(320, 640), const Locale('fr')),
    ('a phone in Arabic', const Size(390, 844), const Locale('ar')),
    ('a wide window', const Size(1280, 900), const Locale('ru')),
  ]) {
    testWidgets('fits $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(tester, MockClient(_ownApi), locale: locale);
      await tester.pumpAndSettle();
      // Stats is checked on its own: it reads lists of its own.
      for (var tab = 0; tab < 2; tab++) {
        await _openTab(tester, tab);
      }
      await tester
          .ensureVisible(find.byKey(const ValueKey('profile-settings-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('profile-settings-button')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
