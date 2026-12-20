import 'package:film_wise_mobile/core/layout/window_size.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/widgets/sage_nav_bar/sage_nav_bar.dart';
import 'package:film_wise_mobile/features/articles/data/article.dart';
import 'package:film_wise_mobile/features/articles/data/article_repository.dart';
import 'package:film_wise_mobile/features/home/bloc/home_bloc.dart';
import 'package:film_wise_mobile/features/home/bloc/home_screen_event.dart';
import 'package:film_wise_mobile/features/home/data/home_repository.dart';
import 'package:film_wise_mobile/features/home/views/home_screen.dart';
import 'package:film_wise_mobile/features/home/views/widgets/desktop_right_rail.dart';
import 'package:film_wise_mobile/features/home/views/widgets/desktop_side_nav.dart';
import 'package:film_wise_mobile/features/messaging/data/messaging_models.dart';
import 'package:film_wise_mobile/features/messaging/data/messaging_repository.dart';
import 'package:film_wise_mobile/features/messaging/views/inbox_tab.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

class _NoArticles implements ArticleRepository {
  const _NoArticles();

  @override
  Future<List<LatestArticle>> fetchLatest() async => const [];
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
  test('window size classes follow the Material 3 breakpoints', () {
    expect(WindowSizeClass.forWidth(390), WindowSizeClass.compact);
    expect(WindowSizeClass.forWidth(700), WindowSizeClass.medium);
    expect(WindowSizeClass.forWidth(1024), WindowSizeClass.expanded);
    expect(WindowSizeClass.forWidth(1280), WindowSizeClass.large);
    expect(WindowSizeClass.forWidth(1920), WindowSizeClass.extraLarge);
    expect(WindowSizeClass.medium.hasSideNav, isFalse);
    expect(WindowSizeClass.expanded.hasSideNav, isTrue);
    expect(WindowSizeClass.expanded.hasNavLabels, isFalse);
    expect(WindowSizeClass.large.hasRightRail, isTrue);
  });

  testWidgets('a phone-width window keeps the bottom bar and the wordmark',
      (tester) async {
    await _pumpHome(tester, const Size(390, 844));

    expect(find.byType(SageNavBar), findsOneWidget);
    expect(find.byKey(const ValueKey('desktop-side-nav')), findsNothing);
    expect(find.text('FILMSAGE'), findsOneWidget);
  });

  testWidgets('a 1024 pt window gets an icon rail instead of the bottom bar',
      (tester) async {
    await _pumpHome(tester, const Size(1024, 768));

    expect(find.byType(SageNavBar), findsNothing);
    final nav = find.byKey(const ValueKey('desktop-side-nav'));
    expect(tester.getSize(nav).width, DesktopSideNav.railWidth);
    // Icons only: names are tooltips, not text.
    expect(find.descendant(of: nav, matching: find.text(_en.navHome)),
        findsNothing);
    expect(find.byTooltip(_en.navHome), findsOneWidget);
  });

  testWidgets('a 1280 pt window labels the side nav and drops the header row',
      (tester) async {
    await _pumpHome(tester, const Size(1280, 800));

    final nav = find.byKey(const ValueKey('desktop-side-nav'));
    expect(tester.getSize(nav).width, DesktopSideNav.labelledWidth);
    for (final label in [
      _en.navHome,
      _en.homeTabExplore,
      _en.homeQuickActionSearch,
      _en.homeCollectionsTitle,
      _en.notificationsTitle,
      _en.navProfile,
    ]) {
      expect(
          find.descendant(of: nav, matching: find.text(label)), findsOneWidget,
          reason: label);
    }
    // Challenges, like Inbox, is for signed-in people only.
    expect(find.descendant(of: nav, matching: find.text(_en.navChallenges)),
        findsNothing);
    // The brand lives in the side nav only.
    expect(find.text('FILMSAGE'), findsOneWidget);
    expect(find.descendant(of: nav, matching: find.text('FILMSAGE')), findsOne);
  });

  testWidgets('wide Home is the You page: no tab bar, rail beside it',
      (tester) async {
    await _pumpHome(tester, const Size(1280, 800));

    // No You / Inbox / Collections bar: the side nav has those.
    expect(find.text(_en.homeTabYou), findsNothing);
    // Films popular this week and upcoming live in the rail beside every
    // page (guests get upcoming only).
    expect(find.byKey(const ValueKey('desktop-right-rail')), findsOneWidget);
    expect(find.text(_en.homePopularThisWeekTitle), findsNothing);
    // The Pro banner is Explore's alone.
    expect(find.byKey(const ValueKey('pro-promo-card')), findsNothing);

    await tester.tap(find.text(_en.homeTabExplore).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('desktop-right-rail')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('desktop-right-rail')),
        matching: find.byKey(const ValueKey('pro-promo-card')),
      ),
      findsOneWidget,
    );
    // The banner takes 70% of the rail; the films share the rest.
    final pro = tester.getSize(find.byKey(const ValueKey('pro-promo-card')));
    final films =
        tester.getSize(find.byKey(const ValueKey('desktop-right-rail-films')));
    expect(pro.height / (pro.height + films.height), closeTo(.7, .02));
    // Explore's feed uses 65% of the centre column, centred.
    final centre = 1280 - DesktopSideNav.labelledWidth - DesktopRightRail.width;
    final feedColumn = find.byKey(const ValueKey('explore-feed-column'));
    expect(tester.getSize(feedColumn).width,
        moreOrLessEquals(centre * .65, epsilon: 1));
  });

  testWidgets('a big window caps the Explore feed at 620 pt', (tester) async {
    await _pumpHome(tester, const Size(1920, 1200));
    await tester.tap(find.text(_en.homeTabExplore).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // 65% of this centre column would be far wider; the cap wins.
    expect(
      tester.getSize(find.byKey(const ValueKey('explore-feed-column'))).width,
      620,
    );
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

  testWidgets('guests get no Create button', (tester) async {
    await _pumpHome(tester, const Size(1280, 800));
    expect(find.byKey(const ValueKey('desktop-nav-new-take')), findsNothing);
  });

  testWidgets('Create post covers the whole window, side columns included',
      (tester) async {
    await _pumpHome(tester, const Size(1280, 800));
    await tester.tap(find.text(_en.homeTabExplore).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byKey(const ValueKey('explore-composer-poll')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final scrim = tester.getRect(find.byKey(const ValueKey('composer-scrim')));
    expect(scrim.left, 0);
    expect(scrim.width, 1280);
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
      await tester.tap(find.text(_en.homeInboxTitle));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      final layout = find.byKey(const Key('inbox-full-height-layout'));
      final listPane = find.byKey(const Key('inbox-list-pane'));
      final conversationPane = find.byKey(const Key('inbox-conversation-pane'));
      final groupRail = find.byType(GroupRail);
      expect(find.byKey(const ValueKey('desktop-right-rail')), findsNothing);
      expect(layout, findsOneWidget);
      expect(tester.getSize(layout).height, size.height);
      expect(
        tester.getTopLeft(layout).dx + tester.getSize(layout).width,
        size.width,
      );
      expect(tester.getSize(listPane).width, 340);
      expect(tester.getSize(groupRail).width, 76);
      expect(tester.getSize(groupRail).height, size.height);
      expect(tester.getSize(conversationPane).height, size.height);
      final actionKeys = [
        const Key('inbox-search'),
        const Key('inbox-unread'),
        const Key('inbox-add-friend'),
        const Key('inbox-create'),
      ];
      for (final key in actionKeys) {
        expect(tester.getSize(find.byKey(key)).height, 44);
      }
      expect(
        tester.getTopLeft(find.byKey(actionKeys.first)).dx,
        tester.getTopLeft(find.byKey(const Key('inbox-filter-all'))).dx,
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
        const EdgeInsets.fromLTRB(10, 8, 10, 80),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('chat-pane-10'))).height,
        size.height,
      );
      expect(tester.takeException(), isNull);
    }
  });
}
