import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/show_spoilers.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/theme/ios_icons.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../../core/widgets/own_words.dart';
import '../../../film_reviews/presentation/widgets/comment_thread.dart'
    show CommentComposer;
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../bloc/notifications_cubit.dart';
import '../../data/social_models.dart';
import 'notice_copy.dart';
import 'notice_extras.dart' show NoticeProblem;
import 'notice_face.dart';

/// Answers a comment without leaving the cards: what they said, and a field
/// under it. True once it is sent.
Future<bool> showNoticeReply(
  BuildContext context,
  NotificationItem item, {
  required Future<NoticeOutcome> Function(String text) onSend,
}) async =>
    await showAppSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: HomeLook.sheet,
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (_) => NoticeReplySheet(item: item, onSend: onSend),
    ) ??
    false;

class NoticeReplySheet extends StatefulWidget {
  const NoticeReplySheet({super.key, required this.item, required this.onSend});

  final NotificationItem item;
  final Future<NoticeOutcome> Function(String text) onSend;

  @override
  State<NoticeReplySheet> createState() => _NoticeReplySheetState();
}

class _NoticeReplySheetState extends State<NoticeReplySheet> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  bool _sending = false;

  /// Words that give something away are shown when asked for.
  bool _uncovered = false;
  String? _problem;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty || _sending) return;
    final l10n = context.l10n;
    setState(() {
      _sending = true;
      _problem = null;
    });
    final outcome = await widget.onSend(text);
    if (!mounted) return;
    if (outcome == NoticeOutcome.done) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _sending = false;
      _problem = outcome == NoticeOutcome.gone && widget.item.take != null
          ? l10n.notificationTakeGone
          : l10n.reviewCommentFailed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final actor = widget.item.actor;
    final copy = noticeCopy(l10n, widget.item);
    final covered = copy.hidden && !_uncovered && !ShowSpoilers.current.value;
    return Padding(
      key: const ValueKey('notice-reply'),
      padding: EdgeInsets.fromLTRB(
        18,
        4,
        18,
        16 +
            MediaQuery.viewInsetsOf(context).bottom +
            (MediaQuery.viewInsetsOf(context).bottom == 0
                ? MediaQuery.viewPaddingOf(context).bottom
                : 0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (actor != null)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NoticeFace(
                    name: actor.username, url: actor.avatarUrl, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(actor.username,
                          style: HomeLook.text(15,
                              weight: FontWeight.w600, color: HomeLook.ink)),
                      if (covered)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: CalmPill(
                            key: const ValueKey('notice-reply-uncover'),
                            icon: platformIcon(
                                context, BootstrapIcons.eye_slash_fill),
                            text: l10n.spoilerAlert,
                            tone: CalmPillTone.soft,
                            height: 36,
                            onTap: () => setState(() => _uncovered = true),
                          ),
                        )
                      else if (copy.said.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            copy.said,
                            textDirection: directionOf(copy.said),
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                            style: HomeLook.text(16,
                                color: HomeLook.ink, height: 1.4),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          const SizedBox(height: 16),
          CommentComposer(
            controller: _text,
            focusNode: _focus,
            sending: _sending,
            onSend: () => unawaited(_send()),
            hintText: l10n.discussionWrite,
            sendButtonKey: const ValueKey('notice-reply-send'),
            disableEmptySend: true,
            sendEnabledColor: HomeLook.accent,
            sendIconColor: HomeLook.onAccent,
            fillColor: HomeLook.fill,
            problem: _problem,
          ),
          if (_problem case final problem? when !isGlassLook(context))
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
              child: NoticeProblem(problem),
            ),
        ],
      ),
    );
  }
}
