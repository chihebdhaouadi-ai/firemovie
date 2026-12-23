import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/auth/auth_gate.dart';
import '../../../core/layout/center_navigator.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/l10n_context.dart';
import '../../../core/motion.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/routing/page_stack.dart';
import '../../../core/scroll_keys.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/collection_action_snackbar.dart';
import '../../../core/widgets/game_parts.dart';
import '../../../core/widgets/paper_grain.dart';
import '../../../core/widgets/sage_nav_bar/sage_nav_bar.dart';
import '../../../core/widgets/sage_nav_bar/sage_nav_models.dart';
import '../../film_reviews/data/review_repository.dart';
import '../../profile/data/profile_repository.dart';
import '../../social/data/social_repository.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_screen_event.dart';
import '../bloc/home_screen_state.dart';
import '../data/home_models.dart';
import '../../find/views/find_route_args.dart';
import '../../find/views/widgets/search_dropdown.dart';
import 'home_navigation.dart';
import 'explore_page.dart';
import 'home_tab.dart';
import 'tabs/films_tab.dart';
import 'tabs/friends_tab.dart';
import 'tabs/you_tab.dart';
import '../../articles/data/article_repository.dart';
import '../../news/views/news_ticker_section.dart';
import 'widgets/calm/calm_top_bar.dart';
import 'widgets/calm/explore_side.dart';
import 'widgets/desktop_right_rail.dart';
import 'widgets/desktop_side_nav.dart';
import 'widgets/filmsage_header.dart';
import 'widgets/home_tab_bar.dart';
import '../../profile/views/profile_screen.dart';
import '../../social/views/notifications_screen.dart';
import '../../film_reviews/presentation/open_take.dart';
import '../../movie_lists/data/movie_list.dart';
import '../../movie_lists/data/movie_list_repository.dart';
import '../../movie_lists/presentation/create_movie_list_screen.dart';
import '../../stories/data/friend_story.dart';
import '../../stories/data/story_repository.dart';
import '../../stories/views/story_viewer_screen.dart';
import '../../messaging/data/messaging_repository.dart';
import '../../messaging/data/messaging_models.dart';
import '../../messaging/views/chat_options.dart';
import '../../messaging/views/chat_screen.dart';
import '../../messaging/views/inbox_tab.dart';
import '../../../core/widgets/scroll_exit_effect.dart' show ExitInset;

/// How wide the home page may grow on the Inbox tab (desktop, tablets).
const _inboxMaxWidth = 1200.0;

/// The You tab's widest layout for guests, two columns side by side.
const _youMaxWidth = 1680.0;

/// Room at the sides of the calm wide Home.
const _calmGutter = 36.0;

/// Widest the Collections tab gets beside the side navigation.
const _collectionsMaxWidth = 1000.0;

const _loadingState = HomeLoaded(
  sections: {
    HomeList.top5: SectionLoading(),
    HomeList.watched: SectionLoading(),
    HomeList.watchlist: SectionLoading(),
    HomeList.popular: SectionLoading(),
  },
);

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.reviews,
    this.profile,
    this.social,
    this.articles,
    this.stories,
    this.messaging,
    this.signedIn = true,
  });

  final ReviewRepository? reviews;

  /// Friends' story circles; none are shown without it.
  final StoryRepository? stories;

  /// Chats for the Inbox tab; the tab shows a placeholder without it.
  final MessagingRepository? messaging;
  final ProfileRepository? profile;
  final SocialRepository? social;
  final ArticleRepository? articles;

  /// False for guests: account-only sections show a sign-in prompt and no
  /// profile or notification requests are made.
  final bool signedIn;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> implements PageHost {
  /// The Home that last decided whether the paper texture shows.
  static _HomeScreenState? _paperOwner;

  HomeTab _tab = HomeTab.you;
  bool _exploring = false;

  /// Explore is kept alive once opened; its timeline refreshes when reopened.
  bool _exploreOpened = false;
  int _exploreRevision = 0;

  /// Tabs opened so far; they stay built (hidden) so switching back is
  /// instant and nothing reloads.
  final Set<HomeTab> _visitedTabs = {HomeTab.you};

  /// Bumped by pull-to-refresh: every section is rebuilt and loads again.
  int _refreshGeneration = 0;
  String? _avatarUrl;

  /// Your username, for the composer's preview card.
  String? _myName;
  int _unreadCount = 0;
  int? _myId;
  int _unreadMessages = 0;
  List<Conversation> _groups = const [];
  List<FriendStory> _stories = const [];
  final SeenStories _seenStories = SeenStories();

  /// Hands the inbox's search / add friend row to the pinned bar under the
  /// tabs.
  final InboxActionsController _inboxActions = InboxActionsController();
  final GlobalKey _inboxTabKey = GlobalKey();

  /// Wide windows: the centre column's own navigator, so pages (film,
  /// profile, notifications, search) open between the side nav and the
  /// right rail instead of covering them.
  final GlobalKey<NavigatorState> _centerNav = GlobalKey<NavigatorState>();

  /// Where pages opened from Home go: the centre column on wide windows,
  /// the whole screen on phones.
  /// The top bar's search; focusing it opens its panel.
  final FocusNode _searchFocus = FocusNode();

  BuildContext get _navContext => _centerNav.currentContext ?? context;

  /// Back to the centre column's first page (Home or Explore).
  void _popCenterToRoot() =>
      _centerNav.currentState?.popUntil((route) => route.isFirst);

  /// Pages open on top of the centre column's first page, and which side
  /// nav item opened the last one, so the side nav highlights it.
  @override
  late final PageStack pages = PageStack(onChanged: _onPagesChanged);
  int _centerDepth = 0;

  /// Keeps the browser's history in step; absent in tests of this screen.
  AppRouter? _router;
  bool? _hadSideNav;

  void _onPagesChanged() {
    _router?.changed();
    // Navigator callbacks run during a frame; rebuild after it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final depth = pages.entries.length;
      if (!mounted) return;
      setState(() {
        _centerDepth = depth;
        _navPage = depth == 0 ? null : _navPageAt(pages.entries.first.address);
      });
    });
  }

  @override
  String get rootAddress => _exploring
      // Wide windows have no other front page.
      ? (_wide ? AppAddress.home : AppAddress.explore)
      : switch (_tab) {
          HomeTab.you => AppAddress.home,
          HomeTab.friends => AppAddress.inbox,
          HomeTab.films => AppAddress.collections,
        };

  @override
  void openRoot(String address) => switch (address) {
        AppAddress.explore => _openExplore(),
        AppAddress.inbox => _selectTab(HomeTab.friends),
        AppAddress.collections => _selectTab(HomeTab.films),
        _ => _selectTab(HomeTab.you),
      };

  @override
  NavigatorState? get navigator => Navigator.of(_navContext);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = AppRouterScope.maybeOf(context);
    if (router != _router) {
      _router?.detach(this);
      _router = router?..attach(this);
    }
    final sideNav = WindowSizeClass.of(context).hasSideNav;
    if (_hadSideNav != null && _hadSideNav != sideNav) {
      // Pages move between the centre column and the whole window.
      if (_router case final router?) {
        router.layoutChanging();
      } else {
        pages.clear();
      }
      _onPagesChanged();
    }
    _hadSideNav = sideNav;
    // Explore is the front page of wide windows; phones keep their Home.
    if (sideNav && _tab == HomeTab.you && !_exploring) {
      _exploring = true;
      _exploreOpened = true;
    }
  }

  bool get _wide => _hadSideNav ?? false;

  _NavPage? _navPage;

  /// The composer at the top of Explore is open (wide windows).
  bool _composing = false;

  /// Wide windows: the calm shell, with a top bar and a short side nav.
  /// Phones keep theirs.
  bool _isCalm(WindowSizeClass size) => size.hasSideNav;

  /// Explore shows, with its own side column.
  bool get _hasOwnSide => _exploring && _centerDepth == 0;

  /// Pages that use the whole width: Collections, challenges, profiles, a
  /// film, a list and those about BFilm.
  bool _fillsWidth(String? address) =>
      (_centerDepth == 0 && !_exploring && _tab == HomeTab.films) ||
      (address != null &&
          (address.startsWith(AppAddress.film('')) ||
              address.startsWith('/list/') ||
              address.startsWith(AppAddress.challenges) ||
              address.startsWith('/challenge/') ||
              address == AppAddress.profile ||
              address == AppAddress.newHere ||
              address == AppAddress.story ||
              address == AppAddress.privacy ||
              address.startsWith('/user/')));

  /// Opens a side nav page in the centre column and highlights its item.
  void _openFromNav(_NavPage page, void Function(BuildContext) open) {
    _popCenterToRoot();
    setState(() => _navPage = page);
    open(_navContext);
  }

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    if (widget.signedIn) unawaited(_loadNavData());
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _searchFocus.dispose();
    _router?.detach(this);
    // When a new Home replaced this one, the paper is no longer ours to set.
    if (_paperOwner == this) {
      _paperOwner = null;
      PaperGrain.hidden.value = false;
    }
    _inboxActions.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.signedIn == widget.signedIn) return;
    // Signed in or out while Home is open: reload for the new state.
    _avatarUrl = null;
    _unreadCount = 0;
    _myId = null;
    _unreadMessages = 0;
    _stories = const [];
    _composing = false;
    if (widget.signedIn) {
      // They stay where they were reading; the feed loads again as theirs.
      _exploreRevision++;
      unawaited(_loadNavData());
    } else {
      _exploring = _wide;
    }
    context.read<HomeBloc>().add(const HomeStarted());
    _router?.changed();
  }

  /// Friends with something to show, the ones not yet watched first.
  Future<void> _loadStories() async {
    final repository = widget.stories;
    if (repository == null || !widget.signedIn) return;
    try {
      final stories = await repository.fetchFriendStories();
      await _seenStories.load(stories.map((story) => story.userId));
      if (!mounted) return;
      setState(() => _stories = _unseenFirst(stories));
    } on Exception {
      // No story circles this time.
    }
  }

  List<FriendStory> _unseenFirst(List<FriendStory> stories) => [
        ...stories.where((story) => !_seenStories.isSeen(story)),
        ...stories.where(_seenStories.isSeen),
      ];

  Future<void> _openStory(int index) async {
    final stories = _stories;
    if (index < 0 || index >= stories.length) return;
    await Navigator.of(_navContext).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => StoryViewerScreen(
          stories: stories,
          initialIndex: index,
          onOpenItem: (item) =>
              openTakeById(context, item.takeId, reviews: widget.reviews),
          onWatched: (story) {
            unawaited(_seenStories.markSeen(story));
            if (mounted) setState(() {});
          },
        ),
      ),
    );
    if (mounted) setState(() => _stories = _unseenFirst(_stories));
  }

  Future<void> _loadUnreadMessages() async {
    final messaging = widget.messaging;
    if (messaging == null || !widget.signedIn) return;
    try {
      final chats = await messaging.conversations();
      if (!mounted) return;
      setState(() {
        _unreadMessages = chats.fold<int>(0, (sum, chat) => sum + chat.unread);
        _groups = chats.where((c) => c.kind == ConversationKind.group).toList();
      });
    } on Exception {
      // The Inbox tab keeps no unread dot.
    }
  }

  /// Opens a group chat from the side rail.
  Future<void> _openChat(Conversation chat) async {
    final messaging = widget.messaging;
    if (messaging == null) return;
    await Navigator.of(_navContext).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ChatScreen(
          conversation: chat,
          repository: messaging,
          meId: _myId,
          loadFriends: friendLoader(widget.social),
        ),
      ),
    );
    if (mounted) unawaited(_loadUnreadMessages());
  }

  Future<void> _loadNavData() async {
    unawaited(_loadStories());
    unawaited(_loadUnreadMessages());
    final profile = widget.profile;
    if (profile != null) {
      try {
        final me = await profile.fetchMe();
        if (!mounted) return;
        setState(() {
          _myId = me.id;
          _myName = me.username;
          _avatarUrl = me.avatarUrl;
        });
      } on Exception {
        // The avatar keeps its icon fallback.
      }
    }
    final social = widget.social;
    if (social != null) {
      try {
        final page = await social.notifications();
        if (!mounted) return;
        setState(() => _unreadCount = page.unreadCount);
      } on Exception {
        // The friends tab keeps no unread dot.
      }
    }
  }

  void _selectTab(HomeTab tab) {
    if (_wide && tab == HomeTab.you) return _openExplore();
    _popCenterToRoot();
    setState(() {
      _tab = tab;
      _visitedTabs.add(tab);
      _exploring = false;
    });
    _router?.changed();
    // The inbox needs to know who "me" is to place messages; fetch it again
    // if the first load did not get it.
    if (tab == HomeTab.friends && _myId == null && widget.signedIn) {
      unawaited(_loadNavData());
    }
  }

  void _openExplore() {
    _popCenterToRoot();
    // Browsing reviews and takes is open to guests.
    setState(() {
      _exploring = true;
      _exploreOpened = true;
      _exploreRevision++;
    });
    _router?.changed();
  }

  void _closeExplore() {
    setState(() => _exploring = false);
    _router?.changed();
  }

  void _openNotifications() {
    final social = widget.social;
    if (social == null) return;
    unawaited(requireAuth(
      context,
      reason: context.l10n.authReasonNotifications,
      action: () async {
        if (!mounted) return;
        _popCenterToRoot();
        final nav = Navigator.of(_navContext);
        await nav.push<void>(
          MaterialPageRoute<void>(
            builder: (_) => NotificationsScreen(
              repository: social,
              onOpenUser: (user) => nav.push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => ProfileScreen(
                    userId: user.id,
                    socialRepository: social,
                  ),
                ),
              ),
            ),
          ),
        );
        if (mounted) unawaited(_loadNavData());
      },
    ));
  }

  /// The wide shell's keys, except under a dialog: the ones that scroll the
  /// page, and "/", which opens search unless someone is typing.
  bool _onKey(KeyEvent event) {
    if (!mounted) return false;
    final size = WindowSizeClass.of(context);
    if (!size.hasSideNav) return false;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    final center = _centerNav.currentState;
    if (center != null && scrollPageByKey(event, center)) return true;
    if (event is! KeyDownEvent || event.character != '/') return false;
    if (!_isCalm(size)) return false;
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused != null &&
        (focused.widget is EditableText ||
            focused.findAncestorWidgetOfExactType<EditableText>() != null)) {
      return false;
    }
    // The key itself must not end up in the field.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
    WidgetsBinding.instance.scheduleFrame();
    return true;
  }

  void _signIn({bool newAccount = false}) => unawaited(requireAuth(
        context,
        reason: context.l10n.authReasonHome,
        startOnSignUp: newAccount,
        action: () async {},
      ));

  /// Opens the one-step composer at the top of Explore, from any page.
  void _openCalmComposer() {
    _openExplore();
    setState(() => _composing = true);
  }

  /// A new movie list, over the whole window.
  Future<void> _openNewList() async {
    await Navigator.of(context, rootNavigator: true).push<MovieList>(
      CreateMovieListScreen.route(
        repository: ApiMovieListRepository(),
        ownerName: _myName,
      ),
    );
  }

  /// Wide-window navigation: the same destinations as the bottom bar and its
  /// SAGE menu, plus Inbox, Collections and Notifications, each one click.
  Widget _sideNav(WindowSizeClass size, String? avatarUrl) {
    final l10n = context.l10n;
    // With a page open in the centre, the item that opened it is selected.
    final page = _centerDepth > 0 ? _navPage : null;
    final onRoot = _centerDepth == 0;
    final onTab = !_exploring && onRoot;
    // Signed in: search, notifications, Post and the profile sit in the top
    // bar, so the side nav is destinations only.
    final calm = _isCalm(size);
    return DesktopSideNav(
      calm: calm,
      showLabels: size.hasNavLabels,
      onLogoTap: () => _selectTab(HomeTab.you),
      items: [
        DesktopNavItem(
          icon: BootstrapIcons.compass,
          selectedIcon: BootstrapIcons.compass_fill,
          label: l10n.homeTabExplore,
          selected: _exploring && onRoot,
          onTap: _openExplore,
        ),
        if (!calm)
          DesktopNavItem(
            icon: BootstrapIcons.search,
            label: l10n.homeQuickActionSearch,
            selected: page == _NavPage.search,
            onTap: () => _openFromNav(_NavPage.search, openFind),
          ),
        if (widget.signedIn)
          DesktopNavItem(
            icon: BootstrapIcons.chat,
            selectedIcon: BootstrapIcons.chat_fill,
            label: l10n.homeInboxTitle,
            selected: onTab && _tab == HomeTab.friends,
            dot: _unreadMessages > 0,
            onTap: () => _selectTab(HomeTab.friends),
          ),
        // A guest has no collections yet.
        if (widget.signedIn || !calm)
          DesktopNavItem(
            icon: BootstrapIcons.collection,
            selectedIcon: BootstrapIcons.collection_fill,
            label: l10n.homeCollectionsTitle,
            selected: onTab && _tab == HomeTab.films,
            onTap: () => _selectTab(HomeTab.films),
          ),
        if (widget.signedIn)
          DesktopNavItem(
            icon: BootstrapIcons.trophy,
            selectedIcon: BootstrapIcons.trophy_fill,
            label: l10n.navChallenges,
            selected: page == _NavPage.challenges,
            onTap: () => _openFromNav(_NavPage.challenges, openChallenges),
          ),
        if (!calm)
          DesktopNavItem(
            icon: BootstrapIcons.bell,
            selectedIcon: BootstrapIcons.bell_fill,
            label: l10n.notificationsTitle,
            selected: page == _NavPage.notifications,
            badge: _unreadCount,
            onTap: () {
              setState(() => _navPage = _NavPage.notifications);
              _openNotifications();
            },
          ),
        if (!calm)
          DesktopNavItem(
            icon: BootstrapIcons.plus_square,
            label: l10n.homeQuickActionAddFilm,
            selected: page == _NavPage.addFilm,
            onTap: () => _openFromNav(_NavPage.addFilm, openFind),
          ),
      ],
      footer: [
        if (!calm)
          DesktopNavItem(
            icon: BootstrapIcons.person,
            label: l10n.navProfile,
            avatarUrl: avatarUrl,
            selected: page == _NavPage.profile,
            onTap: () => _openFromNav(_NavPage.profile, openProfile),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final avatarUrl = _avatarUrl;
    // One place picks the chrome from the window width: bottom bar on
    // phones, side navigation on wide windows (see WindowSizeClass).
    final size = WindowSizeClass.of(context);
    final calm = _isCalm(size);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // The calm look has clean surfaces.
      if (mounted) {
        _paperOwner = this;
        PaperGrain.hidden.value = calm;
      }
    });
    final center = BlocListener<HomeBloc, HomeScreenState>(
      listenWhen: (previous, current) =>
          _noticeId(previous) != _noticeId(current),
      listener: (context, state) {
        if (state case HomeLoaded(notice: final notice?)) {
          _showNotice(context, notice);
        }
      },
      child: BlocBuilder<HomeBloc, HomeScreenState>(
        builder: (context, state) {
          final loaded = switch (state) {
            HomeLoading() => _loadingState,
            HomeLoaded loaded => loaded,
          };
          // Home and Explore both stay alive; only the visible one
          // paints and ticks.
          // Wide windows have no Home page of their own, only the tabs opened
          // beside Explore.
          final visited = {
            for (final tab in _visitedTabs)
              if (!calm || tab != HomeTab.you) tab,
          };
          final bodyTab =
              calm && _tab == HomeTab.you ? visited.lastOrNull : _tab;
          final home = bodyTab == null
              ? null
              : _HomeBody(
                  inboxTabKey: _inboxTabKey,
                  inboxActions: _inboxActions,
                  visitedTabs: visited,
                  refreshGeneration: _refreshGeneration,
                  onPullRefresh: () => setState(() => _refreshGeneration++),
                  state: loaded,
                  reviews: widget.reviews,
                  articles: widget.articles,
                  signedIn: widget.signedIn,
                  tab: bodyTab,
                  onTabSelected: _selectTab,
                  friendsHasUnread: _unreadMessages > 0,
                  notificationCount: _unreadCount,
                  messaging: widget.messaging,
                  social: widget.social,
                  meId: _myId,
                  onUnreadMessagesChanged: (count) {
                    if (count != _unreadMessages) {
                      setState(() => _unreadMessages = count);
                    }
                  },
                  onConversationsChanged: (chats) {
                    final groups = chats
                        .where((c) => c.kind == ConversationKind.group)
                        .toList();
                    if (!listEquals(groups, _groups)) {
                      setState(() => _groups = groups);
                    }
                  },
                  onOpenNotifications: _openNotifications,
                  stories: _stories,
                  isStorySeen: _seenStories.isSeen,
                  onOpenStory: _openStory,
                  onRefreshStories: _loadNavData,
                );
          return Stack(
            fit: StackFit.expand,
            children: [
              if (home != null) _KeptAlive(visible: !_exploring, child: home),
              if (_exploreOpened)
                _KeptAlive(
                  visible: _exploring,
                  child: ExplorePage(
                    reviews: widget.reviews,
                    refreshRevision: _exploreRevision,
                    onBack: _closeExplore,
                    shell: ExploreShell(
                      composing: _composing,
                      onCloseComposer: () => setState(() => _composing = false),
                      onNewList: () => unawaited(_openNewList()),
                      stories: _stories,
                      isStorySeen: _seenStories.isSeen,
                      onOpenStory: (index) => unawaited(_openStory(index)),
                      guest: !widget.signedIn,
                      onJoin: () => _signIn(newAccount: true),
                      onSignIn: () => _signIn(),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
    Widget belowBar(Widget child) => calm
        ? Padding(
            padding: const EdgeInsets.only(top: HomeLook.barHeight),
            child: child,
          )
        : child;
    return Scaffold(
      backgroundColor: calm ? HomeLook.background : GameColors.background,
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: CenterNavigatorScope(
          navigatorKey: _centerNav,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (size.hasSideNav) belowBar(_sideNav(size, avatarUrl)),
                  // Group chats down the side of the whole page, on the Inbox
                  // tab only; it folds away on the others.
                  if (widget.messaging != null && widget.signedIn)
                    belowBar(GroupRail(
                      visible: _tab == HomeTab.friends && !_exploring,
                      groups: _groups,
                      onOpen: _openChat,
                      onAll: () => _selectTab(HomeTab.friends),
                      width: size.hasSideNav ? 76 : 54,
                    )),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: calm ? HomeLook.barHeight : 0,
                      ),
                      child: size.hasSideNav
                          // Wide windows: the centre column has its own navigator,
                          // so pages open here, between the side nav and the rail.
                          ? Navigator(
                              key: _centerNav,
                              pages: [
                                MaterialPage<void>(
                                  key: const ValueKey('home-center-root'),
                                  child: center,
                                ),
                              ],
                              onDidRemovePage: (_) {},
                              observers: [pages],
                            )
                          : center,
                    ),
                  ),
                  // Wide windows: films popular this week and upcoming releases,
                  // beside every page but Explore, which has its own column.
                  if (size.hasRightRail &&
                      !_hasOwnSide &&
                      !_fillsWidth(pages.entries.lastOrNull?.address) &&
                      (_exploring || _tab != HomeTab.friends))
                    belowBar(const DesktopRightRail()),
                ],
              ),
              if (calm)
                Align(
                  alignment: Alignment.topCenter,
                  child: CalmTopBar(
                    showSearch:
                        pages.entries.lastOrNull?.address != AppAddress.search,
                    onSignIn: widget.signedIn ? null : () => _signIn(),
                    onJoin: widget.signedIn
                        ? null
                        : () => _signIn(newAccount: true),
                    unread: _unreadCount,
                    name: _myName,
                    avatarUrl: avatarUrl,
                    onHome: () => _selectTab(HomeTab.you),
                    search: SearchDropdown(
                      // Signing in or out starts it afresh.
                      key: ValueKey('search-${widget.signedIn}'),
                      focusNode: _searchFocus,
                      pageContext: () => _navContext,
                      onSeeAll: (words) => _openFromNav(
                        _NavPage.search,
                        (context) => openFind(
                          context,
                          args: FindFilmRouteArgs(query: words),
                        ),
                      ),
                    ),
                    onNotifications: () {
                      setState(() => _navPage = _NavPage.notifications);
                      _openNotifications();
                    },
                    onPost: _openCalmComposer,
                    onProfile: () =>
                        _openFromNav(_NavPage.profile, openProfile),
                  ),
                ),
            ],
          ),
        ),
      ),
      // No SafeArea here: SageNavBar paints its own background down through the
      // bottom inset so nothing scrolls visibly underneath it.
      bottomNavigationBar: size.hasSideNav
          ? null
          : SageNavBar(
              leading: [
                SageNavEntry(
                  item: const SageNavItem(
                    icon: BootstrapIcons.house,
                    label: '',
                  ),
                  semanticsLabel: l10n.homeTabYou,
                  selected: !_exploring,
                  onTap: () => _selectTab(HomeTab.you),
                ),
                SageNavEntry(
                  item: const SageNavItem(
                    icon: BootstrapIcons.compass,
                    label: '',
                  ),
                  semanticsLabel: l10n.homeTabExplore,
                  selected: _exploring,
                  onTap: _openExplore,
                ),
              ],
              trailing: [
                SageNavEntry(
                  item: const SageNavItem(
                    icon: BootstrapIcons.search,
                    label: '',
                  ),
                  semanticsLabel: l10n.homeQuickActionSearch,
                  onTap: () => openFind(context),
                ),
                SageNavEntry(
                  item: SageNavItem(
                    icon: BootstrapIcons.person,
                    label: '',
                    avatar: avatarUrl == null || avatarUrl.isEmpty
                        ? null
                        : CachedNetworkImageProvider(avatarUrl),
                    svgAsset: 'assets/svg/profile.svg',
                  ),
                  semanticsLabel: l10n.homeOpenProfile,
                  onTap: () => openProfile(context),
                ),
              ],
              centerSemanticsLabel: l10n.homeQuickActionsLabel,
              closeLabel: l10n.sageNavCloseMenu,
              centerActions: [
                SageQuickAction(
                  label: l10n.homeQuickActionAddFilm,
                  svgAsset: 'assets/svg/add.svg',
                  onTap: () => openFind(context),
                ),
                SageQuickAction(
                  label: l10n.homeTabExplore,
                  icon: BootstrapIcons.compass,
                  onTap: _openExplore,
                ),
                SageQuickAction(
                  label: l10n.homeCollectionsTitle,
                  icon: BootstrapIcons.film,
                  onTap: () => _selectTab(HomeTab.films),
                ),
                // Tablets and wide-ish windows (600 pt up) get Challenges
                // here; from 840 pt it sits in the side bar instead.
                if (size.index >= WindowSizeClass.medium.index &&
                    widget.signedIn)
                  SageQuickAction(
                    label: l10n.navChallenges,
                    icon: BootstrapIcons.trophy,
                    onTap: () => openChallenges(context),
                  ),
              ],
            ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({
    required this.inboxTabKey,
    required this.state,
    required this.tab,
    required this.onTabSelected,
    required this.friendsHasUnread,
    required this.notificationCount,
    required this.onOpenNotifications,
    this.signedIn = true,
    this.reviews,
    this.articles,
    this.stories = const [],
    this.isStorySeen,
    this.onOpenStory,
    this.onRefreshStories,
    this.messaging,
    this.social,
    this.meId,
    this.onUnreadMessagesChanged,
    this.onConversationsChanged,
    this.visitedTabs = const {HomeTab.you},
    this.refreshGeneration = 0,
    this.onPullRefresh,
    this.inboxActions,
  });

  final GlobalKey inboxTabKey;

  /// The inbox's action row, pinned under the tabs on the Inbox tab.
  final InboxActionsController? inboxActions;

  /// Tabs to keep built (the hidden ones stay offstage).
  final Set<HomeTab> visitedTabs;

  /// Changes on pull-to-refresh, rebuilding every section so it reloads.
  final int refreshGeneration;
  final VoidCallback? onPullRefresh;

  final HomeLoaded state;
  final HomeTab tab;
  final ValueChanged<HomeTab> onTabSelected;
  final bool friendsHasUnread;
  final int notificationCount;
  final VoidCallback onOpenNotifications;
  final bool signedIn;
  final ReviewRepository? reviews;
  final ArticleRepository? articles;
  final List<FriendStory> stories;
  final bool Function(FriendStory story)? isStorySeen;
  final ValueChanged<int>? onOpenStory;
  final Future<void> Function()? onRefreshStories;
  final MessagingRepository? messaging;
  final SocialRepository? social;
  final int? meId;
  final ValueChanged<int>? onUnreadMessagesChanged;
  final ValueChanged<List<Conversation>>? onConversationsChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final messaging = this.messaging;
    final header = FilmsageHeaderDelegate(
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceLg,
        tokens.spaceLg,
        0,
      ),
      // On a wide window the tab bar keeps a phone-like width in the middle
      // rather than stretching across the page.
      tabBarBuilder: (progress) => Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: tokens.maxContentWidth),
          child: HomeTabBar(
            selected: tab,
            onSelected: onTabSelected,
            friendsHasUnread: friendsHasUnread,
            collapse: progress,
          ),
        ),
      ),
      tabBarVerticalPadding: tokens.spaceSm,
      notificationCount: notificationCount,
      onOpenNotifications: onOpenNotifications,
      notificationsLabel: context.l10n.notificationsTitle,
      // Wide windows show friends' stories in Home's side column instead
      // (see _tabBody); every page starts straight with its content.
      stories: WindowSizeClass.of(context).hasSideNav ? const [] : stories,
      isStorySeen: isStorySeen,
      onOpenStory: onOpenStory,
      showTopRow: !WindowSizeClass.of(context).hasSideNav,
      showTabBar: !WindowSizeClass.of(context).hasSideNav,
      enableScrollEffects: scrollEffectsEnabled ||
          (stories.isNotEmpty &&
              WindowSizeClass.of(context) == WindowSizeClass.compact),
    );
    // Content starts to fade and narrow 20 px below the You / Friends /
    // Films bar, so the effect is already under way as it reaches the bar.
    final inboxActions = this.inboxActions;
    final pinInboxActions = tab == HomeTab.friends &&
        messaging != null &&
        signedIn &&
        inboxActions != null;
    final inboxBar = inboxActions == null
        ? null
        : InboxActionsBarDelegate(
            controller: inboxActions,
            verticalPadding: tokens.spaceSm,
            horizontalPadding: tokens.spaceLg,
            background: GameColors.background,
            shrinkStart: header.maxExtent - header.minExtent,
          );
    // On the Inbox the pinned row is the edge: chats disappear under its
    // bottom border. Elsewhere content fades a little below the tab bar.
    double exitInset(double pixels) {
      final tabBarBottom = header.tabBarBottomAt(pixels);
      if (!pinInboxActions || inboxBar == null) return tabBarBottom + 20;
      return tabBarBottom + header.tabBarVerticalPadding + inboxBar.maxExtent;
    }

    final fullHeightInbox = WindowSizeClass.of(context).hasSideNav &&
        tab == HomeTab.friends &&
        messaging != null &&
        signedIn;
    if (fullHeightInbox) {
      return SizedBox.expand(
        child: _tabBody(
          tab,
          exitInset,
          messaging,
          fullHeightInbox: true,
        ),
      );
    }

    // Collections fills the centre on wide windows, so the wheel works over
    // its margins too; its content keeps its own readable width.
    final fullWidth =
        tab == HomeTab.films && WindowSizeClass.of(context).hasSideNav;
    return ColoredBox(
      color: Colors.transparent,
      child: Center(
        child: ConstrainedBox(
          // The inbox (list and chat panes) and the You tab (two columns) can
          // use a wide window; the other tabs keep a readable column.
          constraints: BoxConstraints(
            maxWidth: switch (tab) {
              HomeTab.friends when messaging != null => _inboxMaxWidth,
              HomeTab.you => _youMaxWidth,
              // Collections is rows of posters and list cards: on a wide
              // window it gets room to show more of each row.
              HomeTab.films when fullWidth => double.infinity,
              _ => tokens.maxContentWidth,
            },
          ),
          child: RefreshIndicator(
            onRefresh: () async {
              onPullRefresh?.call();
              final reloadStories = onRefreshStories;
              await Future.wait([
                _refresh(context),
                if (reloadStories != null) reloadStories(),
              ]);
            },
            child: LayoutBuilder(
              builder: (context, page) => CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // Pinned BFilm header with the You / Friends / Films tab bar
                  // inside it. The wordmark and tab bar shrink a little on scroll.
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: header,
                  ),
                  // The inbox's search / unread / add friend / + row stays
                  // directly under the tabs while the chats scroll.
                  if (pinInboxActions && inboxBar != null)
                    SliverPersistentHeader(pinned: true, delegate: inboxBar),
                  // Keep the news ticker pinned directly below the tab bar.
                  // Hidden for now; flip [_showNewsTicker] to bring it back.
                  if (_showNewsTicker)
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _PinnedNewsTickerDelegate(
                        height: 56 + tokens.spaceMd,
                        child: ColoredBox(
                          color: const Color.fromARGB(0, 18, 18, 20),
                          child: Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                              tokens.spaceLg,
                              tokens.spaceMd,
                              tokens.spaceLg,
                              0,
                            ),
                            child: NewsTickerSection(repository: articles),
                          ),
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      fullWidth
                          ? math.max(_calmGutter,
                              (page.maxWidth - _collectionsMaxWidth) / 2)
                          : tokens.spaceLg,
                      pinInboxActions ? tokens.spaceSm : tokens.spaceXl,
                      fullWidth
                          ? math.max(_calmGutter,
                              (page.maxWidth - _collectionsMaxWidth) / 2)
                          : tokens.spaceLg,
                      tokens.spaceLg +
                          // Room under the last section for the bottom bar,
                          // which wide windows don't have.
                          (WindowSizeClass.of(context).hasSideNav
                              ? 0
                              : SageNavBar.height) +
                          MediaQuery.paddingOf(context).bottom,
                    ),
                    sliver: SliverToBoxAdapter(
                      // Every tab opened so far stays built underneath, so
                      // coming back to it shows the same data without loading.
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final t in HomeTab.values)
                            if (visitedTabs.contains(t) || t == tab)
                              _KeptAlive(
                                visible: t == tab,
                                inFlow: true,
                                child: KeyedSubtree(
                                  key: ValueKey(
                                      'tab-${t.name}-$refreshGeneration'),
                                  child: _tabBody(
                                    t,
                                    exitInset,
                                    messaging,
                                    fullHeightInbox: t == HomeTab.friends &&
                                        WindowSizeClass.of(context)
                                            .hasSideNav &&
                                        messaging != null &&
                                        signedIn,
                                  ),
                                ),
                              ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabBody(
    HomeTab tab,
    ExitInset exitInset,
    MessagingRepository? messaging, {
    bool fullHeightInbox = false,
  }) {
    return switch (tab) {
      HomeTab.you => YouTab(
          state: state,
          exitInset: exitInset,
          reviews: reviews,
          signedIn: signedIn,
        ),
      HomeTab.friends => messaging == null
          ? FriendsTab(exitInset: exitInset)
          : InboxTab(
              key: inboxTabKey,
              exitInset: exitInset,
              repository: messaging,
              social: social,
              meId: meId,
              signedIn: signedIn,
              active: this.tab == HomeTab.friends,
              onUnreadChanged: onUnreadMessagesChanged,
              onConversationsChanged: onConversationsChanged,
              actionsController: fullHeightInbox ? null : inboxActions,
              fullHeight: fullHeightInbox,
              stories: fullHeightInbox ? stories : const [],
              isStorySeen: isStorySeen,
              onOpenStory: onOpenStory,
            ),
      HomeTab.films => FilmsTab(
          state: state,
          exitInset: exitInset,
          reviews: reviews,
          signedIn: signedIn,
        ),
    };
  }
}

/// Keeps [child] alive while hidden: hidden content is not painted, does not
/// take taps, and its animations pause. With [inFlow] (inside a column) a
/// hidden child also takes no space.
class _KeptAlive extends StatelessWidget {
  const _KeptAlive({
    required this.visible,
    required this.child,
    this.inFlow = false,
  });

  final bool visible;
  final bool inFlow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final kept = TickerMode(enabled: visible, child: child);
    if (inFlow) return Offstage(offstage: !visible, child: kept);
    return Visibility(
      visible: visible,
      maintainState: true,
      maintainAnimation: false,
      child: kept,
    );
  }
}

/// Whether the BFilm News ticker shows under the home tabs.
const _showNewsTicker = false;

class _PinnedNewsTickerDelegate extends SliverPersistentHeaderDelegate {
  const _PinnedNewsTickerDelegate({
    required this.height,
    required this.child,
  });

  final double height;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) =>
      // The child must fill the declared extent. NewsTickerSection collapses to
      // zero height while loading or when there is no article, and a pinned
      // header whose child is shorter than its extent throws in layout, which
      // freezes every later frame.
      SizedBox(height: height, child: child);

  @override
  bool shouldRebuild(covariant _PinnedNewsTickerDelegate oldDelegate) =>
      oldDelegate.height != height || oldDelegate.child != child;
}

int? _noticeId(HomeScreenState state) => switch (state) {
      HomeLoaded(:final notice) => notice?.id,
      HomeLoading() => null,
    };

Future<void> _refresh(BuildContext context) {
  final bloc = context.read<HomeBloc>();
  final done = Completer<void>();
  bloc.add(HomeRefreshRequested(done: done));
  return done.future;
}

void _showNotice(BuildContext context, HomeNotice notice) {
  final l10n = context.l10n;
  final bloc = context.read<HomeBloc>();

  final snackbar = switch (notice) {
    FilmRemovedNotice(:final list, :final film, :final index) =>
      collectionActionSnackBar(
        context: context,
        statusLabel: l10n.collectionToastRemovedLabel,
        title: film.displayTitle,
        subtitle: switch (list) {
          HomeList.top5 => l10n.homeTop5Title,
          HomeList.watched => l10n.homeWatchedTitle,
          HomeList.watchlist => l10n.homeWatchlistTitle,
          HomeList.popular => l10n.homePopularTitle,
        },
        posterUrl: film.posterUrl,
        undoLabel: l10n.homeUndo,
        onUndo: () => bloc.add(HomeFilmRestored(list, film, index)),
      ),
    Top5FullNotice() => SnackBar(content: Text(l10n.homeTop5FullSnackbar)),
    ActionFailedNotice() =>
      SnackBar(content: Text(l10n.homeGenericErrorSnackbar)),
  };

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(snackbar);
}

/// Side nav items that open a page in the centre column.
enum _NavPage { search, notifications, addFilm, challenges, profile }

/// The side nav item a page belongs to, by its address.
_NavPage? _navPageAt(String? address) => switch (address) {
      AppAddress.search => _NavPage.search,
      AppAddress.notifications => _NavPage.notifications,
      AppAddress.challenges => _NavPage.challenges,
      AppAddress.profile => _NavPage.profile,
      final address? when address.startsWith('/challenge/') =>
        _NavPage.challenges,
      _ => null,
    };
