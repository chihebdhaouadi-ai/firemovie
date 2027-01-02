import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/realtime/realtime.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/theme/ios_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../../core/widgets/under_top_bar.dart';
import '../../../l10n/app_localizations.dart';
import '../../film_reviews/data/review_repository.dart';
import '../../film_reviews/data/take_actions_repository.dart';
import '../../home/views/explore_link.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/ios_parts.dart';
import '../../home/views/widgets/calm/page_bar.dart';
import '../../movie_lists/data/movie_list_repository.dart';
import '../../profile/data/challenge_repository.dart';
import '../../streak/bloc/streak_cubit.dart';
import '../bloc/notifications_cubit.dart';
import '../data/social_models.dart';
import '../data/social_repository.dart';
import 'notices/notice_card.dart';
import 'notices/notice_coming.dart';
import 'notices/notice_copy.dart';
import 'notices/notice_leads.dart';
import 'notices/notice_reply.dart';
import 'notices/notification_settings.dart';

/// Your notifications as cards: what is new first, then by day. Each says what
/// happened with a picture, and is answered on the spot where that is possible.
/// New ones come in on top while the page is open; one with a clock on it goes
/// when its time is up.
class NotificationsScreen extends StatefulWidget implements AddressedPage {
  @override
  String? get address => AppAddress.notifications;

  const NotificationsScreen({
    super.key,
    required this.repository,
    required this.onOpenUser,
    this.onOpenTake,
    this.challenges,
    this.reviews,
    this.lists,
    this.takes,
  });

  final SocialRepository repository;
  final ValueChanged<SocialUser> onOpenUser;

  /// Opens the post a card points to. Defaults to its page.
  final void Function(TakeRef take, int? commentId)? onOpenTake;

  // The API when left out.
  final ChallengeRepository? challenges;
  final ReviewRepository? reviews;
  final MovieListRepository? lists;
  final TakeActionsRepository? takes;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final _cubit = NotificationsCubit(
    social: widget.repository,
    challenges: widget.challenges,
    reviews: widget.reviews,
    lists: widget.lists,
  );
  late final _leads = NoticeLeads(
    social: widget.repository,
    actions: widget.takes,
    onOpenUser: widget.onOpenUser,
    onOpenTake: widget.onOpenTake,
  );

  /// New cards and cancelled requests arrive while the page is open.
  late final RealtimeRefresher _live;

  /// Times and clocks go on while the page is looked at.
  late final Timer _minute;

  /// While the first cards take the place of the shapes that stood for them.
  bool _landing = false;

  /// Cards that came in already. Scrolled back to, they are simply there.
  final Set<int> _landed = {};

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load());
    _live = RealtimeRefresher(
      matches: (event) =>
          event.name == 'notification.created' ||
          event.name == 'friend_request.removed',
      onRefresh: () => unawaited(_cubit.refresh()),
    )..start();
    _minute = Timer.periodic(const Duration(minutes: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _minute.cancel();
    _live.dispose();
    unawaited(_cubit.close());
    super.dispose();
  }

  void _tick() {
    if (!mounted) return;
    final now = DateTime.now();
    for (final item in _cubit.state.items) {
      if (item.isOver(now)) _cubit.hide(item);
    }
    setState(() {});
  }

  ScaffoldMessengerState get _toasts => ScaffoldMessenger.of(context);

  /// The list was pulled down.
  Future<void> _pulled() async {
    final l10n = context.l10n;
    final toasts = _toasts;
    if (!await _cubit.refresh()) toasts.toastFailed(l10n.notificationsFailed);
  }

  void _show(NotificationGroup? part) {
    // A part comes in as the whole list did.
    _landed.clear();
    _cubit.show(part);
  }

  void _loaded() {
    _landing = true;
    // The cards of this frame have read it by then.
    WidgetsBinding.instance.addPostFrameCallback((_) => _landing = false);
  }

  void _open(NotificationItem item) {
    unawaited(_cubit.read(item));
    unawaited(_leads.open(context, item));
  }

  Future<void> _act(NotificationItem item, NoticeAct act) async {
    final l10n = context.l10n;
    final toasts = _toasts;
    final NoticeOutcome outcome;
    switch (act) {
      case NoticeAct.followBack:
        unawaited(HapticFeedback.lightImpact());
        outcome = await _cubit.followBack(item);
        if (outcome == NoticeOutcome.gone) {
          toasts.toastFailed(l10n.friendRequestGone);
        }
      case NoticeAct.keep:
        unawaited(HapticFeedback.lightImpact());
        outcome = await _cubit.keep(item);
      case NoticeAct.join:
        unawaited(HapticFeedback.lightImpact());
        outcome = await _cubit.join(item);
      case NoticeAct.reply:
        await showNoticeReply(context, item,
            onSend: (text) => _cubit.reply(item, text));
        return;
      default:
        unawaited(_cubit.read(item));
        await _leads.act(context, item, act);
        return;
    }
    if (outcome == NoticeOutcome.failed) {
      toasts.toastFailed(l10n.friendActionFailed);
    }
  }

  Future<void> _vote(NotificationItem item, int option) async {
    final l10n = context.l10n;
    final toasts = _toasts;
    final outcome = await _cubit.vote(item, option);
    if (outcome != NoticeOutcome.done) {
      toasts.toastFailed(outcome == NoticeOutcome.gone
          ? l10n.notificationTakeGone
          : l10n.friendActionFailed);
    }
  }

  /// Takes a card off at once, with Undo on the toast. The server only hears
  /// about it once the toast closes without Undo.
  void _remove(NotificationItem item) {
    final l10n = context.l10n;
    final toasts = _toasts;
    final request = item.friendRequestId != null && !item.isFriend;
    _cubit.hide(item);
    final toast = toasts.toast(
      request
          ? l10n.notificationsRequestDeclined(item.actor?.username ?? '')
          : l10n.collectionToastRemovedLabel,
      kind: ToastKind.removed,
      action: ToastAction(
        label: l10n.notificationsUndo,
        onPressed: () => _cubit.bringBack(item),
      ),
    );
    unawaited(toast.closed.then((reason) async {
      if (reason == SnackBarClosedReason.action) return;
      if (await _cubit.forget(item) == NoticeOutcome.failed && mounted) {
        toasts.toastFailed(l10n.friendActionFailed);
      }
    }));
  }

  Future<void> _menu(NotificationItem item) async {
    final l10n = context.l10n;
    unawaited(HapticFeedback.mediumImpact());
    final group = item.kind.group;
    final choice = await showAppSheet<_Choice>(
      context: context,
      menu: true,
      showDragHandle: true,
      backgroundColor: HomeLook.card,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (choice, icon, label) in [
              if (!item.read)
                (_Choice.read, BootstrapIcons.envelope_open, l10n.chatMarkRead),
              if (group != null)
                (_Choice.fewer, BootstrapIcons.bell_slash, l10n.noticeFewer),
              // Made by the app, it goes by itself.
              if (item.id > 0)
                (_Choice.remove, BootstrapIcons.trash, l10n.friendDecline),
            ])
              IosRow(
                key: ValueKey('notice-menu-${choice.name}'),
                icon: platformIcon(context, icon),
                label: label,
                end: const SizedBox.shrink(),
                onTap: () => Navigator.of(context).pop(choice),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case _Choice.read:
        unawaited(_cubit.read(item));
      case _Choice.remove:
        _remove(item);
      case _Choice.fewer:
        final toasts = _toasts;
        if (await _cubit.quiet(group!)) {
          toasts.toastInfo(
              l10n.noticeQuietNow(notificationGroupName(l10n, group)));
        } else {
          toasts.toastFailed(l10n.profileSaveFailed);
        }
      case null:
        break;
    }
  }

  void _settings() =>
      unawaited(showNotificationSettings(context, social: widget.repository));

  @override
  Widget build(BuildContext context) => BlocProvider.value(
        value: _cubit,
        child: BlocConsumer<NotificationsCubit, NotificationsState>(
          listenWhen: (before, now) => before.loading && !now.loading,
          listener: (_, __) => _loaded(),
          builder: (context, state) => _glassWide
              ? _widePage(context, state)
              : _phonePage(context, state),
        ),
      );

  bool get _glassWide =>
      isGlassLook(context) && WindowSizeClass.of(context).hasSideNav;

  Widget _phonePage(BuildContext context, NotificationsState state) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final glass = isGlassPhone(context);
    return Scaffold(
      backgroundColor: HomeLook.background,
      // Over the list, not at the edges of a wide window.
      appBar: SubpageAppBar(
        // Large over the list in the glass look.
        title: glass ? null : l10n.notificationsTitle,
        maxWidth: tokens.maxContentWidth,
        gutter: 16,
        destination: true,
        actions: [
          Flexible(child: _MarkAll(state: state, onTap: _cubit.readAll)),
          IosRoundButton(
            key: const Key('notifications-settings'),
            icon: iosIcon(context, CupertinoIcons.slider_horizontal_3,
                BootstrapIcons.sliders),
            label: l10n.profileSettingsTooltip,
            onTap: _settings,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        // Runs on under the home indicator there.
        bottom: !glass,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: tokens.maxContentWidth),
            child: RefreshIndicator(
              color: HomeLook.accent,
              onRefresh: _pulled,
              child: _list(
                context,
                state,
                padding: EdgeInsets.fromLTRB(
                    16,
                    0,
                    16,
                    40 +
                        (glass ? MediaQuery.viewPaddingOf(context).bottom : 0)),
                top: [
                  if (glass)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: IosTitle(l10n.notificationsTitle),
                    ),
                  _Parts(state: state, onSelect: _show),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Windows with a side panel: all of it scrolls as one, on under the shell's
  /// bar.
  Widget _widePage(BuildContext context, NotificationsState state) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: HomeLook.background,
      body: UnderTopBar(
        builder: (context, inset) => LayoutBuilder(
          builder: (context, room) {
            final side = ((room.maxWidth - PageWidth.column) / 2)
                .clamp(24.0, double.infinity);
            return _list(
              context,
              state,
              padding: EdgeInsets.fromLTRB(side, inset + 24, side, 56),
              top: [
                Row(
                  children: [
                    Expanded(child: CalmPageTitle(l10n.notificationsTitle)),
                    _MarkAll(state: state, onTap: _cubit.readAll),
                    const SizedBox(width: 8),
                    CalmPill(
                      key: const Key('notifications-settings'),
                      icon: CupertinoIcons.slider_horizontal_3,
                      label: l10n.profileSettingsTooltip,
                      tooltip: l10n.profileSettingsTooltip,
                      tone: CalmPillTone.soft,
                      height: 40,
                      onTap: _settings,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _Parts(state: state, onSelect: _show),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    NotificationsState state, {
    required EdgeInsets padding,
    required List<Widget> top,
  }) {
    final l10n = context.l10n;
    final shaky = state.group == null || state.group == NotificationGroup.me
        ? _shakyBucket(context)
        : null;
    final rows = <Widget>[
      ...top,
      if (state.loading)
        NoticesComing(parts: [
          for (final part in const [
            null,
            NotificationGroup.friends,
            NotificationGroup.answers,
          ])
            _Parts.label(l10n, part),
        ])
      else if (state.failed && state.items.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 40),
          child: CalmEmpty(
            text: l10n.notificationsFailed,
            action: l10n.profileRetry,
            onAction: _cubit.load,
          ),
        )
      else ...[
        if (shaky != null) ...[
          const SizedBox(height: 16),
          _card(state, shaky, 0),
        ],
        ..._sections(context, state, afterFirst: shaky != null),
        if (shaky == null && !state.shown.any((item) => !_left(state, item)))
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: CalmEmpty(
              text: l10n.notificationsEmptyHint,
              action: l10n.homeSeeDiscussions,
              onAction: () => openExplore(context),
            ),
          ),
      ],
    ];
    // Not by number: a card that moves down for a new one stays the same card.
    return ListView(
      key: const ValueKey('notifications-list'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: padding,
      children: rows,
    );
  }

  static bool _left(NotificationsState state, NotificationItem item) =>
      state.leaving.contains(item.id);

  /// The evening of a day without popcorn: the only card the app makes itself,
  /// there only while it is true.
  NotificationItem? _shakyBucket(BuildContext context) {
    final state = StreakCubit.watch(context);
    final days = state?.streak?.days ?? 0;
    if (state == null || !state.shaky || days == 0) return null;
    return NotificationItem(
      id: 0,
      kind: NotificationKind.bucketShaky,
      read: false,
      facts: {'count': days},
    );
  }

  /// What is there under the open part, by when it came.
  List<Widget> _sections(BuildContext context, NotificationsState state,
      {required bool afterFirst}) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final week = today.subtract(const Duration(days: 6));
    final sections = <(String, List<NotificationItem>)>[
      (l10n.notificationsGroupNew, []),
      (l10n.activityToday, []),
      (l10n.leaderboardPeriodWeek, []),
      (l10n.notificationsGroupEarlier, []),
    ];
    for (final item in state.shown) {
      final at = item.createdAt;
      final section = state.fresh.contains(item.id)
          ? 0
          : at == null || at.isBefore(week)
              ? 3
              : at.isBefore(today)
                  ? 2
                  : 1;
      sections[section].$2.add(item);
    }
    var index = afterFirst ? 1 : 0;
    return [
      for (final (title, items) in sections)
        if (items.isNotEmpty) ...[
          // The heading goes with the last of its cards.
          NoticeMotion(
            key: ValueKey('section-${state.group?.name}-$title'),
            arrives: false,
            leaving: items.every((item) => _left(state, item)),
            child: _Heading(title),
          ),
          for (final item in items) _card(state, item, index++),
        ],
    ];
  }

  Widget _card(NotificationsState state, NotificationItem item, int index) {
    final phone = MediaQuery.sizeOf(context).width < 640;
    Widget card = NoticeCard(
      key: ValueKey('notification-${item.id}'),
      item: item,
      busy: state.busy.contains(item.id),
      kept: state.kept.contains(item.id),
      reply: state.replies[item.id],
      arrived: state.arrived.contains(item.id),
      onOpen: () => _open(item),
      onAct: (act) => unawaited(_act(item, act)),
      onDecline: () => _remove(item),
      onVote: (option) => unawaited(_vote(item, option)),
      onMenu: () => unawaited(_menu(item)),
    );
    if (phone && item.id > 0) {
      card = Dismissible(
        key: ValueKey('swipe-${item.id}'),
        direction: DismissDirection.endToStart,
        dismissThresholds: const {DismissDirection.endToStart: .34},
        background: const _Bin(),
        // The list folds it away itself, so that Undo can unfold it.
        confirmDismiss: (_) async {
          unawaited(HapticFeedback.mediumImpact());
          _remove(item);
          return false;
        },
        child: card,
      );
    }
    return NoticeMotion(
      key: ValueKey('notice-${state.group?.name}-${item.id}'),
      arrives: state.arrived.contains(item.id),
      leaving: _left(state, item),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: NoticeLanding(
          index: index,
          // Past the fold they are simply there.
          play: index < 9 && !state.arrived.contains(item.id),
          first: () => _landed.add(item.id),
          lands: _landing,
          child: card,
        ),
      ),
    );
  }
}

enum _Choice { read, fewer, remove }

/// Clears the number on the bell; gone when there is none.
class _MarkAll extends StatelessWidget {
  const _MarkAll({required this.state, required this.onTap});

  final NotificationsState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final any = !state.loading && state.unread(null) > 0;
    return IgnorePointer(
      ignoring: !any,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 260),
        opacity: any ? 1 : 0,
        child: CalmPill(
          key: const Key('notifications-mark-all'),
          text: context.l10n.notificationsMarkAllRead,
          tone: isGlassPhone(context) ? CalmPillTone.plain : CalmPillTone.soft,
          height: 40,
          onTap: any ? onTap : null,
        ),
      ),
    );
  }
}

/// The parts of the list, those with something in them, each with what is new
/// there.
class _Parts extends StatelessWidget {
  const _Parts({required this.state, required this.onSelect});

  final NotificationsState state;
  final ValueChanged<NotificationGroup?> onSelect;

  static String label(AppLocalizations l10n, NotificationGroup? group) =>
      switch (group) {
        null => l10n.notificationsTabAll,
        NotificationGroup.friends => l10n.homeTabFriends,
        NotificationGroup.answers => l10n.noticeTabAnswers,
        NotificationGroup.common => l10n.listStepFilms,
        NotificationGroup.challenges => l10n.navChallenges,
        NotificationGroup.me => l10n.noticeTabYou,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // One part alone is the whole list.
    if (state.groups.length < 2 && state.group == null) {
      return const SizedBox.shrink();
    }
    String spoken(NotificationGroup? group) {
      final unread = state.unread(group);
      return unread > 0
          ? '${label(l10n, group)}, ${l10n.notificationsUnreadCount(unread)}'
          : label(l10n, group);
    }

    return IosChips<NotificationGroup?>(
      values: [null, ...state.groups],
      selected: state.group,
      label: (group) => label(l10n, group),
      count: state.unread,
      semantics: spoken,
      keyOf: (group) => 'notifications-part-${group?.name ?? 'all'}',
      onSelected: onSelect,
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
        child: Semantics(
          header: true,
          child: Text(
            title,
            style: HomeLook.text(isGlassPhone(context) ? 19 : 21,
                weight: FontWeight.w600, color: HomeLook.ink),
          ),
        ),
      );
}

/// What shows behind a card that is pushed aside.
class _Bin extends StatelessWidget {
  const _Bin();

  @override
  Widget build(BuildContext context) => Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 24),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: .16),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Icon(platformIcon(context, BootstrapIcons.trash),
            size: 22, color: AppColors.error),
      );
}
