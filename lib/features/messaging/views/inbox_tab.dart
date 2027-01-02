import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../core/theme/home_look.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/ios_parts.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/auth/sign_in_prompt.dart';
import '../../../core/l10n_context.dart';
import '../../../core/motion.dart' show scrollEffectsEnabled;
import '../../../core/realtime/realtime.dart';
import '../../../core/ios_motion.dart';
import '../../../core/widgets/luxe_palette.dart';
import '../../../core/widgets/scroll_exit_effect.dart';
import '../../home/views/widgets/take_summary_card.dart'
    show TakeAvatar, relativeTakeTime;
import '../../profile/views/profile_screen.dart';
import '../../stories/data/friend_story.dart';
import '../../stories/views/story_circles.dart'
    show StoryStrip, storyStripHeight;
import '../../social/data/social_models.dart';
import '../../social/data/social_repository.dart';
import '../../social/views/user_search_screen.dart';
import '../data/messaging_models.dart';
import '../data/messaging_repository.dart';
import 'chat_drafts.dart';
import 'chat_look.dart';
import 'chat_message_tile.dart' show messageSnippet, systemText;
import 'chat_options.dart';
import 'chat_screen.dart';
import 'chat_to_open.dart';
import 'conversation_avatar.dart';
import 'inbox_sheets.dart';

/// How often the inbox list refreshes while it is open.
const inboxPollInterval = Duration(seconds: 15);

/// From this width (tablets, desktop web) the inbox shows the list and the
/// open chat side by side instead of opening chats as separate pages.
const inboxTwoPaneWidth = 760.0;

/// Width of the conversation list in the two-pane layout.
const _listPaneWidth = 340.0;

/// The folders. Each has its own icon and its own count of new messages.
enum _InboxFilter {
  all(BootstrapIcons.chat_dots, BootstrapIcons.chat_dots_fill),
  unread(BootstrapIcons.envelope, BootstrapIcons.envelope_fill),
  friends(BootstrapIcons.person, BootstrapIcons.person_fill),
  groups(BootstrapIcons.people, BootstrapIcons.people_fill);

  const _InboxFilter(this.icon, this.selectedIcon);

  final IconData icon;
  final IconData selectedIcon;

  bool holds(Conversation c) => switch (this) {
        all => true,
        unread => c.looksUnread,
        friends => c.isDirect,
        groups => c.kind == ConversationKind.group,
      };

  String label(AppLocalizations l10n) => switch (this) {
        all => l10n.inboxAllFilter,
        unread => l10n.inboxUnreadFilter,
        friends => l10n.homeTabFriends,
        groups => l10n.inboxGroupsFilter,
      };
}

/// Width of the folders at the side of the wide inbox.
const _foldersWidth = 76.0;

/// Height of the search / unread / add friend / + row.
const inboxActionsHeight = 44.0;

/// Lets a parent show the inbox's action row somewhere else, such as pinned
/// under the home tabs so it stays put while the chats scroll, while the
/// inbox keeps owning the search text, the unread filter and the actions.
class InboxActionsController extends ChangeNotifier {
  Widget Function(BuildContext context, double scale)? _builder;

  /// Whether an inbox is attached and has a row to show.
  bool get attached => _builder != null;

  /// The attached inbox's action row at [scale], or nothing.
  Widget build(BuildContext context, {double scale = 1}) =>
      _builder?.call(context, scale) ?? const SizedBox.shrink();

  void _attach(Widget Function(BuildContext context, double scale) builder) {
    _builder = builder;
    _changed();
  }

  void _detach(Widget Function(BuildContext context, double scale) builder) {
    if (_builder != builder) return;
    _builder = null;
    _changed();
  }

  bool _disposed = false;

  /// Attaching, detaching and inbox rebuilds happen mid-build, so listeners
  /// hear about them after the frame.
  void _changed() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed) notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// The inbox action row from [controller], sized for a pinned bar: it spans
/// the width on phones and lines up with the chat list in the two-pane
/// layout.
class InboxPinnedActions extends StatelessWidget {
  const InboxPinnedActions({
    super.key,
    required this.controller,
    this.scale = 1,
  });

  final InboxActionsController controller;

  /// Below 1 while the bar is shrunk by scrolling.
  final double scale;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) => ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final row = controller.build(context, scale: scale);
            if (box.maxWidth < inboxTwoPaneWidth) return row;
            return Align(
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox(width: _listPaneWidth, child: row),
            );
          },
        ),
      );
}

/// The pinned bar holding the inbox action row. It is opaque and draws a
/// hairline once chats pass beneath, so its bottom edge is where the list
/// disappears; the row shrinks a little as soon as the chats reach it.
class InboxActionsBarDelegate extends SliverPersistentHeaderDelegate {
  const InboxActionsBarDelegate({
    required this.controller,
    required this.verticalPadding,
    required this.horizontalPadding,
    required this.background,
    this.shrinkStart = 0,
  });

  final InboxActionsController controller;

  /// Space above and below the row at full size.
  final double verticalPadding;
  final double horizontalPadding;
  final Color background;

  /// Scroll offset at which the chats first reach the bar (headers above it
  /// may collapse first); the row starts shrinking from there.
  final double shrinkStart;

  /// How small the row gets, as a fraction of its full size. 1: it keeps its
  /// size while the chats scroll under it.
  static const minScale = 1.0;

  /// Scroll distance over which the row shrinks.
  static const shrinkDistance = 48.0;

  @override
  double get maxExtent => inboxActionsHeight + verticalPadding * 2;

  @override
  double get minExtent => maxExtent;

  /// How far the row has shrunk (0 at rest, 1 fully) at [pixels].
  /// Always 0 on web, where the row stays still while scrolling.
  double progressAt(double pixels) => scrollEffectsEnabled
      ? ((pixels - shrinkStart) / shrinkDistance).clamp(0.0, 1.0)
      : 0.0;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final position =
        scrollEffectsEnabled ? Scrollable.maybeOf(context)?.position : null;
    Widget bar(double pixels) {
      final t = progressAt(pixels);
      final scale = 1 - (1 - minScale) * t;
      return DecoratedBox(
        key: const Key('inbox-actions-bar'),
        decoration: BoxDecoration(
          color: background,
          border: Border(
            bottom: BorderSide(
              color: t > 0 ? LuxeColors.hair : Colors.transparent,
            ),
          ),
        ),
        child: SizedBox(
          height: maxExtent,
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: horizontalPadding,
            ),
            child: Center(
              child: InboxPinnedActions(controller: controller, scale: scale),
            ),
          ),
        ),
      );
    }

    if (position == null) return bar(0);
    return ListenableBuilder(
      listenable: position,
      builder: (context, _) => bar(position.hasPixels ? position.pixels : 0),
    );
  }

  @override
  bool shouldRebuild(covariant InboxActionsBarDelegate oldDelegate) =>
      oldDelegate.controller != controller ||
      oldDelegate.verticalPadding != verticalPadding ||
      oldDelegate.horizontalPadding != horizontalPadding ||
      oldDelegate.background != background ||
      oldDelegate.shrinkStart != shrinkStart;
}

/// The Inbox tab: a rail of group chats, search / unread / add friend / new
/// chat actions and the list of conversations.
class InboxTab extends StatefulWidget {
  const InboxTab({
    super.key,
    required this.exitInset,
    required this.repository,
    required this.meId,
    this.social,
    this.signedIn = true,
    this.active = true,
    this.onUnreadChanged,
    this.actionsController,
    this.fullHeight = false,
    this.stories = const [],
    this.isStorySeen,
    this.onOpenStory,
  });

  final ExitInset exitInset;
  final MessagingRepository repository;
  final SocialRepository? social;
  final int? meId;
  final bool signedIn;

  /// False while the tab is hidden (kept alive behind another tab): the
  /// list stops checking for new messages until it is shown again.
  final bool active;

  /// Total unread messages, reported after every refresh.
  final ValueChanged<int>? onUnreadChanged;

  /// When set, the action row is handed to this controller for the parent
  /// to place (pinned under the home tabs) instead of sitting above the list.
  final InboxActionsController? actionsController;
  final bool fullHeight;
  final List<FriendStory> stories;
  final bool Function(FriendStory story)? isStorySeen;
  final ValueChanged<int>? onOpenStory;

  @override
  State<InboxTab> createState() => _InboxTabState();
}

class _InboxTabState extends State<InboxTab> {
  List<Conversation> _conversations = const [];
  bool _loading = true;
  bool _failed = false;
  _InboxFilter _filter = _InboxFilter.all;
  String _query = '';
  final _search = TextEditingController();

  /// Asked for once someone searches, to start chats with friends too.
  List<SocialUser>? _friendList;

  /// Live inbox over the realtime socket; polls REST while it is down.
  RealtimeRefresher? _live;

  /// The chat open in the right pane (two-pane layout only).
  Conversation? _selected;

  /// Whether the last layout had room for two panes.
  bool _wide = false;

  @override
  void initState() {
    super.initState();
    widget.actionsController?._attach(_buildActions);
    if (widget.signedIn) {
      unawaited(_load());
      _live = RealtimeRefresher(
        fallbackInterval: inboxPollInterval,
        matches: (event) =>
            event.name.startsWith('message.') ||
            event.name.startsWith('conversation.'),
        onRefresh: () {
          if (widget.active) unawaited(_load());
        },
      )..start();
      ChatToOpen.instance.addListener(_openAsked);
      _openAsked();
    }
  }

  /// Opens the chat another page asked for, once this one is laid out and
  /// knows whether chats open beside the list. It stands among all chats.
  void _openAsked() {
    if (ChatToOpen.instance.value == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final chat = ChatToOpen.instance.take();
      if (chat == null) return;
      _filter = _InboxFilter.all;
      _clearSearch();
      unawaited(_open(chat));
      unawaited(_load());
    });
  }

  @override
  void didUpdateWidget(covariant InboxTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.actionsController != widget.actionsController) {
      oldWidget.actionsController?._detach(_buildActions);
      widget.actionsController?._attach(_buildActions);
    }
    // Shown again after a while: catch up straight away.
    if (widget.active && !oldWidget.active && widget.signedIn) {
      unawaited(_load());
    }
  }

  @override
  void dispose() {
    ChatToOpen.instance.removeListener(_openAsked);
    widget.actionsController?._detach(_buildActions);
    _live?.dispose();
    ChatToOpen.instance.addListener(_openAsked);
    _openAsked();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final conversations = await widget.repository.conversations();
      if (!mounted) return;
      setState(() {
        _conversations = conversations;
        _loading = false;
        _failed = false;
      });
      widget.onUnreadChanged?.call(_unreadIn(conversations));
    } on Exception {
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = _conversations.isEmpty;
        });
      }
    }
  }

  /// Unread messages for the badges; muted chats don't count.
  static int _unreadIn(List<Conversation> conversations) => conversations
      .where((c) => !c.muted)
      .fold<int>(0, (sum, c) => sum + c.unread);

  int _countIn(_InboxFilter folder) =>
      _unreadIn(_conversations.where(folder.holds).toList());

  /// The folder's chats; while searching, every chat with the words in its
  /// name, its people or its last message.
  List<Conversation> get _visible {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return _conversations.where(_filter.holds).toList();
    bool has(String text) => text.toLowerCase().contains(query);
    return _conversations
        .where((c) =>
            has(c.title) ||
            c.others(widget.meId).any((m) => has(m.username)) ||
            has(c.lastMessage?.body ?? ''))
        .toList();
  }

  /// Friends found by the search who have no chat in the list yet.
  List<SocialUser> get _foundFriends {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return const [];
    final here = {
      for (final c in _conversations)
        if (c.isDirect) ...c.others(widget.meId).map((m) => m.id),
    };
    return [
      for (final friend in _friendList ?? const <SocialUser>[])
        if (friend.username.toLowerCase().contains(query) &&
            !here.contains(friend.id))
          friend,
    ];
  }

  Future<void> _onQuery(String value) async {
    setState(() => _query = value);
    if (value.trim().isEmpty || _friendList != null) return;
    _friendList = const [];
    final friends = await _friends();
    if (mounted) setState(() => _friendList = friends);
  }

  void _clearSearch() {
    _search.clear();
    setState(() => _query = '');
  }

  Future<void> _open(Conversation conversation) async {
    setState(() {
      _conversations = [
        for (final c in _conversations)
          c.id == conversation.id
              ? c.copyWith(unread: 0, markedUnread: false)
              : c,
      ];
      if (_wide) _selected = conversation;
    });
    // The dot on Inbox goes as soon as the last one is read.
    widget.onUnreadChanged?.call(_unreadIn(_conversations));
    // Wide layout: the chat opens in the right pane.
    if (_wide) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ChatScreen(
          conversation: conversation,
          repository: widget.repository,
          meId: widget.meId,
          loadFriends: friendLoader(widget.social),
        ),
      ),
    );
    if (mounted) unawaited(_load());
  }

  Future<List<SocialUser>> _friends() async {
    final social = widget.social;
    if (social == null) return const [];
    try {
      return (await social.connections()).friends;
    } on Exception {
      return const [];
    }
  }

  Future<void> _addFriend() async {
    final social = widget.social;
    if (social == null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => UserSearchScreen(
          repository: social,
          onOpenUser: (user) => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) =>
                  ProfileScreen(userId: user.id, socialRepository: social),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _create() async {
    final choice = await showCreateMenu(context);
    if (!mounted || choice == null) return;
    switch (choice) {
      case InboxCreate.message:
        await _newMessage();
      case InboxCreate.group:
        await _newGroup();
      case InboxCreate.blocked:
        await showBlockedSheet(context, repository: widget.repository);
        if (mounted) unawaited(_load());
    }
  }

  /// Hold (or right-click) a chat: pin, mute, mark unread, clear, and for a
  /// direct chat block or delete.
  Future<void> _options(Conversation conversation) async {
    final option = await showChatOptionsSheet(
      context,
      conversation: conversation,
      meId: widget.meId,
    );
    if (!mounted || option == null) return;
    final result = await runChatOption(
      context,
      option: option,
      conversation: conversation,
      meId: widget.meId,
      repository: widget.repository,
    );
    if (!mounted || result == null) return;
    setState(() {
      switch (result) {
        case ChatUpdated(conversation: final updated):
          _conversations = [
            for (final c in _conversations) c.id == updated.id ? updated : c,
          ];
        case ChatRemoved():
          _conversations =
              _conversations.where((c) => c.id != conversation.id).toList();
          if (_selected?.id == conversation.id) _selected = null;
      }
    });
    unawaited(_load());
  }

  Future<void> _newMessage() async {
    final friends = await _friends();
    if (!mounted) return;
    final friend = await pickFriend(context, friends);
    if (!mounted || friend == null) return;
    await _run(() => widget.repository.openDirect(friend.id));
  }

  Future<void> _newGroup() async {
    final friends = await _friends();
    if (!mounted) return;
    final choice = await pickGroup(context, friends: friends);
    if (!mounted || choice == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final photoFailed = context.l10n.inboxPhotoFailed;
    await _run(() async {
      final created = await widget.repository.create(
        kind: ConversationKind.group,
        title: choice.title,
        memberIds: choice.memberIds,
        description: choice.description,
      );
      final photo = choice.photo;
      if (photo == null) return created;
      try {
        return await widget.repository.setPhoto(created.id, photo);
      } on Exception {
        // The chat exists; only the picture is missing.
        messenger.toastFailed(photoFailed);
        return created;
      }
    });
  }

  /// Creates or finds a chat, then opens it.
  Future<void> _run(Future<Conversation> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.inboxCreateFailed;
    try {
      final conversation = await action();
      if (!mounted) return;
      unawaited(_load());
      await _open(conversation);
    } on Exception {
      messenger.toastFailed(failed);
    }
  }

  Widget _buildActions(BuildContext context, [double scale = 1]) => SizedBox(
        height: inboxActionsHeight * scale,
        child: Row(
          children: [
            Expanded(child: _searchField(context)),
            const SizedBox(width: 8),
            ..._buttons(context),
          ],
        ),
      );

  Widget _searchField(BuildContext context) => InboxSearchField(
        controller: _search,
        hint: context.l10n.inboxSearch,
        onChanged: _onQuery,
        onClear: _clearSearch,
      );

  List<Widget> _buttons(BuildContext context) => [
        _RoundButton(
          key: const Key('inbox-add-friend'),
          label: context.l10n.inboxAddFriend,
          onTap: _addFriend,
          child: Icon(iosIcon(context, CupertinoIcons.person_badge_plus,
              BootstrapIcons.person_plus)),
        ),
        const SizedBox(width: 8),
        _RoundButton(
          key: const Key('inbox-create'),
          label: context.l10n.inboxCreate,
          onTap: _create,
          strong: true,
          child: Icon(iosIcon(context, CupertinoIcons.square_pencil,
              BootstrapIcons.pencil_square)),
        ),
      ];

  /// Beside a side panel in the glass look: the chats and the open one, each
  /// on a floating panel. The folders are capsules over the chats, as on
  /// iPhone.
  Widget _panels(
    AppLocalizations l10n, {
    required Widget list,
    required Widget chat,
    required bool searching,
    required ValueChanged<_InboxFilter> choose,
  }) =>
      Padding(
        key: const Key('inbox-full-height-layout'),
        padding: const EdgeInsetsDirectional.fromSTEB(0, 0, 16, 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 400,
              child: _Pane(
                key: const Key('inbox-list-pane'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding:
                          const EdgeInsetsDirectional.fromSTEB(22, 18, 16, 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                l10n.homeInboxTitle,
                                key: const Key('inbox-title'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: HomeLook.text(26,
                                    weight: FontWeight.w600,
                                    color: HomeLook.ink,
                                    tracking: -.03),
                              ),
                            ),
                          ),
                          ..._buttons(context),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SizedBox(
                        height: inboxActionsHeight,
                        child: _searchField(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Searching looks everywhere, so the folders step aside.
                    if (!searching)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _FolderTabs(
                          selected: _filter,
                          countOf: _countIn,
                          onSelected: choose,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: ListView(
                        key: const Key('inbox-chat-list'),
                        padding: const EdgeInsets.only(bottom: 16),
                        children: [
                          // Scrolls away with the chats.
                          if (widget.stories.isNotEmpty && !searching)
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: SizedBox(
                                height: storyStripHeight,
                                child: StoryStrip(
                                  stories: widget.stories,
                                  isSeen: widget.isStorySeen ?? (_) => false,
                                  onOpen: widget.onOpenStory ?? (_) {},
                                  collapse: 0,
                                ),
                              ),
                            ),
                          list,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _Pane(
                child: SizedBox.expand(
                  key: const Key('inbox-conversation-pane'),
                  child: chat,
                ),
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pinned = widget.actionsController;
    if (pinned != null) {
      // The pinned row is built by the parent; refresh it after this build.
      pinned._changed();
    }
    if (!widget.signedIn) {
      return ScrollExitEffect(
        exitInset: widget.exitInset,
        maxShrink: 0,
        child: SignInPrompt(
          title: l10n.authGuestPromptTitle,
          body: l10n.authGuestPromptBody,
          reason: l10n.authReasonHome,
        ),
      );
    }

    final visible = _visible;
    final found = _foundFriends;
    final searching = _query.trim().isNotEmpty;
    final Widget list;
    if (_loading) {
      list = const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: ShimmerLoading(LoadingShape.rows, count: 6),
      );
    } else if (_failed) {
      list = _Message(
        title: l10n.inboxLoadFailed,
        action: CalmPill(
          text: l10n.homeSectionErrorRetry,
          tone: CalmPillTone.accent,
          onTap: () {
            setState(() => _loading = true);
            unawaited(_load());
          },
        ),
      );
    } else if (searching && visible.isEmpty && found.isEmpty) {
      list = _Message(title: l10n.inboxNoResults);
    } else if (!searching && _conversations.isEmpty) {
      list = _Message(title: l10n.inboxEmptyTitle, body: l10n.inboxEmptyBody);
    } else if (!searching && visible.isEmpty) {
      list = _Message(title: l10n.inboxNoResults);
    } else {
      list = ListenableBuilder(
        listenable: ChatDrafts.instance,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, conversation) in visible.indexed) ...[
              if (index > 0 && isGlassPhone(context))
                Divider(
                    height: 1,
                    thickness: 1,
                    indent: ConversationTile.iosWords,
                    color: HomeLook.line),
              IosAppear(
                key: ValueKey('conversation-appear-${conversation.id}'),
                index: index,
                rise: 12,
                child: ConversationTile(
                  key: ValueKey('conversation-${conversation.id}'),
                  conversation: conversation,
                  meId: widget.meId,
                  selected: _wide && conversation.id == _selected?.id,
                  draft: ChatDrafts.instance.of(conversation.id),
                  flush: !_wide,
                  onTap: () => _open(conversation),
                  onOptions: () => _options(conversation),
                ),
              ),
            ],
            if (found.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 6),
                child: Text(
                  l10n.homeTabFriends,
                  style: HomeLook.text(15,
                      weight: FontWeight.w500, color: HomeLook.muted),
                ),
              ),
              for (final friend in found)
                _FriendRow(
                  key: ValueKey('inbox-friend-${friend.id}'),
                  friend: friend,
                  onTap: () {
                    _clearSearch();
                    unawaited(
                        _run(() => widget.repository.openDirect(friend.id)));
                  },
                ),
            ],
          ],
        ),
      );
    }

    void choose(_InboxFilter filter) => setState(() => _filter = filter);

    return LayoutBuilder(
      builder: (context, box) {
        _wide = widget.fullHeight || box.maxWidth >= inboxTwoPaneWidth;
        final selected = _selected;
        final Widget chat = selected == null
            ? _EmptyPane(text: l10n.inboxSelectChat, onNew: _newMessage)
            : ChatScreen(
                key: ValueKey('chat-pane-${selected.id}'),
                conversation: selected,
                repository: widget.repository,
                meId: widget.meId,
                embedded: true,
                onChanged: () => unawaited(_load()),
                loadFriends: friendLoader(widget.social),
                onLeft: () {
                  setState(() => _selected = null);
                  unawaited(_load());
                },
              );
        final line = BorderDirectional(end: BorderSide(color: HomeLook.line));

        if (widget.fullHeight &&
            box.maxHeight.isFinite &&
            isGlassLook(context)) {
          return _panels(l10n,
              list: list, chat: chat, searching: searching, choose: choose);
        }
        if (widget.fullHeight && box.maxHeight.isFinite) {
          return Row(
            key: const Key('inbox-full-height-layout'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                key: const Key('inbox-folders'),
                width: _foldersWidth,
                decoration: BoxDecoration(border: line),
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  children: [
                    for (final folder in _InboxFilter.values)
                      _Folder(
                        folder: folder,
                        // All would repeat what the others say.
                        count:
                            folder == _InboxFilter.all ? 0 : _countIn(folder),
                        selected: folder == _filter,
                        onTap: () => choose(folder),
                      ),
                  ],
                ),
              ),
              Container(
                key: const Key('inbox-list-pane'),
                width: _listPaneWidth,
                decoration: BoxDecoration(border: line),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding:
                          const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                l10n.homeInboxTitle,
                                key: const Key('inbox-title'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: HomeLook.text(20,
                                    weight: FontWeight.w600,
                                    color: HomeLook.ink,
                                    tracking: -.02),
                              ),
                            ),
                          ),
                          ..._buttons(context),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SizedBox(
                        height: inboxActionsHeight,
                        child: _searchField(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView(
                        key: const Key('inbox-chat-list'),
                        padding: const EdgeInsets.only(bottom: 16),
                        children: [
                          // Scrolls away with the chats.
                          if (widget.stories.isNotEmpty && !searching)
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: SizedBox(
                                height: storyStripHeight,
                                child: StoryStrip(
                                  stories: widget.stories,
                                  isSeen: widget.isStorySeen ?? (_) => false,
                                  onOpen: widget.onOpenStory ?? (_) {},
                                  collapse: 0,
                                ),
                              ),
                            ),
                          list,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SizedBox.expand(
                  key: const Key('inbox-conversation-pane'),
                  child: chat,
                ),
              ),
            ],
          );
        }

        final listPane = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (pinned == null) ...[
              _buildActions(context),
              const SizedBox(height: 12),
            ],
            // Searching looks everywhere, so the folders step aside.
            if (!searching)
              _FolderTabs(
                selected: _filter,
                countOf: _countIn,
                onSelected: choose,
              ),
            const SizedBox(height: 6),
            // Chats fade under the header but keep their width.
            ScrollExitEffect(
              exitInset: widget.exitInset,
              maxShrink: 0,
              child: list,
            ),
          ],
        );
        if (!_wide) return listPane;
        // The chat pane fills the window down to just above the bottom
        // bar, and stays at least tall enough to read a conversation.
        final paneHeight =
            (MediaQuery.sizeOf(context).height - 340).clamp(420.0, 900.0);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: _listPaneWidth,
              decoration: BoxDecoration(border: line),
              child: listPane,
            ),
            const SizedBox(width: 16),
            Expanded(child: SizedBox(height: paneHeight, child: chat)),
          ],
        );
      },
    );
  }
}

/// One of the inbox's two panels: rounded, a little in from the window's
/// edges like the side panel beside it.
class _Pane extends StatelessWidget {
  const _Pane({super.key, required this.child});

  final Widget child;

  static const _radius = 28.0;

  @override
  Widget build(BuildContext context) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: HomeLook.card,
          borderRadius: BorderRadius.circular(_radius),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_radius),
          border: Border.all(color: HomeLook.line),
        ),
        child: child,
      );
}

/// New messages in a folder, in a small round badge.
class _Count extends StatelessWidget {
  const _Count(this.count);

  final int count;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: HomeLook.accent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          count > 99 ? '99+' : '$count',
          style: HomeLook.text(12,
              weight: FontWeight.w500, color: HomeLook.onAccent),
        ),
      );
}

/// One folder at the side of the wide inbox.
class _Folder extends StatelessWidget {
  const _Folder({
    required this.folder,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final _InboxFilter folder;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = folder.label(l10n);
    return CalmTap(
      key: Key('inbox-filter-${folder.name}'),
      onTap: onTap,
      label: count > 0 ? '$label, ${l10n.inboxUnreadLabel(count)}' : label,
      selected: selected,
      builder: (context, hovered) {
        final color = selected
            ? HomeLook.accent
            : hovered
                ? HomeLook.ink
                : HomeLook.muted;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Column(
            children: [
              SizedBox(
                width: 52,
                height: 28,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(selected ? folder.selectedIcon : folder.icon,
                        size: 23, color: color),
                    if (count > 0)
                      PositionedDirectional(
                          top: 0, end: 0, child: _Count(count)),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HomeLook.text(12,
                    weight: FontWeight.w500, color: color, height: 1.3),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The folders on phones: words in a row, with the open one underlined.
class _FolderTabs extends StatelessWidget {
  const _FolderTabs({
    required this.selected,
    required this.countOf,
    required this.onSelected,
  });

  final _InboxFilter selected;
  final int Function(_InboxFilter folder) countOf;
  final ValueChanged<_InboxFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (isGlassLook(context)) {
      return IosChips<_InboxFilter>(
        bleed: isGlassPhone(context),
        values: _InboxFilter.values,
        selected: selected,
        label: (folder) => folder.label(l10n),
        keyOf: (folder) => 'inbox-filter-${folder.name}',
        // All repeats what the others say.
        count: (folder) => folder == _InboxFilter.all ? 0 : countOf(folder),
        semantics: (folder) => countOf(folder) > 0
            ? '${folder.label(l10n)}, ${l10n.inboxUnreadLabel(countOf(folder))}'
            : folder.label(l10n),
        onSelected: onSelected,
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final folder in _InboxFilter.values) ...[
            if (folder != _InboxFilter.values.first) const SizedBox(width: 16),
            _tab(l10n, folder, countOf(folder)),
          ],
        ],
      ),
    );
  }

  Widget _tab(AppLocalizations l10n, _InboxFilter folder, int count) {
    final on = folder == selected;
    final label = folder.label(l10n);
    return CalmTap(
      key: Key('inbox-filter-${folder.name}'),
      onTap: () => onSelected(folder),
      label: count > 0 ? '$label, ${l10n.inboxUnreadLabel(count)}' : label,
      selected: on,
      radius: 8,
      // As [CalmTabs], with the count of what is unread.
      builder: (context, hovered) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Container(
            padding: const EdgeInsets.only(bottom: 4),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  width: 2,
                  color: on
                      ? HomeLook.accent
                      : HomeLook.accent.withValues(alpha: 0),
                ),
              ),
            ),
            child: Row(
              children: [
                Text(
                  label,
                  style: HomeLook.text(15,
                      weight: FontWeight.w500,
                      color: on || hovered ? HomeLook.ink : HomeLook.muted),
                ),
                // All repeats what the others say.
                if (count > 0 && folder != _InboxFilter.all) ...[
                  const SizedBox(width: 6),
                  _Count(count),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The search at the top of the inbox, always there.
class InboxSearchField extends StatelessWidget {
  const InboxSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: color),
        );
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        key: const Key('inbox-search-field'),
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        textAlignVertical: TextAlignVertical.center,
        style: HomeLook.text(15, color: HomeLook.ink),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: HomeLook.text(15, color: HomeLook.muted),
          prefixIcon: Icon(
              iosIcon(context, CupertinoIcons.search, BootstrapIcons.search),
              size: isGlassLook(context) ? 18 : 16,
              color: HomeLook.muted),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  key: const Key('inbox-search-clear'),
                  tooltip: context.l10n.inboxCloseSearch,
                  iconSize: 16,
                  onPressed: onClear,
                  icon:
                      Icon(BootstrapIcons.x_circle_fill, color: HomeLook.muted),
                ),
          isDense: true,
          contentPadding: EdgeInsets.zero,
          filled: true,
          fillColor: isGlassLook(context) ? HomeLook.fill : HomeLook.soft,
          border: border(Colors.transparent),
          enabledBorder: border(Colors.transparent),
          focusedBorder:
              border(isGlassLook(context) ? HomeLook.line : HomeLook.accent),
        ),
      ),
    );
  }
}

/// A friend found by the search; tapping starts a chat.
class _FriendRow extends StatelessWidget {
  const _FriendRow({super.key, required this.friend, required this.onTap});

  final SocialUser friend;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: CalmTap(
          onTap: onTap,
          radius: 14,
          builder: (context, hovered) => Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: hovered ? HomeLook.soft : null,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                TakeAvatar(
                    name: friend.username, url: friend.avatarUrl, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    friend.username,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HomeLook.text(15,
                        weight: FontWeight.w500, color: HomeLook.ink),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

/// The right pane before a chat is picked.
class _EmptyPane extends StatelessWidget {
  const _EmptyPane({required this.text, required this.onNew});

  final String text;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) => ChatPaper(
        key: const Key('chat-pane-empty'),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ChatChip(text),
              const SizedBox(height: 8),
              CalmPill(
                key: const Key('inbox-empty-new'),
                icon: BootstrapIcons.pencil_square,
                text: context.l10n.inboxNewMessage,
                tone: CalmPillTone.accent,
                onTap: onNew,
              ),
            ],
          ),
        ),
      );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.child,
    this.strong = false,
  });

  final String label;
  final VoidCallback onTap;
  final Widget child;

  /// The main thing to do here.
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final fg = strong ? LuxeColors.bg : LuxeColors.text;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: strong
              ? LuxeColors.text
              : isGlassLook(context)
                  ? HomeLook.fill
                  : HomeLook.soft,
          shape: const StadiumBorder(),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: Container(
              height: inboxActionsHeight,
              constraints: BoxConstraints(minWidth: inboxActionsHeight),
              padding: EdgeInsets.symmetric(
                  horizontal: isGlassLook(context) ? 11 : 13),
              child: Center(
                widthFactor: 1,
                child: IconTheme(
                  data: IconThemeData(
                      color: fg, size: isGlassLook(context) ? 19 : 18),
                  child: DefaultTextStyle(
                    style:
                        HomeLook.text(15, weight: FontWeight.w500, color: fg),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One conversation in the list: picture, name, last message, time, unread.
class ConversationTile extends StatelessWidget {
  const ConversationTile({
    super.key,
    required this.conversation,
    required this.meId,
    required this.onTap,
    this.onOptions,
    this.selected = false,
    this.draft,
    this.flush = false,
  });

  /// Phones: lines up with the page instead of standing in from it.
  final bool flush;

  /// Words typed there and not sent.
  final String? draft;

  final Conversation conversation;
  final int? meId;
  final VoidCallback onTap;

  /// Opens the chat's options (hold, or right-click on desktop and web).
  final VoidCallback? onOptions;

  /// Highlighted as the chat open in the side pane.
  final bool selected;

  /// The picture on iPhone, and where the words start beside it.
  static const _iosFace = 48.0;
  static const iosWords = 2 + _iosFace + 12;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final last = conversation.lastMessage;
    final unread = conversation.looksUnread;
    final String preview;
    if (last == null) {
      preview = l10n.inboxNoMessagesYet;
    } else {
      final text = last.deleted
          ? l10n.chatMessageDeleted
          : last.isSystem
              ? systemText(l10n, last, meId)
              : messageSnippet(l10n, last, mine: last.sender.id == meId);
      if (last.isSystem) {
        preview = text;
      } else if (last.sender.id == meId) {
        preview = l10n.inboxYouSaid(text);
      } else if (!conversation.isDirect) {
        preview = '${last.sender.username}: $text';
      } else {
        preview = text;
      }
    }
    // The open chat is filled with the accent, so its words change with it.
    final ink = selected ? HomeLook.onAccent : LuxeColors.text;
    final quiet =
        selected ? HomeLook.onAccent.withValues(alpha: .78) : LuxeColors.muted;
    // Muted chats keep a quiet grey badge.
    final badgeColor = selected
        ? HomeLook.onAccent
        : conversation.muted
            ? LuxeColors.muted
            : HomeLook.accent;
    final badgeText = selected
        ? HomeLook.accent
        : conversation.muted
            ? LuxeColors.bg
            : HomeLook.onAccent;
    final draft = selected ? null : this.draft?.trim();
    // Direct chats: whether my last message was read.
    final sentByMe = conversation.isDirect &&
        last != null &&
        !last.isSystem &&
        !last.deleted &&
        last.sender.id == meId;
    final seenAt = conversation.seenAt;
    final read = sentByMe && seenAt != null && !last.createdAt.isAfter(seenAt);

    final ios = isGlassPhone(context);
    return SizedBox(
      // Room for two lines at any text size.
      height: isGlassLook(context)
          ? math.max(
              ios ? 70 : 68, 22 + MediaQuery.textScalerOf(context).scale(46))
          : 68,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: flush ? 0 : 8),
        child: Material(
          color: selected ? HomeLook.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            // Never see-through: the fade from the grey would pass through black.
            hoverColor: selected ? HomeLook.accent : HomeLook.soft,
            focusColor: selected ? HomeLook.accent : HomeLook.soft,
            onTap: onTap,
            onLongPress: onOptions,
            onSecondaryTap: onOptions,
            child: Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: flush ? 2 : 8, vertical: 8),
              child: Row(
                children: [
                  ConversationAvatar(
                    conversation: conversation,
                    meId: meId,
                    size: ios ? _iosFace : 48,
                  ),
                  SizedBox(width: ios ? 12 : 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                conversation.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: ink,
                                  fontSize: ios ? 16 : 15,
                                  fontWeight: ios && unread
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            if (conversation.muted) ...[
                              const SizedBox(width: 4),
                              Semantics(
                                label: l10n.inboxMutedLabel,
                                child: Icon(BootstrapIcons.bell_slash,
                                    key: const Key('conversation-muted'),
                                    size: 13,
                                    color: quiet),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text.rich(
                          TextSpan(children: [
                            if (draft != null && draft.isNotEmpty) ...[
                              TextSpan(
                                text: '${l10n.chatDraft}: ',
                                style: TextStyle(color: ChatLook.danger),
                              ),
                              TextSpan(text: draft),
                            ] else
                              TextSpan(text: preview),
                          ]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: unread ? ink : quiet,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (sentByMe) ...[
                              Icon(
                                read
                                    ? BootstrapIcons.check2_all
                                    : BootstrapIcons.check2,
                                key: Key(read
                                    ? 'conversation-read'
                                    : 'conversation-sent'),
                                size: 15,
                                color: selected ? ink : HomeLook.accent,
                                semanticLabel: read ? l10n.chatSeen : null,
                              ),
                              const SizedBox(width: 3),
                            ],
                            Text(
                              relativeTakeTime(context, conversation.updatedAt),
                              maxLines: 1,
                              style: TextStyle(
                                color: unread ? ink : quiet,
                                fontSize: 12,
                                fontWeight:
                                    unread ? FontWeight.w500 : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        if (conversation.unread > 0)
                          Semantics(
                            label: l10n.inboxUnreadLabel(conversation.unread),
                            excludeSemantics: true,
                            child: Container(
                              constraints: const BoxConstraints(
                                minWidth: 20,
                                minHeight: 20,
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: badgeColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${conversation.unread}',
                                style: TextStyle(
                                  color: badgeText,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          )
                        else if (conversation.markedUnread)
                          Semantics(
                            label: l10n.chatMarkUnread,
                            excludeSemantics: true,
                            child: Container(
                              key: const Key('conversation-marked-unread'),
                              width: 10,
                              height: 10,
                              margin: const EdgeInsets.symmetric(vertical: 5),
                              decoration: BoxDecoration(
                                color: badgeColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                          )
                        else if (conversation.pinned)
                          Semantics(
                            label: l10n.inboxPinnedLabel,
                            child: Icon(BootstrapIcons.pin_angle_fill,
                                key: const Key('conversation-pinned'),
                                size: 14,
                                color: quiet),
                          )
                        else
                          const SizedBox(height: 20),
                      ],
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
}

class _Message extends StatelessWidget {
  const _Message({required this.title, this.body, this.action});

  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 8),
        child: Column(
          children: [
            Icon(BootstrapIcons.chat_square_text,
                size: 34, color: LuxeColors.muted),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: LuxeColors.text,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (body != null) ...[
              const SizedBox(height: 3),
              Text(
                body!,
                textAlign: TextAlign.center,
                style: TextStyle(color: LuxeColors.muted, fontSize: 13),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 6), action!],
          ],
        ),
      );
}
