import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/auth/auth_cubit.dart';
import '../../../../core/auth/auth_state.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/realtime/realtime.dart';
import '../../../../core/routing/app_address.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../messaging/data/messaging_models.dart';
import '../../../messaging/data/messaging_repository.dart';
import '../../../messaging/views/chat_message_tile.dart'
    show messageSnippet, systemText;
import '../../../messaging/views/conversation_avatar.dart';
import '../../../profile/data/profile_repository.dart';
import '../../bloc/notifications_cubit.dart';
import '../../data/social_models.dart';
import '../../data/social_repository.dart';
import 'notice_banner.dart';
import 'notice_copy.dart';
import 'notice_leads.dart';
import 'notice_reply.dart';
import 'notice_picture.dart';

/// Shows what just happened over whatever page is open: a card from the bell
/// that should not wait, or a message. Nothing for what is on the page already,
/// for muted chats and for what was switched off.
class NoticeHost extends StatefulWidget {
  const NoticeHost({
    super.key,
    required this.navigatorKey,
    required this.child,
    this.social,
    this.messaging,
    this.profile,
    this.realtime,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  // The API and the app's own socket when left out.
  final SocialRepository? social;
  final MessagingRepository? messaging;
  final ProfileRepository? profile;
  final RealtimeService? realtime;

  /// The chats the shell has just read, for votes that are about to close.
  static final ValueNotifier<List<Conversation>> chats =
      ValueNotifier(const []);

  @override
  State<NoticeHost> createState() => _NoticeHostState();
}

class _NoticeHostState extends State<NoticeHost> {
  late final SocialRepository _social = widget.social ?? SocialRepository();
  late final MessagingRepository _messaging =
      widget.messaging ?? ApiMessagingRepository();
  late final ProfileRepository _profile = widget.profile ?? ProfileRepository();
  late final _leads =
      NoticeLeads(social: _social, messaging: _messaging, profile: _profile);

  /// Answers what can be answered on a banner.
  late final _cards = NotificationsCubit(social: _social);
  late final RealtimeService _service =
      widget.realtime ?? RealtimeService.instance;

  StreamSubscription<RealtimeEvent>? _events;

  /// Those waiting to be shown; the first one is on show.
  List<NoticeBannerData> _queue = const [];
  static const _most = 3;

  int? _me;
  bool _signedIn = false;

  /// Votes that close, by chat, and those already told of.
  final Map<int, Timer> _closing = {};
  final Set<(int, DateTime)> _told = {};

  @override
  void initState() {
    super.initState();
    _events = _service.events.listen((event) => unawaited(_on(event)));
    NoticeHost.chats.addListener(_readChats);
    _signedIn = context.read<AuthCubit>().state.isAuthenticated;
  }

  @override
  void dispose() {
    unawaited(_events?.cancel());
    NoticeHost.chats.removeListener(_readChats);
    unawaited(_cards.close());
    _forgetVotes();
    super.dispose();
  }

  void _forgetVotes() {
    for (final timer in _closing.values) {
      timer.cancel();
    }
    _closing.clear();
  }

  void _follow(AuthState auth) {
    final signedIn = auth.isAuthenticated;
    if (signedIn == _signedIn) return;
    _signedIn = signedIn;
    // Somebody else may sign in next.
    _me = null;
    _told.clear();
    _forgetVotes();
    NotificationSwitches.current.value = null;
    if (_queue.isNotEmpty) setState(() => _queue = const []);
  }

  BuildContext? get _page => widget.navigatorKey.currentContext;

  AppRouter? get _router =>
      _page == null ? null : AppRouterScope.maybeOf(_page!);

  /// Where a page opens from here: beside the side panel on wide windows.
  BuildContext? get _pages => _router?.pages?.context ?? _page;

  Future<int?> _whoAmI() async {
    if (_me != null) return _me;
    try {
      return _me = (await _profile.fetchMe()).id;
    } catch (_) {
      return null;
    }
  }

  Future<bool> _chatsOn() async {
    final known = NotificationSwitches.current.value;
    if (known != null) return known.chats;
    try {
      final read = await _social.notificationSwitches();
      NotificationSwitches.current.value = read;
      return read.chats;
    } catch (_) {
      // A server from before the switches: chats were never off.
      return true;
    }
  }

  Future<void> _on(RealtimeEvent event) async {
    if (!_signedIn) return;
    try {
      switch (event.name) {
        case 'notification.created' when event.data['loud'] == true:
          final id = event.id('id');
          if (id != null) await _card(id);
        case 'message.created':
          await _message(event);
        case 'message.reacted':
          await _reaction(event);
        case 'conversation.created':
          await _newGroup(event);
      }
    } on Exception {
      // The bell and the Inbox have it all the same.
    }
  }

  Future<void> _card(int id) async {
    // It comes in on the page itself.
    if (_router?.top == AppAddress.notifications) return;
    final item = await _social.notification(id);
    if (item == null || item.read || !mounted || !_signedIn) return;
    final l10n = context.l10n;
    final copy = noticeCopy(l10n, item);
    _show(NoticeBannerData(
      id: 'card-$id',
      picture: (context) => NoticePicture(item,
          width: 42, ground: NoticeBanner.groundOf(context)),
      title: copy.title,
      names: copy.names,
      body: copy.said.isNotEmpty ? '' : copy.body,
      said: copy.said,
      hidden: copy.hidden,
      label: switch (copy.act) {
        // As short as there is room for.
        NoticeAct.keep => '+ ${l10n.homeWatchlistTitle}',
        null || NoticeAct.open => null,
        _ => copy.label,
      },
      settle: switch (copy.act) {
        NoticeAct.keep => () => _settle(item, _cards.keep),
        NoticeAct.join => () => _settle(item, _cards.join),
        NoticeAct.followBack => () => _settle(item, _cards.followBack),
        _ => null,
      },
      onAct: () => _go((context) async {
        unawaited(_read(item));
        if (copy.act == NoticeAct.reply) {
          await showNoticeReply(context, item,
              onSend: (text) => _cards.reply(item, text));
          return;
        }
        await _leads.act(context, item, copy.act!);
      }),
      onOpen: () => _go((context) async {
        unawaited(_read(item));
        await _leads.open(context, item);
      }),
    ));
  }

  /// Answers a card from its banner, and says what is now true.
  Future<String?> _settle(NotificationItem item,
      Future<NoticeOutcome> Function(NotificationItem item) answer) async {
    final outcome = await answer(item);
    if (!mounted) return null;
    final l10n = context.l10n;
    if (outcome != NoticeOutcome.done) {
      final page = _pages;
      if (page != null && page.mounted) {
        ScaffoldMessenger.maybeOf(page)?.toastFailed(
            outcome == NoticeOutcome.gone
                ? l10n.friendRequestGone
                : l10n.friendActionFailed);
      }
      return null;
    }
    return switch (noticeCopy(l10n, item).act) {
      NoticeAct.keep => item.kind == NotificationKind.movieSuggestion
          ? l10n.noticeKeptTold(item.actor?.username ?? '')
          : l10n.noticeOnToWatch,
      NoticeAct.join => l10n.noticeYouAreIn,
      _ => l10n.notificationsNowFriends,
    };
  }

  Future<void> _read(NotificationItem item) async {
    try {
      await _social.markNotificationRead(item.id);
    } catch (_) {
      // It keeps its dot.
    }
  }

  Future<void> _message(RealtimeEvent event) async {
    final id = event.id('conversation');
    if (id == null || (_router?.isAt(AppAddress.inbox) ?? false)) return;
    final me = await _whoAmI();
    if (me == null || event.id('sender') == me || !await _chatsOn()) return;
    final chat = await _messaging.conversation(id);
    final last = chat.lastMessage;
    if (last == null || chat.muted || !mounted || !_signedIn) return;
    final said = chatNews(context.l10n, chat, last, me);
    if (said == null) return;
    _watchVote(chat, me);
    final before =
        _queue.where((banner) => banner.id == 'chat-$id').firstOrNull;
    _show(NoticeBannerData(
      id: 'chat-$id',
      picture: (_) =>
          ConversationAvatar(conversation: chat, meId: me, size: 42),
      title: said.title,
      names: said.names,
      body: said.body,
      said: said.said,
      count: (before?.count ?? 0) + 1,
      label: said.label,
      onAct: () => _go((context) async => _openChat(context, chat, me)),
      onOpen: () => _go((context) async => _openChat(context, chat, me)),
    ));
  }

  Future<void> _reaction(RealtimeEvent event) async {
    final id = event.id('conversation');
    if (id == null || (_router?.isAt(AppAddress.inbox) ?? false)) return;
    final me = await _whoAmI();
    if (me == null || !await _chatsOn()) return;
    final chat = await _messaging.conversation(id);
    final who = chat.members
        .where((member) => member.id == event.id('user'))
        .firstOrNull;
    if (who == null || chat.muted || !mounted || !_signedIn) return;
    final l10n = context.l10n;
    final last = chat.lastMessage;
    _show(NoticeBannerData(
      id: 'chat-$id',
      picture: (_) =>
          ConversationAvatar(conversation: chat, meId: me, size: 42),
      title: l10n.noticeReacted(who.username),
      names: [who.username],
      body: [
        '${event.data['emoji'] ?? ''}',
        if (last != null && last.id == event.id('message'))
          messageSnippet(l10n, last, mine: true),
      ].join(' '),
      onOpen: () => _go((context) async => _openChat(context, chat, me)),
    ));
  }

  /// Someone made a group with the viewer in it.
  Future<void> _newGroup(RealtimeEvent event) async {
    final id = event.id('conversation');
    if (id == null || (_router?.isAt(AppAddress.inbox) ?? false)) return;
    final me = await _whoAmI();
    if (me == null || !await _chatsOn()) return;
    final chat = await _messaging.conversation(id);
    final who =
        chat.members.where((member) => member.id == event.id('by')).firstOrNull;
    if (who == null || !mounted || !_signedIn) return;
    final l10n = context.l10n;
    _show(NoticeBannerData(
      id: 'chat-$id',
      picture: (_) =>
          ConversationAvatar(conversation: chat, meId: me, size: 42),
      title: l10n.noticeAddedYou(who.username, chat.title),
      names: [who.username, chat.title],
      body: _company(chat, me),
      label: l10n.noticeSayHello,
      onAct: () => _go((context) async => _openChat(context, chat, me)),
      onOpen: () => _go((context) async => _openChat(context, chat, me)),
    ));
  }

  void _openChat(BuildContext context, Conversation chat, int me) =>
      _leads.openConversation(
        chat,
        navigator: Navigator.of(context),
        router: _router,
        messaging: _messaging,
        me: me,
      );

  Future<void> _readChats() async {
    final chats = NoticeHost.chats.value;
    if (!_signedIn || chats.every((chat) => chat.vote == null)) return;
    final me = await _whoAmI();
    if (me == null || !mounted) return;
    for (final chat in chats) {
      _watchVote(chat, me);
    }
  }

  /// An hour before a vote closes, whoever has not voted hears of it once.
  void _watchVote(Conversation chat, int me) {
    _closing.remove(chat.id)?.cancel();
    final vote = chat.vote;
    if (vote == null ||
        chat.muted ||
        vote.myChoice != null ||
        (vote.stage == GroupVoteStage.keep && vote.startedById == me) ||
        _told.contains((chat.id, vote.endsAt))) {
      return;
    }
    final left = vote.endsAt.difference(DateTime.now());
    if (left <= Duration.zero) return;
    final wait = left - const Duration(hours: 1);
    _closing[chat.id] = Timer(wait.isNegative ? Duration.zero : wait, () async {
      _told.add((chat.id, vote.endsAt));
      if (!await _chatsOn() || !mounted || !_signedIn) return;
      if (_router?.isAt(AppAddress.inbox) ?? false) return;
      final l10n = context.l10n;
      _show(NoticeBannerData(
        id: 'vote-${chat.id}',
        picture: (_) =>
            ConversationAvatar(conversation: chat, meId: me, size: 42),
        title: l10n.noticeHourToVote,
        body: vote.stage == GroupVoteStage.keep
            ? l10n.noticeShouldStay(chat.title)
            : l10n.noticeWhoOwns(chat.title),
        label: l10n.noticeVote,
        onAct: () => _go((context) async => _openChat(context, chat, me)),
        onOpen: () => _go((context) async => _openChat(context, chat, me)),
      ));
    });
  }

  void _show(NoticeBannerData banner) {
    final at = _queue.indexWhere((other) => other.id == banner.id);
    if (_queue.isEmpty) unawaited(HapticFeedback.lightImpact());
    setState(() {
      if (at >= 0) {
        // The same chat again: its card says the newest thing.
        _queue = [..._queue]..[at] = banner;
      } else {
        _queue = [..._queue, banner];
        // The one on show stays; the oldest of those waiting gives way.
        if (_queue.length > _most) _queue = [..._queue]..removeAt(1);
      }
    });
  }

  void _gone(Object id) {
    if (!mounted) return;
    setState(() => _queue = _queue.where((banner) => banner.id != id).toList());
  }

  void _go(Future<void> Function(BuildContext context) open) {
    final page = _pages;
    if (page != null) unawaited(open(page));
  }

  @override
  Widget build(BuildContext context) {
    final banner = _queue.firstOrNull;
    return BlocListener<AuthCubit, AuthState>(
      listener: (_, auth) => _follow(auth),
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (banner != null)
            NoticeBanner(
              key: ValueKey(banner.id),
              banner: banner,
              onGone: () => _gone(banner.id),
            ),
        ],
      ),
    );
  }
}

/// The first few others in a group.
String _company(Conversation chat, int me) =>
    chat.others(me).take(3).map((member) => member.username).join(', ');

/// What a message says on a banner; null when it is none: lines about others
/// in the group, and posts that have a card under the bell already.
({String title, List<String> names, String body, String said, String? label})?
    chatNews(
        AppLocalizations l10n, Conversation chat, ChatMessage last, int me) {
  final name = last.sender.username;
  final group = chat.title;
  final mine =
      chat.members.where((member) => member.id == me).firstOrNull?.username;
  final forMe = mine != null && last.eventTarget == mine;
  if (last.deleted) return null;
  if (last.isSystem) {
    return switch (last.event) {
      'added' when forMe => (
          title: l10n.noticeAddedYou(name, group),
          names: [name, group],
          body: _company(chat, me),
          said: '',
          label: l10n.noticeSayHello,
        ),
      'vote_started' => (
          title: l10n.noticeShouldStay(group),
          names: [group],
          body: l10n.noticeOwnerLeaves,
          said: '',
          label: l10n.noticeVote,
        ),
      'vote_keep' => (
          title: l10n.noticeWhoOwns(group),
          names: [group],
          body: l10n.noticeGroupStays,
          said: '',
          label: l10n.noticeVote,
        ),
      'heritage' || 'passed' || 'vote_owner_won' when forMe => (
          title: l10n.noticeGroupYours(group),
          names: [group],
          body: '',
          said: '',
          label: l10n.storyOpen,
        ),
      'pinned' => (
          title: group,
          names: [group],
          body: systemText(l10n, last, me),
          said: '',
          label: null,
        ),
      _ => null,
    };
  }
  final snippet = messageSnippet(l10n, last);
  return switch (last.kind) {
    // These came with a card under the bell.
    MessageKind.take || MessageKind.challenge => null,
    MessageKind.poll when !chat.isDirect => (
        title: l10n.noticeChoosing(group),
        names: [group],
        body: '',
        said: last.poll?.question ?? snippet,
        label: l10n.noticeVote,
      ),
    _ => (
        title: chat.isDirect ? name : group,
        names: [chat.isDirect ? name : group],
        body: chat.isDirect ? snippet : '$name: $snippet',
        said: '',
        label: l10n.reviewReply,
      ),
  };
}
