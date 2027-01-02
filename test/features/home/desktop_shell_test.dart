import 'package:film_wise_mobile/core/widgets/brand.dart';
import 'package:film_wise_mobile/core/layout/window_size.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/theme/home_look.dart';
import 'package:film_wise_mobile/core/widgets/paper_grain.dart';
import 'package:film_wise_mobile/features/articles/data/article.dart';
import 'package:film_wise_mobile/features/articles/data/article_repository.dart';
import 'package:film_wise_mobile/features/film_reviews/domain/take_tag.dart';
import 'package:film_wise_mobile/features/home/bloc/home_bloc.dart';
import 'package:film_wise_mobile/features/home/bloc/home_screen_event.dart';
import 'package:film_wise_mobile/features/home/data/home_repository.dart';
import 'package:film_wise_mobile/features/home/views/home_screen.dart';
import 'package:film_wise_mobile/features/home/views/tabs/explore_tab.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/calm_composer.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/compose_line.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/phone_bars.dart';
import 'package:film_wise_mobile/features/home/views/widgets/desktop_side_nav.dart';
import 'package:film_wise_mobile/features/messaging/data/messaging_models.dart';
import 'package:film_wise_mobile/features/messaging/data/messaging_repository.dart';
import 'package:film_wise_mobile/features/messaging/views/inbox_sheets.dart';
import 'package:film_wise_mobile/features/social/data/social_models.dart';
import 'package:film_wise_mobile/features/social/data/social_repository.dart';
import 'package:film_wise_mobile/features/stories/data/friend_story.dart';
import 'package:film_wise_mobile/features/stories/data/story_repository.dart';
import 'package:film_wise_mobile/features/stories/views/story_circles.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The logo with its name; the phone bar's button has the bee alone.
final _logo =
    find.byWidgetPredicate((widget) => widget is BrandLogo && !widget.nameless);

final _en = lookupAppLocalizations(const Locale('en'));

class _NoArticles implements ArticleRepository {
  const _NoArticles();

  @override
  Future<List<LatestArticle>> fetchLatest() async => const [];
}

class _Friends extends Fake implements SocialRepository {
  @override
  Future<Connections> connections() async => const Connections(
        friends: [SocialUser(id: 2, username: 'friend')],
        following: [],
        followers: [],
      );

  @override
  Future<NotificationsPage> notifications() async =>
      NotificationsPage.fromJson(const {});

  @override
  Future<int> unreadNotifications() async => 0;
}

class _OneStory implements StoryRepository {
  int asked = 0;

  @override
  Future<List<FriendStory>> fetchFriendStories() async {
    asked++;
    return [
      FriendStory(userId: 2, username: 'friend', items: [
        StoryItem(
          kind: StoryKind.take,
          id: 1,
          takeId: 1,
          tag: TakeTag.review,
          body: 'Loved it',
          createdAt: DateTime.utc(2026, 11, 17),
        ),
      ]),
    ];
  }
}

const _me = ChatUser(id: 1, username: 'me');
const _friend = ChatUser(id: 2, username: 'friend');
const _groupMember = ChatUser(id: 3, username: 'group member');

FakeMessagingRepository _messaging() => FakeMessagingRepository(
      me: _me,
      conversations: [
        Conversation(
          id: 10,
          kind: ConversationKind.direct,
          title: 'friend',
          members: const [_me, _friend],
          updatedAt: DateTime.utc(2026, 11, 17),
        ),
        Conversation(
          id: 11,
          kind: ConversationKind.group,
          title: 'Film club',
          members: const [_me, _groupMember],
          updatedAt: DateTime.utc(2026, 11, 17),
        ),
      ],
      messages: {
        10: [
          ChatMessage(
            id: 100,
            body: 'Hello',
            sender: _friend,
            createdAt: DateTime.utc(2026, 11, 17),
          ),
        ],
      },
    );

/// Home at a window [size], as a guest so no account calls are made.
Future<void> _pumpHome(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final bloc = HomeBloc(
    repository: FakeHomeRepository(),
    gateway: FakePointsGateway(),
  )..add(const HomeStarted());
  addTearDown(bloc.close);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider.value(
      value: bloc,
      child: const HomeScreen(signedIn: false, articles: _NoArticles()),
    ),
  ));
  // Sections keep animating; pump frames instead of settling.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  for (final size in const [Size(390, 844), Size(1440, 900)]) {
    testWidgets("What's new? opens the topic form at ${size.width}",
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bloc = HomeBloc(
        repository: FakeHomeRepository(),
        gateway: FakePointsGateway(),
      )..add(const HomeStarted());
      addTearDown(bloc.close);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider.value(
          value: bloc,
          child: HomeScreen(
            articles: const _NoArticles(),
            messaging: _messaging(),
          ),
        ),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(CalmComposer), findsNothing);

      await tester.tap(find.text(_en.homeWhatsNew));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(CalmComposer), findsOneWidget);
      // The form takes the line's place.
      expect(find.byType(ComposeLine), findsNothing);
    });
  }

  testWidgets("guests get no What's new? line", (tester) async {
    await _pumpHome(tester, const Size(1440, 900));
    expect(find.byType(ComposeLine), findsNothing);
  });

  for (final size in const [Size(390, 844), Size(1440, 900)]) {
    testWidgets('Explore shows no friends\' stories at ${size.width}',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bloc = HomeBloc(
        repository: FakeHomeRepository(),
        gateway: FakePointsGateway(),
      )..add(const HomeStarted());
      addTearDown(bloc.close);
      final stories = _OneStory();
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider.value(
          value: bloc,
          child: HomeScreen(
            articles: const _NoArticles(),
            messaging: _messaging(),
            stories: stories,
          ),
        ),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(stories.asked, greaterThan(0));
      expect(find.byType(ExploreTab), findsOneWidget);
      expect(find.byType(StoryStrip), findsNothing);
      expect(find.text(_en.storiesTitle), findsNothing);

      // Wide windows still have them in Messages.
      if (size.width > 1000) {
        await tester.tap(find.descendant(
          of: find.byKey(const ValueKey('desktop-side-nav')),
          matching: find.text(_en.homeInboxTitle),
        ));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.byType(StoryStrip), findsOneWidget);
      }
    });
  }

  test('window size classes follow the Material 3 breakpoints', () {
    expect(WindowSizeClass.forWidth(390), WindowSizeClass.compact);
    expect(WindowSizeClass.forWidth(700), WindowSizeClass.medium);
    expect(WindowSizeClass.forWidth(1024), WindowSizeClass.expanded);
    expect(WindowSizeClass.forWidth(1280), WindowSizeClass.large);
    expect(WindowSizeClass.forWidth(1920), WindowSizeClass.extraLarge);
    expect(WindowSizeClass.medium.hasSideNav, isFalse);
    expect(WindowSizeClass.expanded.hasSideNav, isTrue);
    expect(WindowSizeClass.expanded.hasNavLabels, isFalse);
    expect(WindowSizeClass.large.hasNavLabels, isTrue);
  });

  testWidgets('a phone-width window keeps the bottom bar and the wordmark',
      (tester) async {
    await _pumpHome(tester, const Size(390, 844));

    expect(find.byType(PhoneNavBar), findsOneWidget);
    expect(find.byKey(const ValueKey('desktop-side-nav')), findsNothing);
    expect(_logo, findsOneWidget);
  });

  testWidgets('a 1024 pt window gets an icon rail instead of the bottom bar',
      (tester) async {
    await _pumpHome(tester, const Size(1024, 768));

    expect(find.byType(PhoneNavBar), findsNothing);
    final nav = find.byKey(const ValueKey('desktop-side-nav'));
    expect(tester.getSize(nav).width, DesktopSideNav.railWidth);
    // Icons only: names are tooltips, not text.
    expect(find.descendant(of: nav, matching: find.text(_en.homeTabExplore)),
        findsNothing);
    expect(find.byTooltip(_en.homeTabExplore), findsOneWidget);
    expect(find.byTooltip(_en.navHome), findsNothing);
  });

  testWidgets('a 1280 pt window labels the side nav and drops the header row',
      (tester) async {
    await _pumpHome(tester, const Size(1280, 800));

    final nav = find.byKey(const ValueKey('desktop-side-nav'));
    expect(tester.getSize(nav).width, DesktopSideNav.labelledWidth);
    expect(find.descendant(of: nav, matching: find.text(_en.homeTabExplore)),
        findsOneWidget);
    // Challenges, like Inbox, is for signed-in people only.
    expect(find.descendant(of: nav, matching: find.text(_en.navChallenges)),
        findsNothing);
    // The brand shows once, on top of the side panel.
    expect(_logo, findsOneWidget);
  });

  testWidgets('wide windows open on Explore, with its own side column',
      (tester) async {
    await _pumpHome(tester, const Size(1800, 900));

    // No You / Inbox / Collections bar: the side nav has those.
    expect(find.text(_en.homeTabYou), findsNothing);
    expect(find.byType(ExploreTab), findsOneWidget);
    expect(find.byKey(const ValueKey('explore-side')), findsOneWidget);
    expect(find.byKey(const ValueKey('desktop-right-rail')), findsNothing);
    // They are centred together.
    final posts =
        tester.getRect(find.byKey(const ValueKey('explore-feed-column')));
    final side = tester.getRect(find.byKey(const ValueKey('explore-side')));
    expect(posts.width, PageWidth.main);
    // Its edges are those of the other pages.
    expect(side.right - posts.left, PageWidth.page);
    // It starts under the filter bar, not beside it.
    final kinds = tester.getRect(find.byKey(const ValueKey('explore-kinds')));
    expect(side.top, greaterThan(kinds.bottom));
    expect(
      (posts.left + side.right) / 2,
      moreOrLessEquals((DesktopSideNav.labelledWidth + 1800) / 2, epsilon: 1),
    );
  });

  testWidgets('Explore is the front page, and stays open when a window grows',
      (tester) async {
    await _pumpHome(tester, const Size(390, 844));
    expect(find.byType(ExploreTab), findsOneWidget);
    tester.view.physicalSize = const Size(1280, 800);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(ExploreTab), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Create sits under the destinations and offers a take or a list',
      (tester) async {
    for (final labels in [true, false]) {
      final picked = <String>[];
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Row(children: [
            DesktopSideNav(
              showLabels: labels,
              items: [
                DesktopNavItem(
                  icon: Icons.add_box_outlined,
                  label: _en.homeQuickActionAddFilm,
                  onTap: () {},
                ),
              ],
              footer: const [],
              action: DesktopNavAction(
                icon: Icons.add,
                label: _en.navCreate,
                choices: [
                  DesktopNavChoice(
                    key: const ValueKey('choice-take'),
                    icon: Icons.edit,
                    title: _en.navCreateTake,
                    subtitle: _en.navCreateTakeHint,
                    onTap: () => picked.add('take'),
                  ),
                  DesktopNavChoice(
                    key: const ValueKey('choice-list'),
                    icon: Icons.list,
                    title: _en.navCreateList,
                    subtitle: _en.navCreateListHint,
                    onTap: () => picked.add('list'),
                  ),
                ],
              ),
            ),
          ]),
        ),
      ));
      final button = find.byKey(const ValueKey('desktop-nav-new-take'));
      expect(button, findsOneWidget);
      // Labelled nav: the word shows; icon rail: it is the tooltip.
      expect(find.text(_en.navCreate), labels ? findsOneWidget : findsNothing);
      expect(
        tester.getTopLeft(button).dy,
        greaterThan(
            tester.getBottomLeft(find.byIcon(Icons.add_box_outlined)).dy),
      );

      // Nothing happens until a choice is picked.
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text(_en.navCreateTakeHint), findsOneWidget);
      expect(find.text(_en.navCreateListHint), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('choice-list')));
      await tester.pumpAndSettle();
      // The menu closes once a choice is made.
      expect(find.text(_en.navCreateListHint), findsNothing);

      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('choice-take')));
      await tester.pumpAndSettle();
      expect(picked, ['list', 'take']);
    }
  });

  testWidgets('guests see the same page with the ways in instead of Post',
      (tester) async {
    await _pumpHome(tester, const Size(1280, 800));
    expect(find.byKey(const ValueKey('guest-welcome')), findsOneWidget);
    expect(find.byKey(const ValueKey('calm-sign-in')), findsOneWidget);
    expect(find.byKey(const ValueKey('calm-join')), findsOneWidget);
    for (final key in ['calm-post', 'calm-notifications', 'calm-profile']) {
      expect(find.byKey(ValueKey(key)), findsNothing, reason: key);
    }
    final nav = find.byKey(const ValueKey('desktop-side-nav'));
    for (final label in [_en.homeInboxTitle, _en.homeCollectionsTitle]) {
      expect(find.descendant(of: nav, matching: find.text(label)), findsNothing,
          reason: label);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('pages open in the centre column on wide windows only',
      (tester) async {
    // The centre column has its own navigator next to the app's.
    await _pumpHome(tester, const Size(1280, 800));
    expect(find.byType(Navigator), findsNWidgets(2));

    await _pumpHome(tester, const Size(390, 844));
    expect(find.byType(Navigator), findsOneWidget);
  });

  testWidgets('Inbox fills the desktop shell at 1280 and 1920 pixels',
      (tester) async {
    for (final size in [
      const Size(1280, 900),
      const Size(1920, 1080),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bloc = HomeBloc(
        repository: FakeHomeRepository(),
        gateway: FakePointsGateway(),
      )..add(const HomeStarted());
      addTearDown(bloc.close);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider.value(
          value: bloc,
          child: HomeScreen(
            signedIn: true,
            messaging: _messaging(),
            articles: const _NoArticles(),
          ),
        ),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.tap(find.text(_en.homeInboxTitle).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      final layout = find.byKey(const Key('inbox-full-height-layout'));
      final listPane = find.byKey(const Key('inbox-list-pane'));
      final conversationPane = find.byKey(const Key('inbox-conversation-pane'));
      final groupRail = find.byKey(const Key('inbox-folders'));
      expect(find.byKey(const ValueKey('desktop-right-rail')), findsNothing);
      expect(layout, findsOneWidget);
      // Everything sits under the signed-in top bar.
      final height = size.height - HomeLook.barHeight;
      expect(tester.getSize(layout).height, height);
      expect(
        tester.getTopLeft(layout).dx + tester.getSize(layout).width,
        size.width,
      );
      expect(tester.getSize(listPane).width, 340);
      expect(tester.getSize(groupRail).width, 76);
      expect(tester.getSize(groupRail).height, height);
      expect(tester.getSize(conversationPane).height, height);
      final actionKeys = [
        const Key('inbox-search-field'),
        const Key('inbox-add-friend'),
        const Key('inbox-create'),
      ];
      for (final key in actionKeys) {
        expect(tester.getSize(find.byKey(key)).height, 44);
      }
      expect(
        tester.getTopLeft(find.byKey(actionKeys.first)).dx,
        tester.getTopLeft(find.byKey(const Key('inbox-title'))).dx,
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('conversation-10'))).height,
        68,
      );

      await tester.tap(find.byKey(const ValueKey('conversation-10')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const ValueKey('chat-pane-10')), findsOneWidget);
      final header = find.byKey(const Key('chat-pane-header'));
      expect(tester.getSize(header).height, 72);
      expect(
        tester.getRect(find.byKey(const Key('chat-pane-title'))).center.dy,
        closeTo(tester.getRect(header).center.dy, 1),
      );
      expect(
        tester
            .widget<SingleChildScrollView>(
              find.byKey(const Key('chat-message-list')),
            )
            .padding,
        const EdgeInsets.fromLTRB(10, 76, 10, 10),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('chat-pane-10'))).height,
        height,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Explore runs on under the see-through top bar', (tester) async {
    for (final size in const [Size(390, 844), Size(1440, 900)]) {
      await _pumpHome(tester, size);
      final bar = tester.getRect(size.width < 800
          ? find.byKey(const ValueKey('phone-top-bar'))
          : find.byKey(const ValueKey('calm-top-bar')));
      final feed = tester.getRect(find.byKey(const ValueKey('explore-feed')));
      expect(feed.top, bar.top);
      // What comes first starts below it.
      expect(tester.getRect(find.byKey(const ValueKey('guest-welcome'))).top,
          greaterThanOrEqualTo(bar.bottom));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('every Inbox button leaves the Inbox in place', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = HomeBloc(
      repository: FakeHomeRepository(),
      gateway: FakePointsGateway(),
    )..add(const HomeStarted());
    addTearDown(bloc.close);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider.value(
        value: bloc,
        child: HomeScreen(
          messaging: _messaging(),
          social: _Friends(),
          articles: const _NoArticles(),
        ),
      ),
    ));
    Future<void> wait() async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
    }

    Future<void> tap(String key) async {
      await tester.tap(find.byKey(Key(key)));
      await wait();
      expect(tester.takeException(), isNull, reason: key);
    }

    void inboxIsThere(String after) {
      expect(find.byKey(const Key('inbox-list-pane')).hitTestable(),
          findsOneWidget,
          reason: after);
    }

    /// Closes the pop-up on top with a click beside it.
    Future<void> clickAway(String after) async {
      await tester.tapAt(const Offset(1430, 890));
      await wait();
      expect(find.byKey(const ValueKey('app-panel')), findsNothing,
          reason: after);
      inboxIsThere(after);
    }

    await wait();
    await tester.tap(find.text(_en.homeInboxTitle).first);
    await wait();
    inboxIsThere('opening');

    // The pencil: every choice opens its own window over the Inbox.
    for (final choice in InboxCreate.values) {
      await tap('inbox-create');
      await tap('inbox-create-${choice.name}');
      expect(find.byKey(const ValueKey('app-panel')), findsOneWidget,
          reason: choice.name);
      await clickAway(choice.name);
    }
    await tap('inbox-empty-new');
    await tap('pick-friend-2');
    inboxIsThere('a friend picked');
    expect(find.byKey(const ValueKey('chat-pane-10')), findsOneWidget);

    // A chat's own menu, by right-click.
    for (final option in ['pin', 'mute', 'unread']) {
      await tester.tap(find.byKey(const ValueKey('conversation-11')),
          buttons: kSecondaryMouseButton);
      await wait();
      await tap('chat-option-$option');
      inboxIsThere(option);
    }
    for (final option in ['clear', 'block', 'delete']) {
      await tester.tap(find.byKey(const ValueKey('conversation-10')),
          buttons: kSecondaryMouseButton);
      await wait();
      await tap('chat-option-$option');
      expect(find.byKey(const Key('confirm-action')), findsOneWidget);
      await clickAway(option);
    }

    // Inside a chat.
    for (final choice in ['movie', 'poll']) {
      await tap('chat-attach');
      await tap('attach-$choice');
      await clickAway(choice);
    }
    await tap('chat-emoji');
    expect(find.byKey(const Key('emoji-panel')), findsOneWidget);
    await tap('chat-emoji');
    await tester.tap(find.text('Hello').last, buttons: kSecondaryMouseButton);
    await wait();
    await tap('hold-reply');
    expect(find.byKey(const Key('reply-bar')), findsOneWidget);
    inboxIsThere('reply');
    await tap('chat-menu');
    await tap('chat-menu-mute');
    inboxIsThere('mute from the chat');
    await tap('chat-menu');
    await tap('chat-menu-report');
    await clickAway('report');

    // Deleting for real takes the chat away and nothing else.
    await tap('chat-menu');
    await tap('chat-menu-delete');
    await tap('confirm-action');
    inboxIsThere('deleted');
    expect(find.byKey(const ValueKey('conversation-10')), findsNothing);
    expect(find.byKey(const Key('chat-pane-empty')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a new Home keeps its clean surface when the old one closes',
      (tester) async {
    await _pumpHome(tester, const Size(1280, 800));
    expect(PaperGrain.hidden.value, isTrue);
    final home = find.byType(HomeScreen);
    final bloc = tester.element(home).read<HomeBloc>();
    Navigator.of(tester.element(home)).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: const HomeScreen(signedIn: false, articles: _NoArticles()),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(home, findsOneWidget);
    expect(PaperGrain.hidden.value, isTrue);
  });

  group('signed in on a wide window', () {
    Future<void> pumpSignedIn(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bloc = HomeBloc(
        repository: FakeHomeRepository(),
        gateway: FakePointsGateway(),
      )..add(const HomeStarted());
      addTearDown(bloc.close);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider.value(
          value: bloc,
          child: HomeScreen(
            messaging: _messaging(),
            articles: const _NoArticles(),
          ),
        ),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('everything but search is in the side bar', (tester) async {
      await pumpSignedIn(tester, const Size(1280, 800));
      final nav = find.byKey(const ValueKey('desktop-side-nav'));
      for (final label in [
        _en.homeTabExplore,
        _en.homeInboxTitle,
        _en.homeCollectionsTitle,
        _en.navChallenges,
      ]) {
        expect(find.descendant(of: nav, matching: find.text(label)),
            findsOneWidget,
            reason: label);
      }
      expect(
          find.descendant(
              of: nav, matching: find.text(_en.homeQuickActionAddFilm)),
          findsNothing);
      for (final key in [
        'calm-theme',
        'calm-notifications',
        'calm-post',
        'calm-profile',
      ]) {
        expect(find.descendant(of: nav, matching: find.byKey(ValueKey(key))),
            findsOneWidget,
            reason: key);
      }
      expect(find.byKey(const ValueKey('calm-search')), findsOneWidget);
      expect(_logo, findsOneWidget);
      // The person is at the bottom, under Post.
      expect(
          tester.getTopLeft(find.byKey(const ValueKey('calm-profile'))).dy,
          greaterThan(tester
              .getBottomLeft(find.byKey(const ValueKey('calm-post')))
              .dy));
    });

    testWidgets('the side bar fits narrow and very low windows',
        (tester) async {
      for (final size in const [Size(900, 700), Size(1280, 420)]) {
        await pumpSignedIn(tester, size);
        expect(tester.takeException(), isNull, reason: '$size');
        expect(find.byKey(const ValueKey('calm-profile')).hitTestable(),
            findsOneWidget,
            reason: '$size');
      }
    });

    testWidgets('Post opens the composer on Explore from another page',
        (tester) async {
      await pumpSignedIn(tester, const Size(1280, 800));
      await tester.tap(find.text(_en.homeInboxTitle));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('calm-composer')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('calm-post')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('calm-composer')), findsOneWidget);
    });

    testWidgets('"/" opens the search panel in place, but not while typing',
        (tester) async {
      await pumpSignedIn(tester, const Size(1280, 800));
      await tester.tap(find.byKey(const ValueKey('calm-post')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.sendKeyEvent(LogicalKeyboardKey.slash, character: '/');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('search-panel')), findsNothing);

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.slash, character: '/');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('search-panel')), findsOneWidget);
      // Still on the same page.
      expect(find.byType(ExploreTab), findsOneWidget);
      expect(find.byKey(const ValueKey('search-field')), findsNothing);
    });

    testWidgets('a click in the search field opens its panel', (tester) async {
      await pumpSignedIn(tester, const Size(1280, 800));
      expect(find.text('/'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('calm-search')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('search-panel')), findsOneWidget);
      expect(find.text('/'), findsNothing);
    });

    testWidgets('phones keep their layout', (tester) async {
      await pumpSignedIn(tester, const Size(390, 844));
      expect(find.byType(PhoneNavBar), findsOneWidget);
      expect(find.byKey(const ValueKey('calm-top-bar')), findsNothing);
    });
  });
}
