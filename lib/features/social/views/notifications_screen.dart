import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/show_spoilers.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../features/home/views/explore_link.dart';
import '../../../features/home/views/widgets/calm/calm_controls.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/l10n_context.dart';
import '../../../core/realtime/realtime.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/game_button.dart';
import '../../../core/widgets/luxe_palette.dart';
import '../../../l10n/app_localizations.dart';
import '../../film_reviews/presentation/open_take.dart';
import '../../find/data/movie.dart';
import '../data/social_models.dart';
import '../data/social_repository.dart';
import '../../movie_lists/data/movie_list.dart';
import '../../movie_lists/data/movie_list_repository.dart';
import '../../movie_lists/presentation/movie_list_screen.dart';
import '../../profile/views/challenge_screen.dart';
import '../../profile/views/widgets/watch_challenge_card.dart'
    show challengeCopy;
import '../../home/views/widgets/calm/page_bar.dart';

/// Which notifications a tab shows.
enum _Tab { all, mentions, requests }

/// What they are about, chosen beside the tabs.
enum _About { all, takes, topics, lists }

/// Your notifications by tab (All, Mentions, Requests) and by what they are
/// about (takes, topics, lists), grouped: pending friend requests first, then what is new, then what came
/// earlier. Unread rows carry a dot; opening one marks it read, and Mark all
/// read clears them all. Friend requests are answered in place: Accept turns
/// the row into "You're now friends", Decline removes it with an Undo.
class NotificationsScreen extends StatefulWidget implements AddressedPage {
  @override
  String? get address => AppAddress.notifications;

  const NotificationsScreen({
    super.key,
    required this.repository,
    required this.onOpenUser,
    this.onOpenTake,
  });

  final SocialRepository repository;
  final ValueChanged<SocialUser> onOpenUser;

  /// Opens the take a share or mention points to. Defaults to its page.
  final void Function(TakeRef take, int? commentId)? onOpenTake;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotificationItem> _items = const [];

  /// Rows that were unread when the list loaded. They stay under "New" once
  /// opened, so nothing jumps between sections while you read.
  Set<int> _newAtLoad = const {};

  /// Friend requests accepted here; their row says "You're now friends".
  final Set<int> _accepted = {};
  final Set<int> _busy = {};
  _Tab _tab = _Tab.all;
  _About _about = _About.all;
  bool _loading = true;
  bool _failed = false;

  /// New notifications and cancelled requests arrive while the page is open.
  late final RealtimeRefresher _live;

  @override
  void initState() {
    super.initState();
    _load();
    _live = RealtimeRefresher(
      matches: (event) =>
          event.name == 'notification.created' ||
          event.name == 'friend_request.removed',
      onRefresh: () => unawaited(_refreshQuietly()),
    )..start();
  }

  @override
  void dispose() {
    _live.dispose();
    super.dispose();
  }

  /// Reloads without the spinner; rows that arrive now count as new too.
  Future<void> _refreshQuietly() async {
    if (_loading) return;
    try {
      final page = await widget.repository.notifications();
      if (!mounted) return;
      final known = {for (final item in _items) item.id};
      setState(() {
        _items = page.items;
        _newAtLoad = {
          ..._newAtLoad,
          for (final item in page.items)
            if (!item.read && !known.contains(item.id)) item.id,
        };
      });
    } on Exception {
      // Keep what is shown.
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page = await widget.repository.notifications();
      if (!mounted) return;
      setState(() {
        _items = page.items;
        _newAtLoad = {
          for (final item in page.items)
            if (!item.read) item.id,
        };
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  bool _isRequest(NotificationItem item) =>
      item.kind == NotificationKind.friendRequest &&
      item.friendRequestId != null;

  bool _matches(NotificationItem item, _Tab tab) => switch (tab) {
        _Tab.all => true,
        _Tab.mentions => item.kind == NotificationKind.takeMention ||
            item.kind == NotificationKind.listMention,
        _Tab.requests => item.kind == NotificationKind.friendRequest,
      };

  bool _isAbout(NotificationItem item) => switch (_about) {
        _About.all => true,
        _About.takes => item.take?.isReview ?? false,
        _About.topics => item.take != null && !item.take!.isReview,
        _About.lists => item.list != null,
      };

  int _unread(_Tab tab) =>
      _items.where((item) => !item.read && _matches(item, tab)).length;

  void _setRead(int id) => setState(() => _items = [
        for (final item in _items)
          item.id == id ? item.copyWith(read: true) : item,
      ]);

  /// Read state is cosmetic; a failed save just shows the dot again next time.
  Future<void> _markRead(NotificationItem item) async {
    if (item.read) return;
    _setRead(item.id);
    try {
      await widget.repository.markNotificationRead(item.id);
    } catch (_) {}
  }

  Future<void> _markAllRead() async {
    setState(
        () => _items = [for (final item in _items) item.copyWith(read: true)]);
    try {
      await widget.repository.markNotificationsRead();
    } catch (_) {}
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _open(NotificationItem item) {
    _markRead(item);
    if (item.challengeKey.isNotEmpty) {
      Navigator.of(context).push<void>(MaterialPageRoute<void>(
        builder: (_) => ChallengeScreen(challengeKey: item.challengeKey),
      ));
      return;
    }
    if (item.list case final list?) {
      _openList(list.id);
      return;
    }
    final take = item.take;
    if (take == null) {
      widget.onOpenUser(item.actor);
      return;
    }
    final open = widget.onOpenTake;
    if (open != null) {
      open(take, item.commentId);
      return;
    }
    openTakeById(context, take.id, replyToCommentId: item.commentId);
  }

  Future<void> _openList(int id) async {
    final navigator = Navigator.of(context);
    final l10n = context.l10n;
    final lists = ApiMovieListRepository();
    final MovieList list;
    try {
      list = await lists.fetchList(id);
    } on ServerFailure {
      if (mounted) _showSnack(l10n.linkGone);
      return;
    } catch (_) {
      if (mounted) _showSnack(l10n.listLoadFailed);
      return;
    }
    await navigator.push<void>(MaterialPageRoute<void>(
      builder: (_) => MovieListScreen(list: list, repository: lists),
    ));
  }

  Future<void> _accept(NotificationItem item) async {
    final requestId = item.friendRequestId;
    if (requestId == null || _busy.contains(item.id)) return;
    final l10n = context.l10n;
    setState(() => _busy.add(item.id));
    try {
      await widget.repository.acceptFriendRequest(requestId);
      if (!mounted) return;
      setState(() => _accepted.add(item.id));
      await _markRead(item);
    } catch (error) {
      if (!mounted) return;
      if (error is ServerFailure && error.code == 'not_found') {
        setState(() => _items = _items.where((i) => i.id != item.id).toList());
        _showSnack(l10n.friendRequestGone);
      } else {
        _showSnack(l10n.friendActionFailed);
      }
    } finally {
      if (mounted) setState(() => _busy.remove(item.id));
    }
  }

  /// Takes the request off the list at once, with Undo on the toast. The
  /// server only hears about it once the toast closes without Undo.
  void _decline(NotificationItem item) {
    final requestId = item.friendRequestId;
    if (requestId == null || _busy.contains(item.id)) return;
    final l10n = context.l10n;
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index < 0) return;
    final repository = widget.repository;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _items = [..._items]..removeAt(index));
    messenger.hideCurrentSnackBar();
    final toast = messenger.showSnackBar(SnackBar(
      content: Text(l10n.notificationsRequestDeclined(item.actor.username)),
      duration: const Duration(seconds: 4),
      // Close on its own even with Undo on it; the decline is sent then.
      persist: false,
      action: SnackBarAction(
        label: l10n.notificationsUndo,
        onPressed: () {
          if (!mounted) return;
          final at = index.clamp(0, _items.length);
          setState(() => _items = [..._items]..insert(at, item));
        },
      ),
    ));
    toast.closed.then((reason) async {
      if (reason == SnackBarClosedReason.action) return;
      try {
        await repository.declineFriendRequest(requestId);
      } catch (error) {
        final gone = error is ServerFailure && error.code == 'not_found';
        if (gone) return;
        if (mounted) {
          final at = index.clamp(0, _items.length);
          setState(() => _items = [..._items]..insert(at, item));
          messenger
              .showSnackBar(SnackBar(content: Text(l10n.friendActionFailed)));
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final anyUnread = _unread(_Tab.all) > 0;

    return Scaffold(
      backgroundColor: LuxeColors.bg,
      // Over the list, not at the edges of a wide window.
      appBar: SubpageAppBar(
        title: l10n.notificationsTitle,
        maxWidth: tokens.maxContentWidth,
        gutter: 22,
        destination: true,
        actions: [
          TextButton(
            key: const Key('notifications-mark-all'),
            onPressed: anyUnread && !_loading ? _markAllRead : null,
            style: TextButton.styleFrom(
              foregroundColor: LuxeColors.accent,
              disabledForegroundColor: LuxeColors.muted,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              textStyle: const TextStyle(
                  fontFamily: HomeLook.font,
                  fontSize: 15,
                  fontWeight: FontWeight.w500),
            ),
            child: Text(l10n.notificationsMarkAllRead),
          )
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: tokens.maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Tabs(
                  selected: _tab,
                  unread: {for (final tab in _Tab.values) tab: _unread(tab)},
                  onSelect: (tab) => setState(() {
                    _tab = tab;
                    // Requests are about nobody's post.
                    if (tab == _Tab.requests) _about = _About.all;
                  }),
                  about: _about,
                  onAbout: (about) => setState(() {
                    _about = about;
                    if (_tab == _Tab.requests) _tab = _Tab.all;
                  }),
                ),
                Expanded(child: _buildBody(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;

    if (_loading) {
      return const ShimmerLoading(LoadingShape.rows, count: 7);
    }

    if (_failed) {
      return Padding(
        padding: EdgeInsets.all(tokens.spaceLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.notificationsFailed,
              style: TextStyle(color: LuxeColors.muted, fontSize: 15),
            ),
            SizedBox(height: tokens.spaceSm),
            GameButton(
              label: l10n.profileRetry,
              style: GameButtonStyle.blue,
              onPressed: _load,
            ),
          ],
        ),
      );
    }

    if (_items.isEmpty) {
      if (!WindowSizeClass.of(context).hasSideNav) {
        return _Empty(text: l10n.notificationsEmpty);
      }
      return CalmEmpty(
        text: l10n.notificationsEmptyHint,
        action: l10n.homeSeeDiscussions,
        onAction: () => openExplore(context),
      );
    }

    final shown =
        _items.where((item) => _matches(item, _tab) && _isAbout(item)).toList();
    final requests = shown.where(_isRequest).toList();
    final rest = shown.where((item) => !_isRequest(item));
    final fresh = rest.where((item) => _newAtLoad.contains(item.id)).toList();
    final earlier =
        rest.where((item) => !_newAtLoad.contains(item.id)).toList();
    if (shown.isEmpty) return _Empty(text: l10n.notificationsNothingHere);

    Widget rowOf(NotificationItem item) {
      final busy = _busy.contains(item.id);
      final pending = _isRequest(item) && !_accepted.contains(item.id);
      return _NotificationRow(
        key: ValueKey('notification-${item.id}'),
        item: item,
        // Accepted here, or already answered (the server no longer sends the
        // request to answer).
        accepted: _accepted.contains(item.id) ||
            (item.kind == NotificationKind.friendRequest &&
                item.friendRequestId == null),
        onOpen: () => _open(item),
        onAccept: pending && !busy ? () => _accept(item) : null,
        onDecline: pending && !busy ? () => _decline(item) : null,
      );
    }

    return RefreshIndicator(
      color: LuxeColors.accent,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 40),
        children: [
          for (final (title, group) in [
            (l10n.notificationsGroupRequests, requests),
            (l10n.notificationsGroupNew, fresh),
            (l10n.notificationsGroupEarlier, earlier),
          ])
            if (group.isNotEmpty) ...[
              _GroupHeading(title),
              for (var i = 0; i < group.length; i++) ...[
                rowOf(group[i]),
                if (i < group.length - 1)
                  Divider(height: 1, thickness: 1, color: LuxeColors.hair),
              ],
            ],
        ],
      ),
    );
  }
}

/// The tabs under the title, each with its unread count, then the filter. It
/// follows them, so that nothing stands under Mark all read.
class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.selected,
    required this.unread,
    required this.onSelect,
    required this.about,
    required this.onAbout,
  });

  final _Tab selected;
  final Map<_Tab, int> unread;
  final ValueChanged<_Tab> onSelect;
  final _About about;
  final ValueChanged<_About> onAbout;

  String _label(AppLocalizations l10n, _Tab tab) => switch (tab) {
        _Tab.all => l10n.notificationsTabAll,
        _Tab.mentions => l10n.notificationsTabMentions,
        _Tab.requests => l10n.notificationsTabRequests,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Row(children: [
        Expanded(
          // One row on phones too: it scrolls rather than wraps.
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: CalmTabs<_Tab>(
              values: _Tab.values,
              selected: selected,
              label: (tab) => (unread[tab] ?? 0) > 0
                  ? '${_label(l10n, tab)} ${unread[tab]}'
                  : _label(l10n, tab),
              keyOf: (tab) => 'notifications-tab-${tab.name}',
              onSelected: onSelect,
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Under Mark all read, at the end of the line.
        _AboutFilter(about: about, onSelected: onAbout),
      ]),
    );
  }
}

/// What the notifications are about, chosen from a short menu.
class _AboutFilter extends StatelessWidget {
  const _AboutFilter({required this.about, required this.onSelected});

  final _About about;
  final ValueChanged<_About> onSelected;

  static String _label(AppLocalizations l10n, _About about) => switch (about) {
        _About.all => l10n.notificationsTabAll,
        _About.takes => l10n.exploreFilterReviews,
        _About.topics => l10n.exploreFilterTopics,
        _About.lists => l10n.exploreFilterLists,
      };

  Future<void> _choose(BuildContext context) async {
    final l10n = context.l10n;
    final chosen = await showAppSheet<_About>(
      menu: true,
      context: context,
      backgroundColor: HomeLook.card,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final choice in _About.values)
              ListTile(
                key: Key('notifications-about-${choice.name}'),
                selected: choice == about,
                title: Text(_label(l10n, choice),
                    style: HomeLook.text(15,
                        weight: FontWeight.w500, color: HomeLook.ink)),
                trailing: choice == about
                    ? Icon(BootstrapIcons.check_lg,
                        size: 16, color: HomeLook.accent)
                    : null,
                onTap: () => Navigator.of(context).pop(choice),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (chosen != null) onSelected(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final on = about != _About.all;
    return CalmPill(
      key: const Key('notifications-filter'),
      icon: on ? BootstrapIcons.funnel_fill : BootstrapIcons.funnel,
      text: on ? _label(l10n, about) : l10n.exploreFilter,
      tooltip: l10n.exploreFilter,
      tone: CalmPillTone.outline,
      small: WindowSizeClass.of(context).hasSideNav,
      height: 40,
      selected: on,
      onTap: () => _choose(context),
    );
  }
}

class _GroupHeading extends StatelessWidget {
  const _GroupHeading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 4),
        child: Semantics(
          header: true,
          child: Text(
            title,
            style: TextStyle(
              color: LuxeColors.muted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 70, horizontal: 22),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(color: LuxeColors.muted, fontSize: 15),
        ),
      );
}

/// One notification: the friend's photo with a small badge for the kind,
/// "**name** did something", the take or note it is about, and on the right
/// how long ago with an unread dot.
class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    super.key,
    required this.item,
    required this.accepted,
    required this.onOpen,
    this.onAccept,
    this.onDecline,
  });

  final NotificationItem item;
  final bool accepted;
  final VoidCallback onOpen;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  /// The app has its own names for the sagas, in the viewer's language.
  String _saga(AppLocalizations l10n) {
    final known = challengeCopy(l10n, item.challengeKey).title;
    return known == item.challengeKey ? item.message : known;
  }

  IconData get _badge => switch (item.kind) {
        NotificationKind.friendRequest => BootstrapIcons.person_plus,
        NotificationKind.friendAccepted => BootstrapIcons.person_check,
        NotificationKind.movieSuggestion => BootstrapIcons.film,
        NotificationKind.takeShared => BootstrapIcons.card_text,
        NotificationKind.takeMention ||
        NotificationKind.listMention =>
          BootstrapIcons.at,
        NotificationKind.challenge ||
        NotificationKind.challengeReminder =>
          BootstrapIcons.trophy,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = item.actor.username;
    final suggestion = item.suggestion;
    final sentence = switch (item.kind) {
      NotificationKind.friendRequest => l10n.notificationFriendRequest(name),
      NotificationKind.friendAccepted => l10n.notificationFriendAccepted(name),
      NotificationKind.movieSuggestion =>
        l10n.notificationMovieSuggestion(name, suggestion?.title ?? ''),
      NotificationKind.takeShared => l10n.notificationTakeShared(name),
      NotificationKind.takeMention => l10n.notificationTakeMention(name),
      NotificationKind.listMention =>
        l10n.notificationListMention(name, item.list?.name ?? ''),
      NotificationKind.challenge =>
        l10n.notificationChallenge(name, _saga(l10n)),
      NotificationKind.challengeReminder =>
        l10n.notificationChallengeReminder(name, _saga(l10n)),
    };
    final note = item.challengeKey.isNotEmpty
        ? ''
        : item.message.isNotEmpty
            ? item.message
            : (suggestion?.comment ?? '');
    final take = item.take;
    final takeBody = take?.body ?? '';
    final spoiler = (take?.spoiler ?? false) && !ShowSpoilers.current.value;
    final read = item.read;
    final createdAt = item.createdAt;

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          _boldName(sentence, name),
          style: TextStyle(
            color: read ? LuxeColors.muted : LuxeColors.text,
            fontSize: 15,
            height: 1.4,
          ),
        ),
        if (takeBody.isNotEmpty || spoiler) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              if (spoiler) ...[
                Icon(BootstrapIcons.eye_slash_fill,
                    size: 15, color: LuxeColors.muted),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  // Spoilers stay hidden until the take is opened.
                  spoiler ? l10n.spoilerAlert : l10n.reviewQuote(takeBody),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: LuxeColors.text,
                    fontSize: 17,
                    height: 1.4,
                    fontStyle: spoiler ? FontStyle.italic : null,
                  ),
                ),
              ),
            ],
          ),
        ],
        if (note.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            l10n.reviewQuote(note),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: LuxeColors.muted, fontSize: 13),
          ),
        ],
        if (accepted)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.notificationsNowFriends,
              style: TextStyle(color: LuxeColors.muted, fontSize: 13),
            ),
          )
        else if (onAccept != null || onDecline != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: onAccept,
                  style: FilledButton.styleFrom(
                    backgroundColor: LuxeColors.text,
                    foregroundColor: LuxeColors.bg,
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                  child: Text(l10n.friendAccept),
                ),
                OutlinedButton(
                  onPressed: onDecline,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: LuxeColors.text,
                    side: BorderSide(color: LuxeColors.hair),
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                  child: Text(l10n.friendDecline),
                ),
              ],
            ),
          ),
      ],
    );

    return InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BadgedAvatar(user: item.actor, badge: _badge),
            const SizedBox(width: 14),
            Expanded(child: body),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (createdAt != null)
                  Text(
                    _shortTime(l10n, createdAt),
                    style: TextStyle(color: LuxeColors.muted, fontSize: 12),
                  ),
                const SizedBox(height: 8),
                // The unread dot; its space stays so rows line up.
                Semantics(
                  label: read ? null : l10n.notificationsUnreadCount(1),
                  child: Container(
                    key: read ? null : Key('notification-unread-${item.id}'),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: read ? Colors.transparent : LuxeColors.accent,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The sentence with the friend's name in bold; it works in any language
/// because it looks for the name inside the translated sentence.
TextSpan _boldName(String sentence, String name) {
  final at = name.isEmpty ? -1 : sentence.indexOf(name);
  if (at < 0) return TextSpan(text: sentence);
  return TextSpan(children: [
    TextSpan(text: sentence.substring(0, at)),
    TextSpan(
      text: name,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        color: LuxeColors.text,
      ),
    ),
    TextSpan(text: sentence.substring(at + name.length)),
  ]);
}

String _shortTime(AppLocalizations l10n, DateTime createdAt) {
  final now = DateTime.now();
  final elapsed = now.difference(createdAt);
  if (elapsed.inMinutes < 1) return l10n.notificationsTimeNow;
  if (elapsed.inHours < 1) {
    return l10n.notificationsTimeMinutes(elapsed.inMinutes);
  }
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(createdAt.year, createdAt.month, createdAt.day);
  final daysAgo = today.difference(day).inDays;
  if (daysAgo == 0) return l10n.notificationsTimeHours(elapsed.inHours);
  if (daysAgo == 1) return l10n.notificationsTimeYesterday;
  return l10n.notificationsTimeDays(daysAgo);
}

/// The friend's photo (or initial on a colour picked from their name) with a
/// small round badge for the kind of notification.
class _BadgedAvatar extends StatelessWidget {
  const _BadgedAvatar({required this.user, required this.badge});

  final SocialUser user;
  final IconData badge;

  @override
  Widget build(BuildContext context) {
    final name = user.username;
    final avatar = user.avatarUrl;
    return SizedBox.square(
      dimension: 46,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: HomeLook.soft,
            backgroundImage:
                avatar == null ? null : CachedNetworkImageProvider(avatar),
            child: avatar == null
                ? Text(
                    name.isEmpty ? '?' : name[0].toUpperCase(),
                    style: TextStyle(
                      color: HomeLook.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                : null,
          ),
          PositionedDirectional(
            end: -4,
            bottom: -4,
            child: ExcludeSemantics(
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: LuxeColors.bg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(badge, size: 12, color: LuxeColors.text),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
