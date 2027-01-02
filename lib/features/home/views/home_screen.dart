import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/ios_motion.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../../core/viewer.dart';
import '../../../core/auth/auth_gate.dart';
import '../../../core/layout/center_navigator.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/auth/sign_in_prompt.dart';
import '../../../core/l10n_context.dart';
import '../../../core/realtime/realtime.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/routing/page_stack.dart';
import '../../../core/scroll_keys.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/collection_action_snackbar.dart';
import '../../../core/widgets/paper_grain.dart';
import '../../film_reviews/data/review_repository.dart';
import '../../profile/data/challenge_repository.dart';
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
import '../../profile/views/challenges_screen.dart';
import 'tabs/friends_tab.dart';
import 'tabs/you_tab.dart';
import '../../articles/data/article_repository.dart';
import '../../news/views/news_ticker_section.dart';
import 'widgets/calm/calm_composer.dart';
import 'widgets/calm/calm_top_bar.dart';
import 'widgets/calm/who_to_follow.dart';
import 'widgets/calm/ios_parts.dart';
import 'widgets/calm/phone_bars.dart';
import 'widgets/calm/snowfall.dart';
import '../../film_reviews/data/api_review_repository.dart';
import 'widgets/calm/explore_side.dart';
import 'widgets/desktop_side_nav.dart';
import '../../profile/views/profile_screen.dart';
import '../../social/views/notices/notice_host.dart';
import '../../social/views/notifications_screen.dart';
import '../../film_reviews/presentation/open_take.dart';
import '../../movie_lists/data/movie_list.dart';
import '../../movie_lists/data/movie_list_repository.dart';
import '../../movie_lists/presentation/create_movie_list_screen.dart';
import '../../stories/data/friend_story.dart';
import '../../stories/data/story_repository.dart';
import '../../stories/views/story_viewer_screen.dart';
import '../../messaging/data/messaging_repository.dart';
import '../../messaging/views/chat_drafts.dart';
import '../../messaging/views/inbox_tab.dart';
import '../../../core/widgets/scroll_exit_effect.dart' show ExitInset;
import '../../../core/widgets/under_top_bar.dart';
import '../../profile/views/widgets/challenge_friend.dart';
import '../../tour/views/tour_layer.dart';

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
    this.showTour = false,
    this.reviews,
    this.profile,
    this.social,
    this.articles,
    this.stories,
    this.messaging,
    this.signedIn = true,
  });

  /// Whether the bee may show newcomers around.
  final bool showTour;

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
  bool _exploring = true;

  /// Explore is kept alive once opened; its timeline refreshes when reopened.
  bool _exploreOpened = true;
  int _exploreRevision = 0;

  /// Bumped when Explore is chosen while it is on screen.
  int _exploreTop = 0;

  /// Tabs opened so far; they stay built (hidden) so switching back is
  /// instant and nothing reloads.
  final Set<HomeTab> _visitedTabs = {};

  /// Bumped by pull-to-refresh: every section is rebuilt and loads again.
  int _refreshGeneration = 0;
  String? _avatarUrl;

  /// Your username, for the composer's preview card.
  String? _myName;

  /// The name or photo changed in Settings.
  void _viewerChanged() {
    final viewer = Viewer.current.value;
    if (viewer == null || !mounted) return;
    setState(() {
      _myName = viewer.name;
      _avatarUrl = viewer.avatarUrl;
    });
  }

  int _unreadCount = 0;
  int? _myId;
  int _unreadMessages = 0;
  List<FriendStory> _stories = const [];
  final SeenStories _seenStories = SeenStories();

  /// Hands the inbox's search / add friend row to the pinned bar under the
  /// tabs.
  final InboxActionsController _inboxActions = InboxActionsController();
  final GlobalKey _inboxTabKey = GlobalKey();

  /// Wide windows: the centre column's own navigator, so pages (film,
  /// profile, notifications, search) open beside the side nav instead of
  /// covering it.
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
      // Explore is the front page.
      ? AppAddress.home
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
  }

  _NavPage? _navPage;

  /// The composer at the top of Explore is open (wide windows).
  bool _composing = false;

  /// Posts written on their own page (phones), for the feed.
  int _posted = 0;

  /// Opens a side nav page in the centre column and highlights its item.
  void _openFromNav(_NavPage page, void Function(BuildContext) open) {
    _popCenterToRoot();
    setState(() => _navPage = page);
    open(_navContext);
  }

  /// Live badges: unread chats and notifications follow realtime events and
  /// catch up after the socket reconnects.
  late final RealtimeRefresher _liveBadges;
  StreamSubscription<RealtimeEvent>? _notificationEvents;

  @override
  void initState() {
    super.initState();
    Viewer.current.addListener(_viewerChanged);
    HardwareKeyboard.instance.addHandler(_onKey);
    if (widget.signedIn) unawaited(_loadNavData());
    _liveBadges = RealtimeRefresher(
      matches: (event) =>
          event.name == 'message.created' ||
          event.name.startsWith('conversation.'),
      onRefresh: () {
        unawaited(_loadUnreadMessages());
        unawaited(_loadUnreadNotifications());
      },
    )..start();
    _notificationEvents = RealtimeService.instance.events
        .where((event) => event.name.startsWith('notification.'))
        .listen((event) {
      final unread = event.id('unread_count');
      if (unread != null && mounted && widget.signedIn) {
        setState(() => _unreadCount = unread);
      }
    });
  }

  @override
  void dispose() {
    _barSmall.dispose();
    _centerHeroes.dispose();
    Viewer.current.removeListener(_viewerChanged);
    HardwareKeyboard.instance.removeHandler(_onKey);
    _searchFocus.dispose();
    _router?.detach(this);
    // When a new Home replaced this one, the paper is no longer ours to set.
    if (_paperOwner == this) {
      _paperOwner = null;
      PaperGrain.hidden.value = false;
    }
    _liveBadges.dispose();
    unawaited(_notificationEvents?.cancel());
    _inboxActions.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.signedIn == widget.signedIn) return;
    // Signed in or out while Home is open: reload for the new state.
    _avatarUrl = null;
    _myName = null;
    Viewer.current.value = null;
    ChatDrafts.instance.clear();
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
      _exploring = true;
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
      NoticeHost.chats.value = chats;
      setState(() {
        // As in the Inbox: muted chats stay quiet.
        _unreadMessages = chats
            .where((chat) => !chat.muted)
            .fold<int>(0, (sum, chat) => sum + chat.unread);
      });
    } on Exception {
      // The Inbox tab keeps no unread dot.
    }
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
        Viewer.current.value = (name: me.username, avatarUrl: me.avatarUrl);
      } on Exception {
        // The avatar keeps its icon fallback.
      }
    }
    await _loadUnreadNotifications();
  }

  Future<void> _loadUnreadNotifications() async {
    final social = widget.social;
    if (social == null || !widget.signedIn) return;
    try {
      final unread = await social.unreadNotifications();
      if (!mounted) return;
      setState(() => _unreadCount = unread);
    } on Exception {
      // The friends tab keeps no unread dot.
    }
  }

  void _selectTab(HomeTab tab) {
    _barSmall.value = false;
    if (tab == HomeTab.you) return _openExplore();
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

  /// The page the bee is talking about. Guests stay on Explore.
  void _openForTour(TourPlace place) {
    if (place == TourPlace.explore || !widget.signedIn) {
      _openExplore();
    } else if (place == TourPlace.inbox) {
      _selectTab(HomeTab.friends);
    } else if (place == TourPlace.profile) {
      _openFromNav(_NavPage.profile, openProfile);
    } else {
      _selectTab(HomeTab.films);
    }
  }

  /// Explore, with fresh posts. Chosen while it is already in front, it goes
  /// back to the top; coming from another page keeps the place.
  void _openExplore() {
    _barSmall.value = false;
    final there = _exploring && _centerDepth == 0;
    _popCenterToRoot();
    // Browsing reviews and takes is open to guests.
    setState(() {
      _exploring = true;
      _exploreOpened = true;
      _exploreRevision++;
      if (there) _exploreTop++;
    });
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

  /// Phones: the bee asks what to make, then opens it. Guests sign in first.
  Future<void> _choosePost() async {
    final choice = await showPostSheet(context);
    if (choice == null || !mounted) return;
    if (!widget.signedIn &&
        !await signInFirst(context, context.l10n.authReasonPost)) {
      return;
    }
    if (!mounted) return;
    switch (choice) {
      // A take is written on its film's page.
      case PostChoice.take:
        await openFind(context);
      case PostChoice.topic:
        await _writeTopic();
      case PostChoice.list:
        await _openNewList();
      case PostChoice.challenge:
        await challengeFriend(context,
            repository: ChallengeRepository(), social: widget.social);
    }
  }

  Future<void> _writeTopic() async {
    final navigator = Navigator.of(context, rootNavigator: true);
    final home = context.read<HomeBloc>();
    var posted = false;
    await navigator.push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (context) => CalmComposer(
          page: true,
          name: _myName,
          avatarUrl: Viewer.current.value?.avatarUrl,
          reviews: widget.reviews ?? ApiReviewRepository(),
          watched: () => filmsOn(home.state, HomeList.watched),
          onPosted: (_) {
            posted = true;
            Navigator.of(context).pop();
          },
          onClose: () => Navigator.of(context).pop(),
        ),
      ),
    );
    if (!posted || !mounted) return;
    setState(() => _posted++);
    if (!_exploring) _openExplore();
    ScaffoldMessenger.maybeOf(context)?.toast(context.l10n.createPosted);
  }

  /// A new movie list, over the whole window.
  Future<void> _openNewList() async {
    await Navigator.of(context, rootNavigator: true).push<MovieList>(
      CreateMovieListScreen.route(
        repository: ApiMovieListRepository(),
      ),
    );
  }

  /// Wide-window navigation: the same destinations as the bottom bar and its
  /// SAGE menu, plus Inbox, Collections and Notifications, each one click.
  Widget _sideNav(WindowSizeClass size) {
    final l10n = context.l10n;
    // With a page open in the centre, the item that opened it is selected.
    final page = _centerDepth > 0 ? _navPage : null;
    final onRoot = _centerDepth == 0;
    final onTab = !_exploring && onRoot;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DesktopSideNav(
      calm: true,
      showLabels: size.hasNavLabels,
      onLogoTap: () => _selectTab(HomeTab.you),
      items: [
        DesktopNavItem(
          icon: BootstrapIcons.compass,
          selectedIcon: BootstrapIcons.compass_fill,
          id: 'explore',
          label: l10n.homeTabExplore,
          selected: _exploring && onRoot,
          onTap: _openExplore,
        ),
        if (widget.signedIn)
          DesktopNavItem(
            icon: BootstrapIcons.bell,
            selectedIcon: BootstrapIcons.bell_fill,
            id: 'calm-notifications',
            label: l10n.notificationsTitle,
            selected: page == _NavPage.notifications,
            badge: _unreadCount,
            onTap: () {
              setState(() => _navPage = _NavPage.notifications);
              _openNotifications();
            },
          ),
        if (widget.signedIn)
          DesktopNavItem(
            icon: BootstrapIcons.chat,
            selectedIcon: BootstrapIcons.chat_fill,
            id: 'inbox',
            label: l10n.homeInboxTitle,
            selected: onTab && _tab == HomeTab.friends,
            dot: _unreadMessages > 0,
            onTap: () => _selectTab(HomeTab.friends),
          ),
        // A guest has no collections yet.
        if (widget.signedIn)
          DesktopNavItem(
            icon: BootstrapIcons.collection,
            selectedIcon: BootstrapIcons.collection_fill,
            id: 'collections',
            label: l10n.homeCollectionsTitle,
            // A collection's own page belongs to it too.
            selected:
                onTab && _tab == HomeTab.films || page == _NavPage.collections,
            onTap: () => _selectTab(HomeTab.films),
          ),
        if (widget.signedIn)
          DesktopNavItem(
            icon: BootstrapIcons.controller,
            id: 'challenges',
            label: l10n.navChallenges,
            selected: page == _NavPage.challenges,
            onTap: () => _openFromNav(_NavPage.challenges, openChallenges),
          ),
        DesktopNavItem(
          icon: dark ? BootstrapIcons.sun : BootstrapIcons.moon,
          id: 'calm-theme',
          label: dark ? l10n.navLightMode : l10n.navDarkMode,
          onTap: () =>
              AppThemeMode.select(dark ? ThemeMode.light : ThemeMode.dark),
        ),
      ],
      onPost: widget.signedIn ? _openCalmComposer : null,
      footer: [
        if (widget.signedIn)
          DesktopNavItem(
            icon: BootstrapIcons.person,
            id: 'calm-profile',
            label: l10n.navProfile,
            name: _myName,
            avatarUrl: _avatarUrl,
            selected: page == _NavPage.profile,
            onTap: () => _openFromNav(_NavPage.profile, openProfile),
          ),
      ],
    );
  }

  /// The iPhone's bar gives way while someone reads down, and is back as soon
  /// as they move up or choose a place.
  final _barSmall = ValueNotifier(false);

  /// Lets a poster grow into its film's page inside the centre column, whose
  /// navigator is not the app's own.
  final _centerHeroes = MaterialApp.createMaterialHeroController();

  bool _onUserScroll(UserScrollNotification note) {
    if (note.metrics.axis != Axis.vertical) return false;
    switch (note.direction) {
      case ScrollDirection.reverse:
        _barSmall.value = note.metrics.maxScrollExtent > 200;
      case ScrollDirection.forward:
        _barSmall.value = false;
      case ScrollDirection.idle:
        break;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final avatarUrl = _avatarUrl;
    // One place picks the chrome from the window width: bottom bar on
    // phones, side navigation on wide windows (see WindowSizeClass).
    final size = WindowSizeClass.of(context);
    final wide = size.hasSideNav;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // The calm look has clean surfaces.
      if (mounted) {
        _paperOwner = this;
        PaperGrain.hidden.value = true;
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
          // There is no Home page of its own, only the tabs opened beside
          // Explore.
          final visited = _visitedTabs;
          final bodyTab = _tab == HomeTab.you ? visited.lastOrNull : _tab;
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
                  messaging: widget.messaging,
                  social: widget.social,
                  meId: _myId,
                  onUnreadMessagesChanged: (count) {
                    if (count != _unreadMessages) {
                      setState(() => _unreadMessages = count);
                    }
                  },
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
                    topRevision: _exploreTop,
                    shell: ExploreShell(
                      composing: _composing && wide,
                      // Guests have the welcome there instead.
                      onCompose: !widget.signedIn
                          ? null
                          : wide
                              ? _openCalmComposer
                              : () => unawaited(_writeTopic()),
                      name: _myName,
                      avatarUrl: avatarUrl,
                      posted: _posted,
                      people: switch (widget.social) {
                        final social? when widget.signedIn =>
                          WhoToFollow(social: social),
                        _ => null,
                      },
                      onCloseComposer: () => setState(() => _composing = false),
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
    final barHeight = wide ? HomeLook.barHeight : PhoneTopBar.height;
    final sideWidth = !wide
        ? 0.0
        : size.hasNavLabels
            ? DesktopSideNav.labelledWidth
            : DesktopSideNav.railWidth;
    final scaffold = ToastWidth(
      side: sideWidth,
      child: Scaffold(
        backgroundColor: HomeLook.background,
        // The iPhone's bar floats, so the page runs on beneath it.
        extendBody: !wide && isGlassLook(context),
        body: NotificationListener<UserScrollNotification>(
          onNotification: _onUserScroll,
          child: SafeArea(
              bottom: false,
              child: TopBarScope(
                height: barHeight,
                side: sideWidth,
                child: CenterNavigatorScope(
                  navigatorKey: _centerNav,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                            top: barHeight, start: sideWidth),
                        child: size.hasSideNav
                            // Wide windows: the centre column has its own
                            // navigator, so pages open here, beside the side
                            // panel.
                            ? Navigator(
                                key: _centerNav,
                                // Pages run on under the top bar, and their
                                // pictures under the panel.
                                clipBehavior: Clip.none,
                                pages: [
                                  MaterialPage<void>(
                                    key: const ValueKey('home-center-root'),
                                    child: center,
                                  ),
                                ],
                                onDidRemovePage: (_) {},
                                observers: [pages, _centerHeroes],
                              )
                            : center,
                      ),
                      if (size.hasSideNav)
                        PositionedDirectional(
                          top: 0,
                          bottom: 0,
                          start: 0,
                          child: _sideNav(size),
                        ),
                      if (!wide)
                        Align(
                          alignment: Alignment.topCenter,
                          child: Snowfall(
                              child: PhoneTopBar(
                            onHome: _openExplore,
                            onSignIn: widget.signedIn ? null : () => _signIn(),
                            unread: _unreadCount,
                            name: _myName,
                            avatarUrl: avatarUrl,
                            onNotifications: _openNotifications,
                            onProfile: () => openProfile(context),
                          )),
                        )
                      else
                        PositionedDirectional(
                          top: 0,
                          start: sideWidth,
                          end: 0,
                          child: Snowfall(
                              child: CalmTopBar(
                            showSearch: pages.entries.lastOrNull?.address !=
                                AppAddress.search,
                            onSignIn: widget.signedIn ? null : () => _signIn(),
                            onJoin: widget.signedIn
                                ? null
                                : () => _signIn(newAccount: true),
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
                          )),
                        ),
                    ],
                  ),
                ),
              )),
        ),
        bottomNavigationBar: wide
            ? null
            : PhoneNavBar(
                onPost: () => unawaited(_choosePost()),
                small: _barSmall,
                before: [
                  PhoneNavItem(
                    id: 'explore',
                    icon: isGlassLook(context)
                        ? CupertinoIcons.compass
                        : BootstrapIcons.compass,
                    selectedIcon: isGlassLook(context)
                        ? CupertinoIcons.compass_fill
                        : BootstrapIcons.compass_fill,
                    label: l10n.homeTabExplore,
                    selected: _exploring,
                    onTap: _openExplore,
                  ),
                  PhoneNavItem(
                    id: 'search',
                    icon: BootstrapIcons.search,
                    label: l10n.homeQuickActionSearch,
                    onTap: () => openFind(context),
                  ),
                ],
                after: [
                  PhoneNavItem(
                    id: 'collections',
                    icon: isGlassLook(context)
                        ? CupertinoIcons.square_stack
                        : BootstrapIcons.collection,
                    selectedIcon: isGlassLook(context)
                        ? CupertinoIcons.square_stack_fill
                        : BootstrapIcons.collection_fill,
                    label: l10n.homeCollectionsTitle,
                    selected: !_exploring && _tab == HomeTab.films,
                    onTap: () => _selectTab(HomeTab.films),
                  ),
                  PhoneNavItem(
                    id: 'inbox',
                    icon: isGlassLook(context)
                        ? CupertinoIcons.chat_bubble
                        : BootstrapIcons.chat,
                    selectedIcon: isGlassLook(context)
                        ? CupertinoIcons.chat_bubble_fill
                        : BootstrapIcons.chat_fill,
                    label: l10n.homeInboxTitle,
                    selected: !_exploring && _tab == HomeTab.friends,
                    dot: _unreadMessages > 0,
                    onTap: () => _selectTab(HomeTab.friends),
                  ),
                ],
              ),
      ),
    );
    if (!widget.showTour) return scaffold;
    return TourLayer(
      onOpen: _openForTour,
      signedIn: widget.signedIn,
      tucked:
          wide && !_exploring && _tab == HomeTab.friends && _centerDepth == 0,
      address: () =>
          pages.entries.lastOrNull?.address ??
          (!_exploring && _tab == HomeTab.films
              ? AppAddress.collections
              : null),
      child: scaffold,
    );
  }
}

/// Height of the Inbox's name over its search on iPhone.
const _iosInboxTitle = 50.0;

class _HomeBody extends StatelessWidget {
  const _HomeBody({
    required this.inboxTabKey,
    required this.state,
    required this.tab,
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
    this.visitedTabs = const {},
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

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final messaging = this.messaging;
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
            background: HomeLook.background,
            shrinkStart: isGlassPhone(context) ? _iosInboxTitle : 0,
          );
    // On the Inbox the pinned row is the edge: chats disappear under its
    // bottom border.
    double exitInset(double pixels) =>
        pinInboxActions && inboxBar != null ? inboxBar.maxExtent : 0;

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

    // Collections scrolls by itself, at every width.
    if (tab == HomeTab.films && signedIn) {
      return SizedBox.expand(
        child: ChallengesScreen(
            key: ValueKey('collections-$refreshGeneration'), social: social),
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
                  // The inbox's search / unread / add friend / + row stays
                  // at the top while the chats scroll.
                  if (pinInboxActions &&
                      inboxBar != null &&
                      isGlassPhone(context))
                    // Scrolls away; the search under it stays.
                    SliverToBoxAdapter(
                      child: ConstrainedBox(
                        constraints:
                            const BoxConstraints(minHeight: _iosInboxTitle),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                              tokens.spaceLg, 10, tokens.spaceLg, 2),
                          child: IosTitle(context.l10n.homeInboxTitle),
                        ),
                      ),
                    ),
                  if (pinInboxActions && inboxBar != null)
                    SliverPersistentHeader(pinned: true, delegate: inboxBar),
                  // Keep the news ticker pinned at the top.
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
                      tokens.spaceLg + MediaQuery.paddingOf(context).bottom,
                    ),
                    sliver: SliverToBoxAdapter(
                      // Every tab opened so far stays built underneath, so
                      // coming back to it shows the same data without loading.
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final t in HomeTab.values)
                            if (t == tab ||
                                (visitedTabs.contains(t) && t != HomeTab.films))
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
              actionsController: fullHeightInbox ? null : inboxActions,
              fullHeight: fullHeightInbox,
              stories: fullHeightInbox ? stories : const [],
              isStorySeen: isStorySeen,
              onOpenStory: onOpenStory,
            ),
      // Members have a page of their own (see [build]).
      HomeTab.films => Builder(
          builder: (context) => SignInPrompt(
            title: context.l10n.authGuestPromptTitle,
            body: context.l10n.authGuestPromptBody,
            reason: context.l10n.authReasonHome,
          ),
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
    final kept = TickerMode(
      enabled: visible,
      child: isGlassLook(context)
          ? IosTabFade(visible: visible, child: child)
          : child,
    );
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
        removed: true,
        title: film.displayTitle,
        said: l10n.findRemovedSnackbar(switch (list) {
          HomeList.top5 => l10n.homeTop5Title,
          HomeList.watched => l10n.homeWatchedTitle,
          HomeList.watchlist => l10n.homeWatchlistTitle,
          HomeList.popular => l10n.homePopularTitle,
        }),
        posterUrl: film.posterUrl,
        undoLabel: l10n.homeUndo,
        onUndo: () => bloc.add(HomeFilmRestored(list, film, index)),
      ),
    Top5FullNotice() =>
      appToast(l10n.homeTop5FullSnackbar, kind: ToastKind.info),
    ActionFailedNotice() =>
      appToast(l10n.homeGenericErrorSnackbar, kind: ToastKind.failed),
  };

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(snackbar);
}

/// Side nav items that open a page in the centre column.
enum _NavPage { search, notifications, collections, challenges, profile }

/// The side nav item a page belongs to, by its address.
_NavPage? _navPageAt(String? address) => switch (address) {
      AppAddress.search => _NavPage.search,
      AppAddress.notifications => _NavPage.notifications,
      AppAddress.challenges => _NavPage.challenges,
      AppAddress.profile => _NavPage.profile,
      final address? when address.startsWith('/challenge/') =>
        _NavPage.collections,
      _ => null,
    };
