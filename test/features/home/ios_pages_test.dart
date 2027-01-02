import 'package:film_wise_mobile/core/widgets/brand.dart';
import 'package:film_wise_mobile/core/widgets/shimmer_loading.dart';
import 'package:film_wise_mobile/features/leaderboard/views/leaderboard_how_it_works_screen.dart';
import 'package:film_wise_mobile/features/movie_lists/presentation/create_movie_list_screen.dart';
import 'package:film_wise_mobile/features/popular/data/popular_film.dart';
import 'package:film_wise_mobile/features/popular/data/popular_repository.dart';
import 'package:film_wise_mobile/features/home/data/explore_feed.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/explore_side.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/features/browse/views/browse_menu.dart';
import 'package:film_wise_mobile/features/film_reviews/data/review_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/feed_subject.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take_tag.dart';
import 'package:film_wise_mobile/features/home/data/home_models.dart';
import 'package:film_wise_mobile/features/home/views/explore_page.dart';
import 'package:film_wise_mobile/features/movie_lists/data/movie_list_repository.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/calm_controls.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/ios_parts.dart';
import 'package:film_wise_mobile/features/messaging/data/messaging_models.dart';
import 'package:film_wise_mobile/features/messaging/data/messaging_repository.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/compose_line.dart';
import 'package:film_wise_mobile/features/messaging/views/chat_screen.dart';
import 'package:film_wise_mobile/features/messaging/views/chat_sheets.dart';
import 'package:film_wise_mobile/features/messaging/views/group_info_screen.dart';
import 'package:film_wise_mobile/features/messaging/views/inbox_tab.dart';
import 'package:film_wise_mobile/features/profile/data/challenge_repository.dart';
import 'package:film_wise_mobile/features/profile/views/challenge_editor_screen.dart';
import 'package:film_wise_mobile/features/profile/views/challenge_screen.dart';
import 'package:film_wise_mobile/features/social/data/social_models.dart';
import 'package:film_wise_mobile/features/social/data/social_repository.dart';
import 'package:film_wise_mobile/features/social/views/notices/notice_card.dart';
import 'package:film_wise_mobile/features/social/views/notifications_screen.dart';
import 'package:film_wise_mobile/core/theme/ios_icons.dart';
import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:film_wise_mobile/features/profile/views/challenges_screen.dart';
import 'package:film_wise_mobile/features/profile/views/profile_settings_screen.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/challenge_ios_card.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/profile_intro.dart';
import 'package:film_wise_mobile/features/profile/views/widgets/profile_layout.dart'
    show ProfileSettingsAction;
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../profile/challenge_fakes.dart';

final _ios = TargetPlatformVariant.only(TargetPlatform.iOS);
final _android = TargetPlatformVariant.only(TargetPlatform.android);

/// Narrow, long words, right to left, and large text.
const _shapes = [
  (Size(320, 640), Locale('de'), 1.0),
  (Size(390, 844), Locale('ar'), 1.0),
  (Size(390, 844), Locale('ru'), 1.6),
  // The same look on a tablet and beside a side panel, as the web has it.
  (Size(820, 1180), Locale('de'), 1.0),
  (Size(1280, 800), Locale('ar'), 1.3),
  (Size(1800, 1100), Locale('ru'), 1.0),
];

const _me = ChatUser(id: 1, username: 'me');
const _ana = ChatUser(id: 2, username: 'ana');

MockChallenges _challenges() {
  final repository = MockChallenges();
  when(repository.fetchAll).thenAnswer((_) async => [
        for (var i = 0; i < 5; i++)
          challenge('d$i', name: 'Director $i', group: 'directors'),
      ]);
  when(repository.fetchMine).thenAnswer((_) async => [
        challenge('c1', name: 'Heist month', watched: 1, joined: true),
        challenge('c2', name: 'My noir', joined: true, private: true),
        challenge('c3', name: 'Sunday films', invited: true),
      ]);
  when(repository.activity).thenAnswer((_) async => const []);
  return repository;
}

Widget _challengesPage() =>
    ChallengesScreen(repository: _challenges(), home: FakeHome());

Widget _inbox() => Scaffold(
      body: SingleChildScrollView(
        child: InboxTab(
          exitInset: (_) => 0,
          meId: _me.id,
          repository: FakeMessagingRepository(
            me: _me,
            conversations: [
              Conversation(
                id: 10,
                kind: ConversationKind.direct,
                title: 'ana with a rather long name for a phone',
                members: const [_me, _ana],
                lastMessage: ChatMessage(
                  id: 1,
                  body: 'Seen Heat yet?',
                  sender: _ana,
                  createdAt: DateTime.utc(2026, 11, 17),
                ),
                unread: 2,
                updatedAt: DateTime.utc(2026, 11, 17),
              ),
            ],
          ),
        ),
      ),
    );

Widget _intro({List<Widget> actions = const []}) => Scaffold(
      body: SingleChildScrollView(
        child: ProfileIntro(
          username: 'a_quite_long_name_here',
          avatarUrl: null,
          bio: 'Slow cinema, fast popcorn.',
          followers: 4,
          following: 12,
          gutter: 16,
          actions: actions,
        ),
      ),
    );

Widget _settings([VoidCallback? onTap]) => Scaffold(
      body: ProfileSettings(actions: [
        ProfileSettingsAction(
            icon: CupertinoIcons.rosette,
            label: 'Places',
            onTap: onTap ?? () {}),
        ProfileSettingsAction(
            icon: CupertinoIcons.square_arrow_right,
            label: 'Leave',
            onTap: () {},
            destructive: true),
      ]),
    );

class _Social extends Fake implements SocialRepository {
  @override
  Future<NotificationsPage> notifications() async => NotificationsPage(
        items: [
          const NotificationItem(
            id: 1,
            kind: NotificationKind.friendRequest,
            actor: ana,
            read: false,
            friendRequestId: 5,
          ),
          for (final read in [false, true])
            NotificationItem(
              id: read ? 2 : 3,
              kind: NotificationKind.takeMention,
              actor: bo,
              read: read,
              take: const TakeRef(
                  id: 1,
                  filmId: 'tt1',
                  tag: 'review',
                  body: 'Quiet, patient and devastating, all the way.'),
              createdAt: DateTime.now().subtract(const Duration(hours: 3)),
            ),
        ],
        unreadCount: 2,
      );
}

Widget _notifications() =>
    NotificationsScreen(repository: _Social(), onOpenUser: (_) {});

final _group = Conversation(
  id: 20,
  kind: ConversationKind.group,
  title: 'A film club with quite a long name',
  members: const [_me, _ana],
  updatedAt: DateTime.utc(2026, 11, 17),
);

Widget _chat() => ChatScreen(
      conversation: _group,
      meId: _me.id,
      repository: FakeMessagingRepository(
        me: _me,
        conversations: [_group],
        messages: {
          20: [
            for (final (i, sender) in [_ana, _me].indexed)
              ChatMessage(
                id: i + 1,
                body: 'Seen Heat yet? It is three hours, so we start early.',
                sender: sender,
                createdAt: DateTime.utc(2026, 11, 17),
              ),
          ],
        },
      ),
    );

Widget _groupInfo() => GroupInfoScreen(conversation: _group, meId: _me.id);

Widget _challengePage({int films = 3, bool joined = false}) {
  final repository = _challenges();
  final it = challenge(
    'c1',
    name: 'Everything by one very prolific director',
    joined: joined,
    mine: true,
    films: [for (var i = 0; i < films; i++) 'Film $i'],
  );
  when(() => repository.fetch(any())).thenAnswer((_) async => it);
  when(() => repository.members(any())).thenAnswer((_) async => const [
        ChallengeMember(user: bo, watched: 2, isFriend: true),
        ChallengeMember(user: ana, watched: 1),
      ]);
  when(() => repository.activity(any())).thenAnswer((_) async => const []);
  return ChallengeScreen(
      challengeKey: 'c1', repository: repository, home: FakeHome());
}

class _Reviews implements ReviewRepository {
  @override
  Future<List<FeedItem>> fetchExploreFeed(
          {int? before, TakeTag? tag, FeedSubject? subject}) async =>
      [
        for (var id = 1; id < 4 && before == null; id++)
          if (tag == null || tag == TakeTag.question)
            FeedItem(
              film: const Film(imdbId: 'tt1', title: 'Heat'),
              take: Take(
                id: id,
                authorId: 7,
                authorName: 'someone_with_a_long_name',
                isMine: false,
                reaction: null,
                body: 'Post $id, with enough words in it to need two lines.',
                votes: const {},
                myVotes: const {},
                commentCount: 12,
                isMostHelpful: false,
                tag: TakeTag.question,
                createdAt: DateTime.utc(2026, 12, id),
              ),
            ),
      ];

  @override
  Future<List<TakeComment>> fetchComments(int takeId) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Popular implements PopularRepository {
  @override
  Future<List<PopularFilm>> fetchThisWeek() async => [
        for (var i = 0; i < 15; i++)
          PopularFilm(filmId: 'tt$i', title: 'A film with a longer name $i'),
      ];

  @override
  Future<List<PopularFilm>> fetchWithFriends() async => const [];
}

/// Nothing arrives.
class _NoReviews extends _Reviews {
  @override
  Future<List<FeedItem>> fetchExploreFeed(
          {int? before, TakeTag? tag, FeedSubject? subject}) async =>
      throw Exception('offline');
}

Widget _explore() => Scaffold(
      body: ExplorePage(
        reviews: _Reviews(),
        movieLists: FakeMovieListRepository(),
        shelf: null,
        shell: ExploreShell(onCompose: () {}),
      ),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
    double text = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
            disableAnimations: true, textScaler: TextScaler.linear(text)),
        child: child!,
      ),
      home: page,
    ));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 20));
  }

  for (final (name, page) in <(String, Widget Function())>[
    ('Collections', _challengesPage),
    ('the Inbox', _inbox),
    (
      'a profile',
      () => _intro(actions: [CalmPill(text: 'Follow', onTap: () {})])
    ),
    ('the settings', _settings),
    ('Explore', _explore),
    ('notifications', _notifications),
    ('a group chat', _chat),
    ('a group\'s page', _groupInfo),
    ('a challenge', _challengePage),
    ('a long challenge', () => _challengePage(films: 9, joined: true)),
    (
      'the challenge form',
      () => Scaffold(body: ChallengeEditorScreen(repository: _challenges())),
    ),
    (
      'the compose line',
      () => Scaffold(body: ComposeLine(text: 'What film is it?', onTap: () {})),
    ),
    (
      'the browse menu',
      () => const Scaffold(body: SingleChildScrollView(child: BrowseMenu())),
    ),
    ('how it works', () => const LeaderboardHowItWorksScreen()),
    (
      'a new list',
      () => CreateMovieListScreen(
          repository: FakeMovieListRepository(), popular: _Popular()),
    ),
    (
      'every placeholder',
      () => Scaffold(
            body: ListView(children: [
              for (final shape in LoadingShape.values)
                SizedBox(height: 700, child: ShimmerLoading(shape)),
            ]),
          ),
    ),
  ]) {
    for (final (size, locale, text) in _shapes) {
      testWidgets('$name fits ${size.width} px in $locale at $text',
          variant: _ios, (tester) async {
        await pump(tester, page(), size: size, locale: locale, text: text);
        expect(tester.takeException(), isNull);
        await close(tester);
      });
    }
  }

  testWidgets('a kind of collection is a row, and its name opens the list',
      variant: _ios, (tester) async {
    await pump(tester, _challengesPage());
    final first = find.byKey(const ValueKey('challenge-d0'));
    final second = find.byKey(const ValueKey('challenge-d1'));
    await tester.scrollUntilVisible(first, 200,
        scrollable: find.byType(Scrollable).first);
    expect(tester.getTopLeft(second).dy, tester.getTopLeft(first).dy);
    expect(tester.getTopLeft(second).dx, greaterThan(200));

    final heading = find.byKey(const ValueKey('sagas-more-directors'));
    await tester.ensureVisible(heading);
    await tester.tap(
        find.descendant(of: heading, matching: find.byType(CalmTap)).first);
    await tester.pump();
    expect(tester.getTopLeft(second).dx, tester.getTopLeft(first).dx);
    expect(tester.getTopLeft(second).dy,
        greaterThan(tester.getBottomLeft(first).dy));
    await close(tester);
  });

  testWidgets('an invitation can still be accepted or declined', variant: _ios,
      (tester) async {
    await pump(tester, _challengesPage());
    expect(find.byKey(const ValueKey('challenge-accept-c3')), findsOneWidget);
    expect(find.byKey(const ValueKey('challenge-decline-c3')), findsOneWidget);
    await close(tester);
  });

  testWidgets('settings: a mode is ticked, languages wait until asked for',
      variant: _ios, (tester) async {
    final before = AppThemeMode.current.value;
    addTearDown(() => AppThemeMode.current.value = before);
    await pump(tester, _settings());
    await tester.tap(find.byKey(const Key('theme-light')));
    await tester.pump();
    expect(AppThemeMode.current.value, ThemeMode.light);
    expect(
        tester
            .widget<IosTick>(find.descendant(
                of: find.byKey(const Key('theme-light')),
                matching: find.byType(IosTick)))
            .on,
        isTrue);

    expect(find.byKey(const Key('language-fr')), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('language-open')));
    await tester.tap(find.byKey(const Key('language-open')));
    await tester.pump();
    expect(find.byKey(const Key('language-fr')), findsOneWidget);
    await close(tester);
  });

  testWidgets('chips say what is new and answer to a tap', variant: _ios,
      (tester) async {
    await pump(tester, _inbox());
    final unread = find.byKey(const Key('inbox-filter-unread'));
    expect(
        find.descendant(of: unread, matching: find.text('2')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('inbox-filter-groups')));
    await tester.tap(find.byKey(const Key('inbox-filter-groups')));
    await tester.pump();
    expect(find.byKey(const ValueKey('conversation-10')), findsNothing);
    await close(tester);
  });

  testWidgets('the solid bar keeps taps from the page behind it', variant: _ios,
      (tester) async {
    var behind = 0;
    final shown = ValueNotifier(false);
    addTearDown(shown.dispose);
    await pump(
      tester,
      Scaffold(
        body: Stack(children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => behind++,
            ),
          ),
          IosPageBar(title: 'maya', shown: shown),
        ]),
      ),
    );
    await tester.tapAt(const Offset(60, 30));
    expect(behind, 1);
    shown.value = true;
    await tester.pump();
    await tester.tapAt(const Offset(60, 30));
    expect(behind, 1);
  });

  testWidgets('a challenge: joining is the one large button, then it is gone',
      variant: _ios, (tester) async {
    await pump(tester, _challengePage());
    expect(find.byKey(const Key('challenge-join')), findsOneWidget);
    expect(find.byKey(const ValueKey('challenge-back')), findsOneWidget);
    await close(tester);
    await pump(tester, _challengePage(joined: true));
    expect(find.byKey(const Key('challenge-join')), findsNothing);
    expect(find.byKey(const Key('challenge-menu')), findsOneWidget);
    await close(tester);
  });

  testWidgets('notifications: parts count what is new and narrow the list',
      variant: _ios, (tester) async {
    await pump(tester, _notifications());
    expect(find.byType(NoticeCard), findsNWidgets(3));
    final friends = find.byKey(const ValueKey('notifications-part-friends'));
    await tester.ensureVisible(friends);
    await tester.pump();
    await tester.tap(friends);
    await tester.pump();
    expect(find.byType(NoticeCard), findsOneWidget);
    expect(find.byKey(const ValueKey('notification-1')), findsOneWidget);
    await close(tester);
  });

  for (final size in const [Size(390, 844), Size(1800, 1100)]) {
    testWidgets(
        'Explore at ${size.width} says with the bee that it could not '
        'load',
        variant: _ios, (tester) async {
      await pump(
        tester,
        Scaffold(
          body: ExplorePage(
            reviews: _NoReviews(),
            movieLists: FakeMovieListRepository(),
            shelf: null,
            shell: ExploreShell(onCompose: () {}),
          ),
        ),
        size: size,
      );
      final empty = find.byType(CalmEmpty);
      expect(empty, findsOneWidget);
      expect(find.descendant(of: empty, matching: find.byType(BrandLogo)),
          findsOneWidget);
      expect(find.byKey(const ValueKey('calm-empty-action')), findsOneWidget);
      await close(tester);
    });
  }

  testWidgets('Explore: posts are cards, and topics open their own chips',
      variant: _ios, (tester) async {
    await pump(tester, _explore());
    final posts = find.byWidgetPredicate((w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('explore-ground-'));
    expect(posts, findsWidgets);
    expect(find.byType(IosChips<ExploreKind>), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('explore-filter-topics')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(IosChips<ExploreKind>), findsNWidgets(2));
    await close(tester);
  });

  testWidgets('chat: + opens the choices as one group', variant: _ios,
      (tester) async {
    await pump(tester, _chat());
    await tester.tap(find.byKey(const Key('chat-attach')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
          of: find.byType(IosGroup), matching: find.byType(ChatMenuRow)),
      findsNWidgets(4),
    );
    await close(tester);
  });

  for (final (platform, icon) in [
    (_ios, CupertinoIcons.heart),
    (_android, BootstrapIcons.heart),
  ]) {
    testWidgets('one icon is named, each platform draws its own',
        variant: platform, (tester) async {
      late IconData drawn;
      await pump(tester, Builder(builder: (context) {
        drawn = platformIcon(context, BootstrapIcons.heart);
        return const SizedBox();
      }));
      expect(drawn, icon);
    });
  }

  testWidgets('other platforms keep their own look', variant: _android,
      (tester) async {
    await pump(tester, _challengesPage());
    expect(find.byType(ChallengeIosCard), findsNothing);
    expect(find.byType(IosTitle), findsNothing);
    expect(find.byType(CalmTabs<ChallengeFilter>), findsOneWidget);
    await close(tester);
  });
}
