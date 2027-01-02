import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:url_launcher/url_launcher.dart';

import '../../../core/layout/window_size.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/theme/ios_icons.dart';
import '../../../core/widgets/app_sheet.dart' show LastClick;
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/l10n_context.dart';
import '../../../core/realtime/realtime.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../../core/ios_motion.dart';
import '../../../core/widgets/luxe_palette.dart';
import '../data/messaging_models.dart';
import '../data/messaging_repository.dart';
import 'chat_drafts.dart';
import 'chat_look.dart';
import 'chat_message_tile.dart';
import 'chat_options.dart';
import 'chat_sheets.dart';
import 'conversation_avatar.dart';
import 'emoji_panel.dart';
import 'group_info_screen.dart';

/// How often an open chat checks for new messages, reactions and votes.
const chatPollInterval = Duration(seconds: 4);

/// Picks a photo or video from the device; tests pass their own.
typedef PickMedia = Future<XFile?> Function(MessageKind kind);

Future<XFile?> _defaultPickMedia(MessageKind kind) {
  final picker = ImagePicker();
  return kind == MessageKind.video
      ? picker.pickVideo(source: ImageSource.gallery)
      : picker.pickImage(
          source: ImageSource.gallery, maxWidth: 2048, imageQuality: 85);
}

/// One conversation: a pinned bar, the messages (Discord style, grouped by
/// sender), the owner's leave vote while one runs, and a composer with
/// mentions, emoji / GIF / sticker panel and photo, video, movie and poll
/// posts. Holding a message reacts, replies, pins or mentions.
class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.conversation,
    required this.repository,
    required this.meId,
    this.embedded = false,
    this.pickMedia = _defaultPickMedia,
    this.searchMovies = searchFilms,
    this.onLeft,
    this.loadFriends,
    this.onChanged,
  });

  /// Something was sent, changed or deleted here, so a list beside the chat
  /// can show it at once.
  final VoidCallback? onChanged;

  final Conversation conversation;
  final MessagingRepository repository;
  final int? meId;

  /// Drawn inside a pane (the wide inbox) instead of as its own page: no
  /// back button, a plain header row and rounded edges.
  final bool embedded;
  final PickMedia pickMedia;
  final MovieSearch searchMovies;

  /// My friends, for adding people to a group; null hides "Add members".
  final Future<List<ChatUser>> Function()? loadFriends;

  /// Called after leaving the group (the chat closes itself as a page).
  final VoidCallback? onLeft;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

/// What the bottom panel is open for.
sealed class _Panel {
  const _Panel();
}

final class _ComposerPanel extends _Panel {
  const _ComposerPanel();
}

final class _ReactionPanel extends _Panel {
  const _ReactionPanel(this.messageId);
  final int messageId;
}

class _ChatScreenState extends State<ChatScreen> {
  final _composer = TextEditingController();
  late final _focus = FocusNode(onKeyEvent: _onKey);
  final _scroll = ScrollController();
  final List<ChatMessage> _messages = [];

  /// The newest message there was when the chat opened: later ones rise in.
  int? _newestAtOpen;
  final Map<int, GlobalKey> _keys = {};
  late Conversation _convo = widget.conversation;

  /// Live updates over the realtime socket; polls REST while it is down.
  late final RealtimeRefresher _live;
  bool _loading = true;
  bool _sending = false;
  ChatMessage? _replyTo;

  /// My message being edited in the composer, if any.
  ChatMessage? _editing;
  _Panel? _panel;
  String? _mentionQuery;
  int? _flashId;
  Timer? _flash;
  int _pinIndex = 0;

  /// The first message that was new when the chat opened.
  int? _firstNewId;

  /// Reading older messages: new ones wait under the button that goes down.
  bool _away = false;
  int _waiting = 0;

  /// Search in this chat: null while it is closed.
  String? _find;
  final _finder = TextEditingController();
  int _findIndex = 0;

  int? get _me => widget.meId;
  bool get _isOwner => _convo.isOwner(_me);

  @override
  void initState() {
    super.initState();
    _composer
      ..text = ChatDrafts.instance.of(_convo.id) ?? ''
      ..addListener(_watchMention)
      ..addListener(_keepDraft);
    _scroll.addListener(_watchScroll);
    unawaited(_load());
    _live = RealtimeRefresher(
      fallbackInterval: chatPollInterval,
      matches: (event) =>
          event.isAboutConversation(_convo.id) &&
          (event.name.startsWith('message.') ||
              event.name == 'conversation.updated'),
      onRefresh: () => unawaited(_refresh()),
    )..start();
  }

  @override
  void dispose() {
    _live.dispose();
    _flash?.cancel();
    _composer.dispose();
    _focus.dispose();
    _scroll.dispose();
    _finder.dispose();
    super.dispose();
  }

  void _keepDraft() {
    // Words of a message being changed are not a new message.
    if (_editing == null) ChatDrafts.instance.keep(_convo.id, _composer.text);
  }

  void _watchScroll() {
    final position = _scroll.position;
    final away = position.maxScrollExtent - position.pixels > 160;
    if (away == _away) return;
    setState(() {
      _away = away;
      if (!away) _waiting = 0;
    });
  }

  double _viewport = 0;

  /// The keyboard or the emoji box took room: the newest message stays in
  /// view for whoever was looking at it.
  bool _stayAtEnd(ScrollMetricsNotification note) {
    final viewport = note.metrics.viewportDimension;
    final smaller = viewport < _viewport;
    _viewport = viewport;
    if (smaller && !_away) _scrollToEnd(animate: false);
    return false;
  }

  /// Enter sends and Shift + Enter starts a line where there is a keyboard;
  /// Escape lets go of what is being done.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      if (_panel != null) {
        setState(() => _panel = null);
      } else if (_editing != null) {
        _cancelEdit();
      } else if (_replyTo != null) {
        setState(() => _replyTo = null);
      } else {
        return KeyEventResult.ignored;
      }
      return KeyEventResult.handled;
    }
    final enter = event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter;
    // While Japanese or Korean is being put together, Enter picks a word.
    final composing = _composer.value.composing;
    if (!enter ||
        HardwareKeyboard.instance.isShiftPressed ||
        (composing.isValid && !composing.isCollapsed)) {
      return KeyEventResult.ignored;
    }
    unawaited(_send());
    return KeyEventResult.handled;
  }

  GlobalKey _keyFor(int id) => _keys.putIfAbsent(id, GlobalKey.new);

  Future<void> _load() async {
    try {
      final messages = await widget.repository.messages(_convo.id);
      if (!mounted) return;
      setState(() {
        _messages
          ..clear()
          ..addAll(messages);
        _loading = false;
        _firstNewId = _firstNewIn(messages);
      });
      _scrollToStart();
    } on Exception {
      if (mounted) setState(() => _loading = false);
    }
    unawaited(_refreshConversation());
  }

  /// The chat knows how many are new; the last that many from others are.
  int? _firstNewIn(List<ChatMessage> messages) {
    var left = widget.conversation.unread;
    int? first;
    for (final m in messages.reversed) {
      if (left == 0) break;
      if (m.sender.id == _me || m.isSystem) continue;
      first = m.id;
      left--;
    }
    return first;
  }

  /// Opens at the new messages, or at the end when there are none.
  void _scrollToStart() {
    final first = _firstNewId;
    if (first == null) return _scrollToEnd(animate: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _keys[first]?.currentContext;
      if (target != null) {
        unawaited(Scrollable.ensureVisible(target, alignment: .3));
      }
    });
  }

  /// Reloads the latest page, so new messages, reactions, pins and poll
  /// votes from others show up.
  Future<void> _refresh() async {
    if (_loading) return;
    try {
      final messages = await widget.repository.messages(_convo.id);
      if (!mounted) return;
      final last = _messages.isEmpty ? 0 : _messages.last.id;
      final fresh = messages.where((m) => m.id > last).length;
      setState(() {
        _messages
          ..clear()
          ..addAll(messages);
        if (_away) _waiting += fresh;
      });
      // Whoever is reading older messages stays there.
      if (fresh > 0 && !_away) _scrollToEnd();
    } on Exception {
      // Try again on the next tick.
    }
    unawaited(_refreshConversation());
  }

  Future<void> _refreshConversation() async {
    try {
      final convo = await widget.repository.conversation(_convo.id);
      if (mounted) setState(() => _convo = convo);
    } on Exception {
      // Keep what we have.
    }
  }

  void _toast(String text, {ToastKind kind = ToastKind.done, IconData? icon}) {
    ScaffoldMessenger.of(context).toast(text, kind: kind, icon: icon);
  }

  void _toastFailed(String text) => _toast(text, kind: ToastKind.failed);

  void _put(ChatMessage message) {
    setState(() {
      final i = _messages.indexWhere((m) => m.id == message.id);
      if (i >= 0) {
        _messages[i] = message;
      } else {
        _messages.add(message);
      }
    });
    widget.onChanged?.call();
  }

  Future<void> _send() async {
    final text = _composer.text.trim();
    if (text.isEmpty || _sending) return;
    if (_editing != null) return _saveEdit(text);
    final failed = context.l10n.chatSendFailed;
    final notified = context.l10n.chatNotified;
    setState(() => _sending = true);
    try {
      final message =
          await widget.repository.send(_convo.id, text, replyTo: _replyTo?.id);
      if (!mounted) return;
      _put(message);
      setState(() {
        _composer.clear();
        _replyTo = null;
        _mentionQuery = null;
        _firstNewId = null;
      });
      _scrollToEnd();
      final tagged = mentionedNames(text, _convo.others(_me));
      if (tagged.isNotEmpty) {
        _toast(notified(tagged.join(', ')),
            kind: ToastKind.info, icon: BootstrapIcons.at);
      }
    } on Exception {
      _toastFailed(failed);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _saveEdit(String text) async {
    final editing = _editing!;
    final failed = context.l10n.chatActionFailed;
    setState(() => _sending = true);
    try {
      final updated = await widget.repository.editMessage(editing.id, text);
      if (!mounted) return;
      _put(updated);
      _endEdit();
    } on Exception {
      _toastFailed(failed);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _startEdit(ChatMessage message) {
    setState(() {
      _editing = message;
      _replyTo = null;
      _composer.text = message.body;
      _composer.selection =
          TextSelection.collapsed(offset: _composer.text.length);
    });
    _focus.requestFocus();
  }

  void _cancelEdit() => _endEdit();

  /// Brings back what was being written before the change.
  void _endEdit() => setState(() {
        _composer.text = ChatDrafts.instance.of(_convo.id) ?? '';
        _editing = null;
      });

  Future<void> _deleteMessage(ChatMessage message) async {
    final l10n = context.l10n;
    final ok = await confirmAction(
      context,
      title: l10n.chatDeleteMessageTitle,
      body: l10n.chatDeleteMessageBody,
      confirmLabel: l10n.chatDeleteMessage,
    );
    if (!ok || !mounted) return;
    try {
      _put(await widget.repository.deleteMessage(message.id));
      if (_editing?.id == message.id) _cancelEdit();
    } on Exception {
      _toastFailed(l10n.chatActionFailed);
    }
  }

  Future<void> _report({ChatMessage? message}) async {
    final l10n = context.l10n;
    final reason = await showReportSheet(
      context,
      title: message == null ? null : l10n.chatReportMessage,
    );
    if (reason == null || !mounted) return;
    try {
      await widget.repository
          .report(_convo.id, reason: reason, messageId: message?.id);
      _toast(l10n.chatReportSent);
    } on Exception {
      _toastFailed(l10n.chatActionFailed);
    }
  }

  Future<void> _sendPost(OutgoingPost post) async {
    final failed = context.l10n.chatSendFailed;
    try {
      final message = await widget.repository.sendPost(_convo.id, post);
      if (!mounted) return;
      _put(message);
      setState(() {
        _replyTo = null;
        _panel = null;
      });
      _scrollToEnd();
    } on Exception {
      _toastFailed(failed);
    }
  }

  Future<void> _react(ChatMessage message, String emoji) async {
    try {
      _put(await widget.repository.react(message.id, emoji));
    } on Exception {
      if (mounted) _toastFailed(context.l10n.chatActionFailed);
    }
  }

  Future<void> _togglePin(ChatMessage message) async {
    final l10n = context.l10n;
    try {
      final updated = await widget.repository.togglePin(message.id);
      _put(updated);
      _toast(
        updated.pinned ? l10n.chatMessagePinned : l10n.chatMessageUnpinned,
        kind: updated.pinned ? ToastKind.done : ToastKind.removed,
        icon: BootstrapIcons.pin_angle_fill,
      );
      unawaited(_refresh());
    } on Exception {
      _toastFailed(l10n.chatActionFailed);
    }
  }

  Future<void> _votePoll(ChatMessage message, int option) async {
    try {
      _put(await widget.repository.votePoll(message.id, option));
    } on Exception {
      if (mounted) _toastFailed(context.l10n.chatActionFailed);
    }
  }

  Future<void> _hold(ChatMessage message) async {
    final box =
        _keyFor(message.id).currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    final mine = message.sender.id == _me;
    final other = mine ? null : message.sender.username;
    final limited = message.allowedReactions.isNotEmpty;
    final live = !message.deleted;
    final canWrite = _convo.block == ChatBlock.none;
    final result = await showHoldMenu(
      context,
      rect: rect,
      lifted: SizedBox(
        width: rect.width,
        child: _tile(message, grouped: false),
      ),
      reactions: limited ? message.allowedReactions : defaultReactions,
      allowMore: !limited,
      canPin: _isOwner && live,
      pinned: message.pinned,
      otherName: other,
      canReply: live && canWrite,
      canReact: live,
      canCopy: live && message.body.isNotEmpty,
      canEdit: live && mine && message.kind == MessageKind.text && canWrite,
      canDelete: live && (mine || _isOwner),
      canReport: live && !mine,
      at: WindowSizeClass.of(context).hasSideNav ? LastClick.position : null,
    );
    if (!mounted || result == null) return;
    switch (result) {
      case HoldReact(:final emoji):
        await _react(message, emoji);
      case HoldMoreReactions():
        FocusScope.of(context).unfocus();
        setState(() => _panel = _ReactionPanel(message.id));
      case HoldReply():
        setState(() => _replyTo = message);
        _focus.requestFocus();
      case HoldPin():
        await _togglePin(message);
      case HoldMention():
        _insertMention(message.sender.username, replaceQuery: false);
      case HoldProfile():
        openMemberProfile(context, message.sender);
      case HoldCopy():
        await Clipboard.setData(ClipboardData(text: message.body));
        if (mounted) _toast(context.l10n.chatCopied, icon: BootstrapIcons.copy);
      case HoldEdit():
        _startEdit(message);
      case HoldDelete():
        await _deleteMessage(message);
      case HoldReport():
        await _report(message: message);
    }
  }

  void _jumpTo(int id) {
    final target = _keys[id]?.currentContext;
    if (target == null) return;
    unawaited(Scrollable.ensureVisible(target,
        alignment: .2, duration: const Duration(milliseconds: 250)));
    setState(() => _flashId = id);
    _flash?.cancel();
    _flash = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _flashId = null);
    });
  }

  void _jumpToPinned() {
    final pinned = _messages.where((m) => m.pinned).toList();
    if (pinned.isEmpty) return;
    _pinIndex %= pinned.length;
    // Newest first, then older ones on each tap.
    _jumpTo(pinned[pinned.length - 1 - _pinIndex].id);
    _pinIndex++;
  }

  void _watchMention() {
    final text = _composer.text;
    final cursor = _composer.selection.baseOffset;
    final before =
        cursor < 0 || cursor > text.length ? text : text.substring(0, cursor);
    final match = RegExp(r'(?:^|\s)@([\w.]*)$').firstMatch(before);
    final query = match?.group(1);
    if (query != _mentionQuery) setState(() => _mentionQuery = query);
  }

  void _insertMention(String username, {bool replaceQuery = true}) {
    var text = _composer.text;
    if (replaceQuery && _mentionQuery != null) {
      text = text.replaceFirst(RegExp(r'@[\w.]*$'), '@$username ');
    } else {
      final gap = text.isEmpty || text.endsWith(' ') ? '' : ' ';
      text = '$text$gap@$username ';
    }
    _composer.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() => _mentionQuery = null);
    _focus.requestFocus();
  }

  Future<void> _attach() async {
    final l10n = context.l10n;
    final choice = await showAttachSheet(context);
    if (!mounted || choice == null) return;
    OutgoingPost? post;
    switch (choice) {
      case AttachChoice.photo:
      case AttachChoice.video:
        final kind = choice == AttachChoice.photo
            ? MessageKind.photo
            : MessageKind.video;
        final file = await widget.pickMedia(kind);
        if (!mounted || file == null) return;
        if (await file.length() > maxChatFileBytes) {
          if (mounted) _toastFailed(l10n.chatFileTooBig);
          return;
        }
        final bytes =
            kind == MessageKind.photo ? await file.readAsBytes() : null;
        if (!mounted) return;
        post = await showPostSheet(context,
            kind: kind, file: file, previewBytes: bytes, replyTo: _replyTo?.id);
      case AttachChoice.movie:
        final movie =
            await showMovieSearch(context, search: widget.searchMovies);
        if (!mounted || movie == null) return;
        post = await showPostSheet(context,
            kind: MessageKind.movie, movie: movie, replyTo: _replyTo?.id);
      case AttachChoice.poll:
        post = await showPostSheet(context,
            kind: MessageKind.poll, replyTo: _replyTo?.id);
    }
    if (post != null && mounted) await _sendPost(post);
  }

  void _togglePanel() {
    if (_panel is _ComposerPanel) {
      setState(() => _panel = null);
      _focus.requestFocus();
    } else {
      FocusScope.of(context).unfocus();
      setState(() => _panel = const _ComposerPanel());
    }
  }

  Future<void> _picked(PanelPick pick) async {
    final panel = _panel;
    if (panel is _ReactionPanel) {
      setState(() => _panel = null);
      final message = _messages.where((m) => m.id == panel.messageId);
      if (pick is PickedEmoji && message.isNotEmpty) {
        await _react(message.first, pick.emoji);
      }
      return;
    }
    switch (pick) {
      case PickedEmoji(:final emoji):
        final text = _composer.text;
        final at = _composer.selection;
        final start = at.isValid ? at.start : text.length;
        final end = at.isValid ? at.end : text.length;
        _composer.value = TextEditingValue(
          text: text.replaceRange(start, end, emoji),
          selection: TextSelection.collapsed(offset: start + emoji.length),
        );
      case PickedGif(:final name):
        await _sendPost(OutgoingPost(
            kind: MessageKind.gif, gif: name, replyTo: _replyTo?.id));
      case PickedSticker(:final emoji):
        await _sendPost(OutgoingPost(
            kind: MessageKind.sticker, sticker: emoji, replyTo: _replyTo?.id));
    }
  }

  Future<void> _openAttachment(ChatMessage message) async {
    final url = message.attachmentUrl;
    if (url == null || !url.startsWith('http')) return;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Future<void> _openMember(String username) async {
    final member = _convo.members.where((m) => m.username == username);
    if (member.isEmpty) return;
    await _manage(member.first);
  }

  Future<void> _manage(ChatUser member) async {
    final updated = await manageMember(
      context,
      conversation: _convo,
      member: member,
      meId: _me,
      repository: widget.repository,
    );
    if (updated != null && mounted) {
      setState(() => _convo = updated);
      unawaited(_refresh());
    }
  }

  Future<void> _openInfo() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => GroupInfoScreen(
          conversation: _convo,
          meId: _me,
          repository: widget.repository,
          onChanged: (convo) {
            if (mounted) setState(() => _convo = convo);
          },
        ),
      ),
    );
    if (mounted) unawaited(_refresh());
  }

  Future<void> _menu(String action) async {
    switch (action) {
      case 'report':
        await _report();
      case 'leave':
        await _leave();
      case 'info':
        await _openInfo();
      case 'add':
        await _addMembers();
      case 'profile':
        final friend = directFriend(_convo, _me);
        if (friend != null) openMemberProfile(context, friend);
      default:
        final option = ChatOption.values.where((o) => o.name == action);
        if (option.isNotEmpty) await _option(option.first);
    }
  }

  /// Mute, clear history, block or delete, from the chat's menu.
  Future<void> _option(ChatOption option) async {
    final navigator = Navigator.of(context);
    final result = await runChatOption(
      context,
      option: option,
      conversation: _convo,
      meId: _me,
      repository: widget.repository,
    );
    if (!mounted || result == null) return;
    switch (result) {
      case ChatUpdated(conversation: final updated):
        setState(() {
          _convo = updated;
          if (option == ChatOption.clear) _messages.clear();
          if (updated.block != ChatBlock.none) {
            _editing = null;
            _replyTo = null;
            _composer.clear();
          }
        });
      case ChatRemoved():
        widget.onLeft?.call();
        if (!widget.embedded && navigator.canPop()) navigator.pop();
    }
  }

  Future<void> _addMembers() async {
    final load = widget.loadFriends;
    if (load == null) return;
    final l10n = context.l10n;
    final List<ChatUser> friends;
    try {
      friends = await load();
    } on Exception {
      if (mounted) _toastFailed(l10n.chatActionFailed);
      return;
    }
    if (!mounted) return;
    final here = {for (final m in _convo.members) m.id};
    final ids = await pickMembersToAdd(
      context,
      groupName: _convo.title,
      candidates: friends.where((f) => !here.contains(f.id)).toList(),
    );
    if (ids == null || ids.isEmpty || !mounted) return;
    try {
      final updated = await widget.repository.addMembers(_convo.id, ids);
      if (!mounted) return;
      setState(() => _convo = updated);
      _toast(l10n.chatMembersAdded);
      unawaited(_refresh());
    } on Exception {
      _toastFailed(l10n.chatActionFailed);
    }
  }

  Future<void> _leave() async {
    final l10n = context.l10n;
    final name = _convo.title;
    final others = _convo.others(_me);
    if (_isOwner && _convo.vote != null) {
      _toast(l10n.voteRunning, kind: ToastKind.info);
      return;
    }
    if (!_isOwner || others.isEmpty) {
      final ok = await confirmTyped(
        context,
        title: l10n.leaveSimpleTitle(name),
        body: l10n.leaveSimpleBody,
        groupName: name,
        confirmLabel: l10n.chatLeaveGroup,
      );
      if (ok) await _run(() => widget.repository.leave(_convo.id), left: true);
      return;
    }
    final path = await showCreatorLeaveSheet(context);
    if (!mounted || path == null) return;
    if (path == LeavePath.pass) {
      final next = await showPickOwnerSheet(context, members: others);
      if (!mounted || next == null) return;
      final ok = await confirmTyped(
        context,
        title: l10n.leavePassConfirmTitle(next.username),
        body: l10n.leavePassConfirmBody(next.username),
        groupName: name,
        confirmLabel: l10n.leavePassConfirm,
      );
      if (ok) {
        await _run(() => widget.repository.leave(_convo.id, passTo: next.id),
            left: true);
      }
      return;
    }
    final ok = await confirmTyped(
      context,
      title: l10n.leaveVoteConfirmTitle,
      body: l10n.leaveVoteConfirmBody,
      groupName: name,
      confirmLabel: l10n.leaveVoteConfirm,
      danger: false,
    );
    if (ok) {
      await _run(() async {
        final convo = await widget.repository.startVote(_convo.id);
        if (mounted) setState(() => _convo = convo);
      });
      unawaited(_refresh());
    }
  }

  /// Runs a group action; when it made me leave, closes the chat.
  Future<void> _run(Future<void> Function() action, {bool left = false}) async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    try {
      await action();
      if (!left || !mounted) return;
      widget.onLeft?.call();
      if (!widget.embedded && navigator.canPop()) navigator.pop();
    } on Exception {
      if (mounted) _toastFailed(l10n.chatActionFailed);
    }
  }

  Future<void> _ballot(String choice) async {
    await _run(() async {
      final convo = await widget.repository.castBallot(_convo.id, choice);
      if (mounted) setState(() => _convo = convo);
    });
  }

  Future<void> _cancelVote() async {
    await _run(() async {
      final convo = await widget.repository.cancelVote(_convo.id);
      if (mounted) setState(() => _convo = convo);
    });
    unawaited(_refresh());
  }

  void _scrollToEnd({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final end = _scroll.position.maxScrollExtent;
      if (animate) {
        _scroll.animateTo(end,
            duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
      } else {
        _scroll.jumpTo(end);
      }
    });
  }

  Widget _tile(ChatMessage m, {required bool grouped, bool endsRun = true}) =>
      MessageTile(
        message: m,
        meId: _me,
        members: _convo.members,
        grouped: grouped,
        endsRun: endsRun,
        direct: _convo.isDirect,
        seen: _convo.isDirect && m.sender.id == _me
            ? _convo.seenAt != null && !m.createdAt.isAfter(_convo.seenAt!)
            : null,
        highlighted: _flashId == m.id,
        onHold: () => _hold(m),
        onReaction: (emoji) => _react(m, emoji),
        onOpenReply: _jumpTo,
        onMention: _openMember,
        onVote: (option) => _votePoll(m, option),
        onOpenAttachment: _openAttachment,
      );

  /// Same sender as the message before, within five minutes, not a reply.
  bool _grouped(int index) {
    if (index == 0) return false;
    final m = _messages[index];
    final prev = _messages[index - 1];
    return !m.isSystem &&
        !prev.isSystem &&
        m.replyTo == null &&
        prev.sender.id == m.sender.id &&
        m.id != _firstNewId &&
        _sameDay(prev.createdAt, m.createdAt) &&
        m.createdAt.difference(prev.createdAt).inMinutes < 5;
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      DateUtils.isSameDay(a.toLocal(), b.toLocal());

  /// "Today", "Yesterday" or the date, above the first message of a day.
  String? _dayBefore(int index) {
    final time = _messages[index].createdAt;
    if (index > 0 && _sameDay(_messages[index - 1].createdAt, time)) {
      return null;
    }
    final l10n = context.l10n;
    final now = DateTime.now();
    final day = time.toLocal();
    if (_sameDay(now, day)) return l10n.activityToday;
    if (_sameDay(DateTime(now.year, now.month, now.day - 1, 12), day)) {
      return l10n.notificationsTimeYesterday;
    }
    final locale = Localizations.localeOf(context).toLanguageTag();
    return day.year == now.year
        ? DateFormat.MMMMd(locale).format(day)
        : DateFormat.yMMMMd(locale).format(day);
  }

  /// The messages with the words of the search, newest first.
  List<ChatMessage> get _hits {
    final words = _find?.trim().toLowerCase() ?? '';
    if (words.isEmpty) return const [];
    return [
      for (final m in _messages.reversed)
        if (!m.deleted &&
            !m.isSystem &&
            messageSnippet(context.l10n, m).toLowerCase().contains(words))
          m,
    ];
  }

  void _onFind(String words) {
    setState(() {
      _find = words;
      _findIndex = 0;
    });
    _showHit();
  }

  /// [step] 1 goes to an older hit, -1 to a newer one.
  void _moveHit(int step) {
    final count = _hits.length;
    if (count == 0) return;
    setState(() => _findIndex = (_findIndex + step) % count);
    _showHit();
  }

  void _showHit() {
    final hits = _hits;
    if (hits.isNotEmpty) _jumpTo(hits[_findIndex].id);
  }

  void _closeFind() => setState(() {
        _find = null;
        _finder.clear();
      });

  Widget? _voteCard() {
    final vote = _convo.vote;
    if (vote == null) return null;
    final starter = _convo.members.where((m) => m.id == vote.startedById);
    final starterName = vote.startedById == _me
        ? context.l10n.groupInfoYou
        : starter.isEmpty
            ? ''
            : starter.first.username;
    if (vote.stage == GroupVoteStage.keep) {
      return KeepVoteCard(
        vote: vote,
        starterName: starterName,
        mine: vote.startedById == _me,
        onVote: _ballot,
        onCancel: _cancelVote,
      );
    }
    return OwnerVoteCard(
      vote: vote,
      candidates:
          _convo.members.where((m) => m.id != vote.startedById).toList(),
      meId: _me,
      onVote: _ballot,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final convo = _convo;
    final subtitle = switch (convo.kind) {
      ConversationKind.direct => null,
      ConversationKind.group => l10n.inboxMembers(convo.members.length),
    };

    final row = Row(
      children: [
        ConversationAvatar(
            conversation: convo,
            meId: _me,
            size: isGlassPhone(context) ? 32 : 36),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                key: const Key('chat-pane-title'),
                convo.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: LuxeColors.text,
                  fontSize: isGlassPhone(context) ? 16 : 17,
                  // Two lines fit the lower header, in large text too.
                  height: isGlassPhone(context) ? 1.2 : null,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: LuxeColors.muted,
                    fontSize: 12,
                    height: isGlassPhone(context) ? 1.2 : null,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
    // Groups: the name opens the info page.
    final Widget titleRow = convo.isDirect
        ? row
        : Semantics(
            button: true,
            label: l10n.chatOpenInfo,
            child: InkWell(
              key: const Key('chat-open-info'),
              borderRadius: BorderRadius.circular(12),
              onTap: _openInfo,
              child: row,
            ),
          );
    final friend = directFriend(convo, _me);
    final Widget menu = PopupMenuButton<String>(
      key: const Key('chat-menu'),
      tooltip: l10n.chatMenu,
      icon: Icon(platformIcon(context, BootstrapIcons.three_dots_vertical),
          size: 22, color: LuxeColors.text),
      color: isGlassLook(context) ? HomeLook.raised : LuxeColors.bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isGlassLook(context) ? 22 : 20),
        side: BorderSide(color: LuxeColors.hair),
      ),
      onSelected: _menu,
      itemBuilder: (context) => [
        if (friend != null)
          _menuItem('profile', BootstrapIcons.person, l10n.chatViewProfileMenu),
        if (!convo.isDirect) ...[
          _menuItem('info', BootstrapIcons.info_circle, l10n.chatOpenInfo),
          if (_isOwner && widget.loadFriends != null)
            _menuItem('add', BootstrapIcons.person_plus, l10n.chatAddMembers),
        ],
        _menuItem(
          ChatOption.mute.name,
          convo.muted ? BootstrapIcons.bell : BootstrapIcons.bell_slash,
          convo.muted ? l10n.chatUnmute : l10n.chatMute,
        ),
        _menuItem(ChatOption.clear.name, BootstrapIcons.eraser,
            l10n.chatClearHistory),
        _menuItem('report', BootstrapIcons.flag, l10n.chatReport),
        if (friend != null) ...[
          _menuItem(
            ChatOption.block.name,
            BootstrapIcons.slash_circle,
            convo.block == ChatBlock.byMe
                ? l10n.chatUnblock(friend.username)
                : l10n.chatBlock(friend.username),
            danger: convo.block != ChatBlock.byMe,
          ),
          _menuItem(
              ChatOption.delete.name, BootstrapIcons.trash, l10n.chatDeleteChat,
              danger: true),
        ] else
          _menuItem(
              'leave', BootstrapIcons.box_arrow_right, l10n.chatLeaveGroup,
              danger: true),
      ],
    );

    if (!_loading) {
      _newestAtOpen ??= _messages.isEmpty ? 0 : _messages.last.id;
    }
    final pinned = _messages.where((m) => m.pinned && !m.deleted).toList();
    final voteCard = _voteCard();
    // The bars at the top float over the messages.
    final top = _headerHeight + (pinned.isEmpty ? 0 : 52);
    final list = _loading
        ? const ShimmerLoading(LoadingShape.chat)
        : _messages.isEmpty && voteCard == null
            ? Center(child: ChatChip(l10n.chatStart))
            : NotificationListener<ScrollMetricsNotification>(
                onNotification: _stayAtEnd,
                child: SingleChildScrollView(
                  key: const Key('chat-message-list'),
                  controller: _scroll,
                  // Goes on under the message field, over the paper.
                  clipBehavior: Clip.none,
                  padding: EdgeInsets.fromLTRB(10, top + 4, 10, 10),
                  // Theirs along one edge of the chat, yours along the other.
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < _messages.length; i++) ...[
                        if (_dayBefore(i) case final day?) ChatChip(day),
                        if (_messages[i].id == _firstNewId)
                          ChatChip(
                            l10n.chatNewMessages,
                            key: const Key('chat-new-line'),
                          ),
                        KeyedSubtree(
                          key: _keyFor(_messages[i].id),
                          child: IosAppear(
                            play: _messages[i].id > (_newestAtOpen ?? 0),
                            rise: 24,
                            child: _messages[i].isSystem
                                ? SystemLine(message: _messages[i], meId: _me)
                                : _tile(
                                    _messages[i],
                                    grouped: _grouped(i),
                                    endsRun: i == _messages.length - 1 ||
                                        !_grouped(i + 1),
                                  ),
                          ),
                        ),
                      ],
                      if (voteCard != null) voteCard,
                    ],
                  ),
                ),
              );

    final wide = WindowSizeClass.of(context).hasSideNav;
    final panel = _panel == null || convo.block != ChatBlock.none
        ? null
        : EmojiPanel(
            key: ValueKey(_panel is _ReactionPanel),
            emojiOnly: _panel is _ReactionPanel,
            onPick: _picked,
            onClose: () => setState(() => _panel = null),
          );

    final body = ClipRect(
      child: Column(
        children: [
          Expanded(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () {
                      if (_panel != null) setState(() => _panel = null);
                    },
                    child: list,
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _header(titleRow, menu),
                      if (pinned.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child:
                              PinnedBar(pinned: pinned, onTap: _jumpToPinned),
                        ),
                    ],
                  ),
                ),
                if (_away)
                  PositionedDirectional(
                    end: 14,
                    bottom: 8,
                    child: _DownButton(
                      count: _waiting,
                      onTap: () => _scrollToEnd(),
                    ),
                  ),
                // On wide windows it opens over the chat, by its button.
                if (wide && panel != null)
                  PositionedDirectional(
                    end: 12,
                    bottom: 4,
                    width: 360,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(color: Color(0x40000000), blurRadius: 24),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: panel,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          ToastFloor(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (convo.block != ChatBlock.none)
                  _BlockedBanner(
                    text: convo.block == ChatBlock.byMe
                        ? l10n.chatYouBlocked(friend?.username ?? '')
                        : l10n.chatBlockedYou,
                    actionLabel: convo.block == ChatBlock.byMe
                        ? l10n.chatUnblockShort
                        : null,
                    onAction: () => _option(ChatOption.block),
                  )
                else
                  _Composer(
                    controller: _composer,
                    focus: _focus,
                    sending: _sending,
                    editing: _editing,
                    onCancelEdit: _cancelEdit,
                    replyTo: _replyTo,
                    mentionQuery: _mentionQuery,
                    members: convo.others(_me),
                    onCancelReply: () => setState(() => _replyTo = null),
                    onMention: _insertMention,
                    onSend: _send,
                    onAttach: _attach,
                    onEmoji: _togglePanel,
                  ),
                if (!wide && panel != null) panel,
              ],
            ),
          ),
        ],
      ),
    );

    if (widget.embedded) return ChatPaper(child: body);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: ChatLook.paperBottom,
        body: ChatPaper(child: SafeArea(bottom: false, child: body)),
      ),
    );
  }

  static const _headerHeight = 72.0;

  /// Who it is, search and the menu, floating over the messages. Searching
  /// takes the whole bar.
  Widget _header(Widget titleRow, Widget menu) {
    final l10n = context.l10n;
    Widget button(String key, String label, IconData icon, VoidCallback? tap) =>
        IconButton(
          key: Key(key),
          tooltip: label,
          iconSize: isGlassPhone(context) ? 19 : 18,
          onPressed: tap,
          icon: Icon(platformIcon(context, icon)),
          color: LuxeColors.text,
        );
    final hits = _find == null ? const <ChatMessage>[] : _hits;
    final bar = isGlassPhone(context) ? 46.0 : 52.0;
    return SizedBox(
      key: const Key('chat-pane-header'),
      height: _headerHeight,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          children: [
            if (!widget.embedded) ...[
              ChatBar(
                child: SizedBox.square(
                  dimension: bar,
                  child: IconButton(
                    key: const Key('chat-back'),
                    tooltip: l10n.overviewBack,
                    icon: Icon(AppIcons.backFor(context),
                        size: isGlassPhone(context) ? 19 : 22),
                    color: LuxeColors.text,
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            if (_find == null) ...[
              Expanded(
                child: ChatBar(
                  child: SizedBox(
                    height: bar,
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                          start: 8, end: isGlassPhone(context) ? 14 : 0),
                      // Two lines have to fit the bar's height.
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.15,
                        child: titleRow,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ChatBar(
                child: SizedBox(
                  height: bar,
                  child: Row(
                    children: [
                      button('chat-find', l10n.chatSearchHere,
                          BootstrapIcons.search, () => _onFind('')),
                      menu,
                    ],
                  ),
                ),
              ),
            ] else
              Expanded(
                child: ChatBar(
                  child: SizedBox(
                    height: 52,
                    child: Row(
                      children: [
                        const SizedBox(width: 18),
                        Expanded(
                          child: CallbackShortcuts(
                            bindings: {
                              const SingleActivator(LogicalKeyboardKey.escape):
                                  _closeFind,
                            },
                            child: TextField(
                              key: const Key('chat-find-field'),
                              controller: _finder,
                              autofocus: true,
                              onChanged: _onFind,
                              onSubmitted: (_) => _moveHit(1),
                              textInputAction: TextInputAction.search,
                              style: HomeLook.text(17, color: LuxeColors.text),
                              decoration: InputDecoration(
                                hintText: l10n.chatSearchHere,
                                hintMaxLines: 1,
                                hintStyle:
                                    HomeLook.text(17, color: LuxeColors.muted),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                                isDense: true,
                              ),
                            ),
                          ),
                        ),
                        if (_find!.trim().isNotEmpty)
                          Text(
                            hits.isEmpty
                                ? '0'
                                : '${_findIndex % hits.length + 1}/${hits.length}',
                            key: const Key('chat-find-count'),
                            style: HomeLook.text(15, color: LuxeColors.muted),
                          ),
                        button(
                            'chat-find-older',
                            l10n.chatSearchNext,
                            BootstrapIcons.chevron_up,
                            hits.isEmpty ? null : () => _moveHit(1)),
                        button(
                            'chat-find-newer',
                            l10n.chatSearchPrevious,
                            BootstrapIcons.chevron_down,
                            hits.isEmpty ? null : () => _moveHit(-1)),
                        button('chat-find-close', l10n.inboxCloseSearch,
                            BootstrapIcons.x_lg, _closeFind),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _menuItem(String value, IconData icon, String label,
          {bool danger = false}) =>
      PopupMenuItem<String>(
        key: Key('chat-menu-$value'),
        value: value,
        child: Row(
          children: [
            Icon(platformIcon(context, icon),
                size: isGlassLook(context) ? 18 : 16,
                color: danger ? ChatLook.danger : LuxeColors.text),
            const SizedBox(width: 12),
            Text(label,
                style: TextStyle(
                    fontSize: isGlassLook(context) ? 16 : null,
                    color: danger ? ChatLook.danger : LuxeColors.text)),
          ],
        ),
      );
}

/// The message bar: +, the text field, the smiley and send, with the reply
/// being written and member suggestions while typing "@".
class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.focus,
    required this.sending,
    required this.editing,
    required this.onCancelEdit,
    required this.replyTo,
    required this.mentionQuery,
    required this.members,
    required this.onCancelReply,
    required this.onMention,
    required this.onSend,
    required this.onAttach,
    required this.onEmoji,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final bool sending;
  final ChatMessage? editing;
  final VoidCallback onCancelEdit;
  final ChatMessage? replyTo;
  final String? mentionQuery;
  final List<ChatUser> members;
  final VoidCallback onCancelReply;
  final void Function(String username) onMention;
  final VoidCallback onSend;
  final VoidCallback onAttach;
  final VoidCallback onEmoji;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = mentionQuery?.toLowerCase();
    final matches = query == null
        ? const <ChatUser>[]
        : members
            .where((m) => m.username.toLowerCase().contains(query))
            .take(5)
            .toList();
    final reply = replyTo;
    final editing = this.editing;
    final ios = isGlassLook(context);
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (query != null)
            Container(
              key: const Key('mention-box'),
              margin: const EdgeInsets.fromLTRB(14, 0, 14, 6),
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(maxHeight: 170),
              decoration: BoxDecoration(
                color: LuxeColors.bg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: LuxeColors.hair),
              ),
              child: matches.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(l10n.chatNoMatch,
                          style: TextStyle(color: LuxeColors.muted)),
                    )
                  : ListView(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      children: [
                        for (final m in matches)
                          MemberRow(
                            key: Key('mention-${m.id}'),
                            user: m,
                            onTap: () => onMention(m.username),
                          ),
                      ],
                    ),
            ),
          if (editing != null)
            Container(
              key: const Key('edit-bar'),
              margin: const EdgeInsets.fromLTRB(68, 0, 68, 6),
              padding: const EdgeInsetsDirectional.fromSTEB(14, 2, 2, 2),
              decoration: BoxDecoration(
                color: ChatLook.bar,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: HomeLook.line),
              ),
              child: Row(
                children: [
                  Icon(platformIcon(context, BootstrapIcons.pencil),
                      size: 13, color: LuxeColors.muted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.chatEditing,
                      style: TextStyle(color: LuxeColors.muted, fontSize: 13),
                    ),
                  ),
                  IconButton(
                    key: const Key('edit-cancel'),
                    tooltip: l10n.chatCancelEdit,
                    iconSize: 14,
                    onPressed: onCancelEdit,
                    icon: Icon(platformIcon(context, BootstrapIcons.x_lg),
                        color: LuxeColors.text),
                  ),
                ],
              ),
            ),
          if (reply != null && editing == null)
            Container(
              key: const Key('reply-bar'),
              margin: const EdgeInsets.fromLTRB(68, 0, 68, 6),
              padding: const EdgeInsetsDirectional.fromSTEB(14, 2, 2, 2),
              decoration: BoxDecoration(
                color: ChatLook.bar,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: HomeLook.line),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(
                            text:
                                '${l10n.chatReplyingTo(reply.sender.username)} '),
                        TextSpan(
                          text: messageSnippet(l10n, reply),
                          style: const TextStyle(fontStyle: FontStyle.italic),
                        ),
                      ]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: LuxeColors.muted, fontSize: 13),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.chatCancelReply,
                    iconSize: 14,
                    onPressed: onCancelReply,
                    icon: Icon(platformIcon(context, BootstrapIcons.x_lg),
                        color: LuxeColors.text),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ChatBar(
                  child: SizedBox.square(
                    dimension: 48,
                    child: IconButton(
                      key: const Key('chat-attach'),
                      tooltip: l10n.chatAdd,
                      onPressed: editing == null ? onAttach : null,
                      iconSize: ios ? 21 : 19,
                      icon: Icon(
                          platformIcon(context, BootstrapIcons.paperclip),
                          color: LuxeColors.text),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChatBar(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const SizedBox(width: 18),
                        Expanded(
                          child: TextField(
                            key: const Key('chat-composer'),
                            controller: controller,
                            focusNode: focus,
                            minLines: 1,
                            maxLines: 5,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => onSend(),
                            style: HomeLook.text(17,
                                color: LuxeColors.text, height: 1.35),
                            decoration: InputDecoration(
                              hintText: l10n.chatHint,
                              hintMaxLines: 1,
                              hintStyle: HomeLook.text(17,
                                  color: LuxeColors.muted, height: 1.35),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              isDense: true,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 13),
                            ),
                          ),
                        ),
                        SizedBox.square(
                          dimension: 48,
                          child: IconButton(
                            key: const Key('chat-emoji'),
                            tooltip: l10n.chatEmojiButton,
                            onPressed: onEmoji,
                            iconSize: ios ? 21 : 20,
                            icon: Icon(
                                platformIcon(
                                    context, BootstrapIcons.emoji_smile),
                                color: LuxeColors.muted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Green once there is something to send.
                ValueListenableBuilder(
                  valueListenable: controller,
                  builder: (context, value, _) {
                    final ready = value.text.trim().isNotEmpty;
                    return Material(
                      color: ready ? HomeLook.accent : ChatLook.bar,
                      shape: CircleBorder(
                        side: ready
                            ? BorderSide.none
                            : BorderSide(color: HomeLook.line),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: SizedBox.square(
                        dimension: 48,
                        child: IconButton(
                          key: const Key('chat-send'),
                          tooltip: l10n.chatSend,
                          onPressed: sending ? null : onSend,
                          iconSize: ios ? 20 : 19,
                          icon: Icon(
                            platformIcon(
                                context,
                                editing == null
                                    ? BootstrapIcons.send_fill
                                    : BootstrapIcons.check_lg),
                            color: ready ? HomeLook.onAccent : LuxeColors.muted,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown instead of the composer while either side has blocked the other.
class _BlockedBanner extends StatelessWidget {
  const _BlockedBanner({
    required this.text,
    required this.onAction,
    this.actionLabel,
  });

  final String text;
  final String? actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Container(
          key: const Key('chat-blocked-banner'),
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 6, 6),
          constraints: const BoxConstraints(minHeight: 52),
          decoration: BoxDecoration(
            color: ChatLook.bar,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: HomeLook.line),
          ),
          child: Row(
            children: [
              Icon(platformIcon(context, BootstrapIcons.slash_circle),
                  size: 16, color: LuxeColors.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(text, style: TextStyle(color: LuxeColors.muted)),
              ),
              if (actionLabel case final label?)
                TextButton(
                  key: const Key('chat-unblock'),
                  onPressed: onAction,
                  child: Text(label, style: TextStyle(color: LuxeColors.text)),
                ),
            ],
          ),
        ),
      );
}

/// Back to the newest message, with how many arrived meanwhile.
class _DownButton extends StatelessWidget {
  const _DownButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        backgroundColor: HomeLook.accent,
        textColor: HomeLook.onAccent,
        child: ChatBar(
          child: SizedBox.square(
            dimension: 44,
            child: IconButton(
              key: const Key('chat-down'),
              tooltip: context.l10n.chatToNewest,
              iconSize: 18,
              onPressed: onTap,
              icon: Icon(platformIcon(context, BootstrapIcons.chevron_down),
                  color: LuxeColors.text),
            ),
          ),
        ),
      );
}
