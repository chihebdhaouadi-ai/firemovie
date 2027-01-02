import 'dart:typed_data';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/ios_icons.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../../core/motion.dart';
import '../../../../core/auth/auth_gate.dart';
import '../../../../core/session.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/review_stance.dart';
import '../../domain/take.dart';
import '../../domain/topic_vote.dart';
import '../../../social/data/social_models.dart';
import 'comment_cards.dart';
import 'mention_suggestions.dart';
import 'reply_bar.dart';
import '../../../../core/widgets/avatar_frame.dart';
import '../../../home/views/widgets/take_summary_card.dart' show absoluteApiUrl;
import 'take_photo.dart';
import 'thread_lines.dart';
import 'take_heart.dart' show heartColor;
import 'translatable_text.dart';

/// Answers deeper than this are not set in further: words need the room.
const _maxIndentDepth = 3;

/// From the middle of a photo to the photos of its answers.
const _toAnswers = 16.0;

/// Over an answer.
const _replyGap = 10.0;

class CommentThread extends StatelessWidget {
  const CommentThread({
    super.key,
    required this.comments,
    required this.onReply,
    this.onEdit,
    this.onRewrite,
    this.onDelete,
    this.onVote,
    this.onOpenProfile,
    this.previewFirstReply = false,
    this.animateReplies = false,
    this.showReviewStance = false,
    this.onCards = true,
    this.onEditing,
    this.highlightId,
    this.highlightKey,
  });

  final List<TakeComment> comments;

  /// In the glass look the viewer's own comments are changed where they stand:
  /// saves their new words, and says what went wrong or null.
  final Future<String?> Function(TakeComment comment, String words)? onRewrite;

  /// Whether each conversation has a card of its own in the glass look, which
  /// those inside a panel do without.
  final bool onCards;

  /// A comment begins or ends being changed there.
  final ValueChanged<bool>? onEditing;

  /// A comment to flash (the one that tagged you), found by [highlightKey]
  /// so the page can scroll to it.
  final int? highlightId;
  final GlobalKey? highlightKey;
  final ValueChanged<TakeComment> onReply;

  /// Offers Edit on the viewer's own comments when set.
  final ValueChanged<TakeComment>? onEdit;

  /// Offers Delete on them when set.
  final ValueChanged<TakeComment>? onDelete;
  final ValueChanged<int>? onOpenProfile;
  final bool previewFirstReply;
  final bool animateReplies;

  /// Shows a heart on each comment when set.
  final void Function(TakeComment comment, TopicVote kind)? onVote;
  final bool showReviewStance;

  @override
  Widget build(BuildContext context) {
    if (isGlassLook(context)) {
      return CommentList(
        comments: comments,
        onReply: onReply,
        onRewrite: onRewrite,
        onDelete: onDelete,
        onVote: onVote == null
            ? null
            : (comment) => onVote!(comment, TopicVote.like),
        onOpenProfile: onOpenProfile,
        showStance: showReviewStance,
        onCards: onCards,
        onEditing: onEditing,
        highlightId: highlightId,
        highlightKey: highlightKey,
      );
    }
    final tree = _CommentTree(comments);
    final animate = animateReplies && motionEnabled(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < tree.roots.length; index++)
          _ReplyEntrance(
            key: ValueKey('comment-entrance-${tree.roots[index].id}'),
            index: index,
            animate: animate,
            child: _CommentNode(
              comment: tree.roots[index],
              tree: tree,
              depth: 0,
              onReply: onReply,
              onEdit: onEdit,
              onDelete: onDelete,
              onOpenProfile: onOpenProfile,
              previewFirstReply: previewFirstReply,
              onVote: onVote,
              showReviewStance: showReviewStance,
              highlightId: highlightId,
              highlightKey: highlightKey,
              animateReplies: animate,
            ),
          ),
      ],
    );
  }
}

class _ReplyEntrance extends StatefulWidget {
  const _ReplyEntrance({
    super.key,
    required this.index,
    required this.animate,
    required this.child,
  });

  final int index;
  final bool animate;
  final Widget child;

  @override
  State<_ReplyEntrance> createState() => _ReplyEntranceState();
}

class _ReplyEntranceState extends State<_ReplyEntrance>
    with TickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _createController();
  }

  @override
  void didUpdateWidget(covariant _ReplyEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate ||
        oldWidget.index != widget.index) {
      _controller.dispose();
      _createController();
    }
  }

  void _createController() {
    final delay = widget.index * 40;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 260 + delay),
      value: widget.animate ? 0 : 1,
    );
    if (widget.animate) _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.animate) return widget.child;
    final delay = widget.index * 40;
    final progress = _controller.drive(
      CurveTween(
        curve: Interval(
          delay / (260 + delay),
          1,
          curve: Curves.easeOutCubic,
        ),
      ),
    );
    return FadeTransition(
      opacity: progress,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, .04),
          end: Offset.zero,
        ).animate(progress),
        child: widget.child,
      ),
    );
  }
}

class _CommentTree {
  _CommentTree(List<TakeComment> comments) {
    final ids = {for (final comment in comments) comment.id};
    for (final comment in comments) {
      final parentId = comment.parentId;
      if (parentId != null && ids.contains(parentId)) {
        (_childrenOf[parentId] ??= []).add(comment);
      } else {
        roots.add(comment);
      }
    }
  }

  final roots = <TakeComment>[];
  final _childrenOf = <int, List<TakeComment>>{};

  List<TakeComment> childrenOf(int id) => _childrenOf[id] ?? const [];

  /// How many of the answers under it are the viewer's own.
  int ownBelow(int id) => childrenOf(id).fold(
      0, (sum, child) => sum + (child.isMine ? 1 : 0) + ownBelow(child.id));

  int descendantCount(int id) {
    var total = 0;
    for (final child in childrenOf(id)) {
      total += 1 + descendantCount(child.id);
    }
    return total;
  }
}

class _CommentNode extends StatefulWidget {
  const _CommentNode({
    required this.comment,
    required this.tree,
    required this.depth,
    required this.onReply,
    this.onEdit,
    this.onDelete,
    this.onOpenProfile,
    this.previewFirstReply = false,
    this.onVote,
    required this.showReviewStance,
    required this.animateReplies,
    this.highlightId,
    this.highlightKey,
    this.line,
    this.lineGoesOn = false,
  });

  /// The line from the photo this answers, from this node's start edge; null
  /// without one.
  final double? line;
  final bool lineGoesOn;
  final int? highlightId;
  final GlobalKey? highlightKey;
  final TakeComment comment;
  final _CommentTree tree;
  final int depth;
  final ValueChanged<TakeComment> onReply;
  final ValueChanged<TakeComment>? onEdit;
  final ValueChanged<TakeComment>? onDelete;
  final ValueChanged<int>? onOpenProfile;
  final bool previewFirstReply;
  final void Function(TakeComment comment, TopicVote kind)? onVote;
  final bool showReviewStance;
  final bool animateReplies;

  @override
  State<_CommentNode> createState() => _CommentNodeState();
}

class _CommentNodeState extends State<_CommentNode> {
  bool _collapsed = false;

  @override
  void initState() {
    super.initState();
    // Only first comments show; their answers when asked for, or when one of
    // them is what the page was opened for.
    _collapsed = widget.previewFirstReply ||
        (widget.depth == 0 && !_holds(widget.comment.id, widget.highlightId));
  }

  bool _holds(int id, int? wanted) =>
      wanted != null &&
      widget.tree
          .childrenOf(id)
          .any((child) => child.id == wanted || _holds(child.id, wanted));

  @override
  void didUpdateWidget(_CommentNode old) {
    super.didUpdateWidget(old);
    // An answer just sent shows where it landed.
    int own(_CommentNode node) => node.tree.ownBelow(node.comment.id);
    if (own(widget) > own(old)) _collapsed = false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final comment = widget.comment;
    final top = widget.depth == 0;
    final photo = top ? 40.0 : 32.0;
    final children = widget.tree.childrenOf(comment.id);
    final initial =
        comment.authorName.isEmpty ? '?' : comment.authorName[0].toUpperCase();
    final createdAt = comment.createdAt;

    final openProfile = widget.onOpenProfile == null
        ? null
        : () => widget.onOpenProfile!(comment.authorId);
    final header = Row(
      children: [
        // The commenter's photo, or their initial.
        InkWell(
          key: Key('comment-profile-avatar-${comment.id}'),
          onTap: openProfile,
          borderRadius: BorderRadius.circular(24),
          child: SizedBox.square(
            dimension: photo,
            child: Center(
              child: AvatarFrame(
                key: Key('comment-avatar-${comment.id}'),
                size: photo,
                avatarUrl: absoluteApiUrl(comment.authorAvatarUrl),
                initial: initial,
                backgroundColor: LuxeColors.surface2,
                ringWidth: 0,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: InkWell(
            key: Key('comment-profile-${comment.id}'),
            onTap: openProfile,
            borderRadius: BorderRadius.circular(4),
            child: Text(
              comment.authorName,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: LuxeColors.text,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        if (top && widget.showReviewStance && comment.stance != null) ...[
          const SizedBox(width: 8),
          _StanceChip(
            stance: comment.stance!,
            label: comment.stance == ReviewStance.changedMyMind
                ? l10n.reviewVoteChangedMyMind
                : l10n.reviewVoteDisagreeFair,
          ),
        ],
        if (comment.isWriter) ...[
          const SizedBox(width: 8),
          _WriterChip(label: l10n.reviewWriterBadge),
        ],
        if (createdAt != null) ...[
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              [
                _relativeTime(l10n, createdAt),
                if (comment.edited) l10n.takeEditedMark,
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: LuxeColors.muted, fontSize: 12),
            ),
          ),
        ],
      ],
    );

    final actions = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (widget.onVote != null)
          _CommentVoteRow(
            comment: comment,
            onVote: (kind) => widget.onVote!(comment, kind),
          ),
        _GhostAction(
          icon: BootstrapIcons.reply_fill,
          label: l10n.reviewReply,
          onTap: () => widget.onReply(comment),
        ),
        if (comment.isMine && widget.onEdit != null)
          _GhostAction(
            key: Key('comment-edit-${comment.id}'),
            icon: BootstrapIcons.pencil,
            label: l10n.takeActionEdit,
            onTap: () => widget.onEdit!(comment),
          ),
        if (comment.isMine && widget.onDelete != null)
          _GhostAction(
            key: Key('comment-delete-${comment.id}'),
            icon: BootstrapIcons.trash,
            label: l10n.takeActionDelete,
            onTap: () => widget.onDelete!(comment),
          ),
      ],
    );

    final canToggleReplies = children.isNotEmpty &&
        (!widget.previewFirstReply || children.length > 1 || !_collapsed);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 2),
        if (comment.body.isNotEmpty)
          TranslatableText(
            text: comment.body,
            collapsedMaxLines: 12,
            style: TextStyle(
              color: LuxeColors.text,
              fontSize: 15,
              height: 1.45,
            ),
          ),
        if (comment.imageUrl case final url?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: GestureDetector(
                key: Key('comment-photo-${comment.id}'),
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (context) => GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: InteractiveViewer(
                      child: Center(child: TakePhoto(url: url)),
                    ),
                  ),
                ),
                child: TakePhoto(url: url),
              ),
            ),
          ),
        const SizedBox(height: 4),
        Transform.translate(offset: const Offset(-8, 0), child: actions),
        if (canToggleReplies)
          _RepliesToggle(
            open: !_collapsed,
            label: _collapsed
                ? (widget.previewFirstReply
                    ? l10n.reviewViewAllReplies
                    : l10n.reviewShowReplies(
                        widget.tree.descendantCount(comment.id),
                      ))
                : l10n.reviewHideReplies,
            onTap: () => setState(() => _collapsed = !_collapsed),
          ),
      ],
    );
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        // Under the name, so the line to the answers has the photo's side.
        Padding(
          padding: EdgeInsetsDirectional.only(start: photo + 10),
          child: words,
        ),
      ],
    );

    final setIn = widget.depth < _maxIndentDepth;
    final Widget? repliesBlock;
    if (children.isEmpty || (_collapsed && !widget.previewFirstReply)) {
      repliesBlock = null;
    } else {
      final visibleReplies =
          (widget.previewFirstReply && _collapsed ? children.take(1) : children)
              .toList();
      final replies = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < visibleReplies.length; index++)
            _ReplyEntrance(
              key: ValueKey(
                'comment-entrance-${visibleReplies[index].id}',
              ),
              index: index,
              animate: widget.animateReplies,
              child: _CommentNode(
                comment: visibleReplies[index],
                tree: widget.tree,
                depth: widget.depth + 1,
                onReply: widget.onReply,
                onEdit: widget.onEdit,
                onDelete: widget.onDelete,
                onOpenProfile: widget.onOpenProfile,
                onVote: widget.onVote,
                showReviewStance: widget.showReviewStance,
                highlightId: widget.highlightId,
                highlightKey: widget.highlightKey,
                animateReplies: widget.animateReplies,
                line: setIn ? -_toAnswers : null,
                lineGoesOn: index < visibleReplies.length - 1,
              ),
            ),
        ],
      );
      repliesBlock = setIn
          ? Padding(
              padding:
                  EdgeInsetsDirectional.only(start: photo / 2 + _toAnswers),
              child: replies,
            )
          : replies;
    }

    final own = comment.id == widget.highlightId
        ? _CommentFlash(key: widget.highlightKey, child: body)
        : body;
    final direction = Directionality.of(context);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (repliesBlock != null && setIn)
          CustomPaint(
            painter: ThreadLines(
              direction: direction,
              stem: photo / 2,
              stemTop: photo + ThreadLines.gap,
            ),
            // As wide as there is room, so right to left starts at the edge.
            child: SizedBox(width: double.infinity, child: own),
          )
        else
          own,
        if (repliesBlock != null) repliesBlock,
      ],
    );

    // Top-level comments are separated by a hairline; replies stay compact.
    return top
        ? Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: LuxeColors.hair)),
            ),
            child: content,
          )
        : CustomPaint(
            painter: ThreadLines(
              direction: direction,
              into: widget.line,
              goesOn: widget.lineGoesOn,
              photoMiddle: _replyGap + photo / 2,
            ),
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.only(top: _replyGap),
                child: content,
              ),
            ),
          );
  }

  String _relativeTime(AppLocalizations l10n, DateTime createdAt) {
    final elapsed = DateTime.now().difference(createdAt);
    if (elapsed.inMinutes < 1) return l10n.reviewTimeJustNow;
    if (elapsed.inHours < 1) return l10n.reviewTimeMinutes(elapsed.inMinutes);
    if (elapsed.inDays < 1) return l10n.reviewTimeHours(elapsed.inHours);
    return l10n.reviewTimeDays(elapsed.inDays);
  }
}

/// Tints a comment for a moment, then fades back, so the eye lands on it.
class _CommentFlash extends StatefulWidget {
  const _CommentFlash({super.key, required this.child});

  final Widget child;

  @override
  State<_CommentFlash> createState() => _CommentFlashState();
}

class _CommentFlashState extends State<_CommentFlash> {
  bool _lit = true;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _lit = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    // The tint reaches a little past the comment without moving it.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -8,
          right: -8,
          top: -6,
          bottom: -6,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: LuxeColors.text.withValues(alpha: _lit ? .08 : 0),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _WriterChip extends StatelessWidget {
  const _WriterChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: LuxeColors.accent.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: LuxeColors.accent,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: .6,
        ),
      ),
    );
  }
}

class _StanceChip extends StatelessWidget {
  const _StanceChip({required this.stance, required this.label});

  final ReviewStance stance;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = stance == ReviewStance.changedMyMind
        ? themed(const Color(0xFF62C995), const Color(0xFF276B40))
        : themed(const Color(0xFFE78383), const Color(0xFFA83A3A));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .13),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// Quiet text action (icon and label) used under each comment.
class _GhostAction extends StatelessWidget {
  const _GhostAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.activeColor,
    this.hint,
  });

  final IconData icon;

  /// Nothing beside the icon when null; [hint] then names it.
  final String? label;
  final String? hint;
  final Color? activeColor;
  final VoidCallback? onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final on = activeColor ?? LuxeColors.accent;
    final color = active ? on : LuxeColors.muted;
    final button = InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: BoxDecoration(
          color: active ? on.withValues(alpha: .12) : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            if (label case final label?) ...[
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
    final hint = this.hint;
    if (hint == null) return button;
    return Tooltip(
      message: hint,
      child:
          Semantics(button: true, selected: active, label: hint, child: button),
    );
  }
}

/// "View N replies" / "Hide replies" link with a rotating arrow.
class _RepliesToggle extends StatelessWidget {
  const _RepliesToggle({
    required this.open,
    required this.label,
    required this.onTap,
  });

  final bool open;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
        alignment: AlignmentDirectional.centerStart,
        child: Semantics(
          container: true,
          button: true,
          expanded: open,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              margin: const EdgeInsets.only(top: 2),
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsetsDirectional.fromSTEB(0, 5, 12, 5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedRotation(
                    turns: open ? .5 : 0,
                    duration: const Duration(milliseconds: 250),
                    child: Icon(
                      BootstrapIcons.chevron_down,
                      size: 18,
                      color: LuxeColors.muted,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: TextStyle(
                      color: LuxeColors.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ));
  }
}

/// A heart for one comment. The parent owns the count and updates it.
class _CommentVoteRow extends StatelessWidget {
  const _CommentVoteRow({required this.comment, required this.onVote});

  final TakeComment comment;
  final ValueChanged<TopicVote> onVote;

  @override
  Widget build(BuildContext context) {
    // Authors cannot vote on their own comment, so the buttons are only shown.
    final enabled = !comment.isMine;
    final liked = comment.myVote == TopicVote.like;
    return _GhostAction(
      key: Key('comment-heart-${comment.id}'),
      icon: liked ? BootstrapIcons.heart_fill : BootstrapIcons.heart,
      label: comment.likes == 0 ? null : '${comment.likes}',
      hint: context.l10n.discussionLike,
      active: liked,
      activeColor: heartColor,
      onTap: enabled ? () => onVote(TopicVote.like) : null,
    );
  }
}

class CommentComposer extends StatelessWidget {
  const CommentComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.sending,
    required this.onSend,
    this.replyingTo,
    this.onCancelReply,
    this.mentionFriends = const [],
    this.onPickPhoto,
    this.photo,
    this.onRemovePhoto,
    this.hintText,
    this.sendButtonKey,
    this.disableEmptySend = false,
    this.sendEnabledColor,
    this.sendIconColor = Colors.white,
    this.fillColor,
    this.floating = false,
    this.replyingWords,
    this.problem,
  });

  /// Stands over the page rather than in it. Only in the glass look.
  final bool floating;

  /// What [replyingTo] said, for a line of it over the field. Only in the
  /// glass look.
  final String? replyingWords;

  /// Why it was not sent.
  final String? problem;

  /// The send icon on [sendEnabledColor].
  final Color sendIconColor;

  /// The field's fill; the thread surface when left out.
  final Color? fillColor;

  /// Shows a photo button in the field when set.
  final VoidCallback? onPickPhoto;

  /// The chosen photo's bytes, previewed above the field until sent.
  final Uint8List? photo;
  final VoidCallback? onRemovePhoto;
  final String? hintText;
  final Key? sendButtonKey;
  final bool disableEmptySend;
  final Color? sendEnabledColor;

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool sending;
  final VoidCallback onSend;
  final String? replyingTo;
  final VoidCallback? onCancelReply;

  /// Friends suggested while typing `@name`; tagged friends get notified.
  final List<SocialUser> mentionFriends;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final target = replyingTo;
    if (isGlassLook(context)) {
      return _GuestGate(
        focusNode: focusNode,
        child: ReplyBar(
          controller: controller,
          focusNode: focusNode,
          sending: sending,
          onSend: onSend,
          hint: hintText ?? l10n.reviewCommentHint,
          floating: floating,
          replyingTo: target,
          replyingWords: replyingWords,
          onCancelReply: onCancelReply,
          mentionFriends: mentionFriends,
          onPickPhoto: onPickPhoto,
          photo: photo,
          onRemovePhoto: onRemovePhoto,
          sendButtonKey: sendButtonKey,
          problem: problem,
        ),
      );
    }

    return _GuestGate(
      focusNode: focusNode,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (target != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 0, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.reviewReplyingTo(target),
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: LuxeColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: onCancelReply,
                    child: Tooltip(
                      message: l10n.reviewCancelReply,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: LuxeColors.surface2,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          BootstrapIcons.x_lg,
                          size: 14,
                          color: LuxeColors.muted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (mentionFriends.isNotEmpty)
            MentionSuggestions(controller: controller, friends: mentionFriends),
          if (photo case final bytes?)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      bytes,
                      key: const Key('comment-photo-preview'),
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: -6,
                    right: -6,
                    child: GestureDetector(
                      onTap: onRemovePhoto,
                      child: Tooltip(
                        message: l10n.commentRemovePhoto,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: LuxeColors.text,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            BootstrapIcons.x_lg,
                            size: 12,
                            color: LuxeColors.bg,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  maxLength: maxWords,
                  // Grows with a long comment; Enter still sends it.
                  minLines: 1,
                  maxLines: 6,
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  style: TextStyle(color: LuxeColors.text, fontSize: 15),
                  buildCounter: (_,
                          {required currentLength,
                          required isFocused,
                          required maxLength}) =>
                      null,
                  decoration: InputDecoration(
                    hintText: hintText ?? l10n.reviewCommentHint,
                    hintStyle: TextStyle(color: LuxeColors.muted),
                    prefixIcon: onPickPhoto == null
                        ? null
                        : IconButton(
                            key: const Key('comment-add-photo'),
                            tooltip: l10n.commentAddPhoto,
                            onPressed: sending ? null : onPickPhoto,
                            icon: Icon(
                              BootstrapIcons.image,
                              size: 18,
                              color: LuxeColors.muted,
                            ),
                          ),
                    filled: true,
                    fillColor: fillColor ?? LuxeColors.surface,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: BorderSide(color: LuxeColors.hair),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: BorderSide(
                        color: LuxeColors.accent.withValues(alpha: .6),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, child) {
                  final enabled = !sending &&
                      (!disableEmptySend || value.text.trim().isNotEmpty);
                  final color = sendEnabledColor;
                  return Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color == null
                          ? null
                          : enabled
                              ? color
                              : LuxeColors.surface2,
                      gradient:
                          color == null ? LuxeColors.accentGradient : null,
                    ),
                    child: IconButton(
                      key: sendButtonKey,
                      tooltip: l10n.reviewSend,
                      onPressed: enabled ? onSend : null,
                      icon: Icon(
                        // An arrow in the glass look, as in a chat: the plane
                        // beside it sends the post to friends.
                        platformIcon(context, BootstrapIcons.send_fill),
                        size: 20,
                        color: color == null || enabled
                            ? (color == null
                                ? LuxeColors.onAccent
                                : sendIconColor)
                            : LuxeColors.muted,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A guest who goes to write is asked to sign in first, and comes back to
/// the field after. Covers every way in: a click, Reply, or a key.
class _GuestGate extends StatefulWidget {
  const _GuestGate({required this.focusNode, required this.child});

  final FocusNode focusNode;
  final Widget child;

  @override
  State<_GuestGate> createState() => _GuestGateState();
}

class _GuestGateState extends State<_GuestGate> {
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(_GuestGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode == widget.focusNode) return;
    oldWidget.focusNode.removeListener(_onFocus);
    widget.focusNode.addListener(_onFocus);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocus);
    super.dispose();
  }

  Future<void> _onFocus() async {
    if (_asking || !Session.isGuest || !widget.focusNode.hasFocus) return;
    _asking = true;
    widget.focusNode.unfocus();
    final signedIn = await signInFirst(context, context.l10n.authReasonReply);
    _asking = false;
    if (signedIn && mounted) widget.focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
