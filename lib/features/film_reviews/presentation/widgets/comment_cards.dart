import 'package:flutter/material.dart';

import '../../../../core/ios_motion.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../domain/reply_rows.dart';
import '../../domain/take.dart';
import 'comment_tile.dart';

/// What a page keeps about its comments in the glass look: the conversations
/// that are open, the comment that is being changed, and those that are only
/// just coming or going.
mixin CommentCards<T extends StatefulWidget> on State<T> {
  /// First comments whose answers were asked for: those start closed. Inside
  /// an open conversation answers are there, unless [folded].
  final Set<int> opened = {};
  final Set<int> folded = {};

  /// The comment its author is changing; one at a time.
  CommentEdit? edit;

  /// Deleted, and still folding away.
  final Map<int, TakeComment> _leaving = {};

  /// Written while the page was open: they unfold.
  final Set<int> _arrived = {};

  /// The comments as they are read, without what is out of sight. With those
  /// on their way out where [leaving] is set.
  List<ReplyRow> rowsOf(
    List<TakeComment> comments, {
    required bool? byTop,
    bool leaving = true,
  }) {
    final all = [
      ...comments,
      if (leaving)
        for (final gone in _leaving.values)
          if (comments.every((comment) => comment.id != gone.id)) gone,
    ];
    final ids = {for (final comment in all) comment.id};
    return replyRows(all, byTop: byTop, folded: {
      ...folded,
      for (final comment in all)
        if (!ids.contains(comment.parentId) && !opened.contains(comment.id))
          comment.id,
    });
  }

  bool isFolded(ReplyRow row) => row.depth == 0
      ? !opened.contains(row.comment.id)
      : folded.contains(row.comment.id);

  void fold(ReplyRow row) => setState(() {
        final turned = row.depth == 0 ? opened : folded;
        if (!turned.remove(row.comment.id)) turned.add(row.comment.id);
      });

  /// Opens what hides the comment [id].
  void unfoldTo(int id, List<TakeComment> comments) {
    final byId = {for (final comment in comments) comment.id: comment};
    var parent = byId[id]?.parentId;
    final seen = <int>{};
    while (parent != null && seen.add(parent)) {
      folded.remove(parent);
      opened.add(parent);
      parent = byId[parent]?.parentId;
    }
  }

  /// To be called when the page gets other comments than it had.
  void commentsChanged(List<TakeComment> before, List<TakeComment> now) {
    final had = {for (final comment in before) comment.id};
    final has = {for (final comment in now) comment.id};
    final added = has.difference(had);
    // More than one is the page being filled, not something that was written.
    if (added.length == 1) _arrived.add(added.single);
    _leaving.removeWhere((id, _) => has.contains(id));
    if (edit case final lost? when !has.contains(lost.id)) {
      edit = null;
      // After this frame: the page that is told is only just being built.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) editingChanged(false);
      });
    }
    if (!motionEnabled(context)) return;
    for (final comment in before) {
      if (!has.contains(comment.id)) _leaving[comment.id] = comment;
    }
  }

  /// Each first comment with its answers, on a card of its own or, with
  /// [onCards] false, straight on the panel they are in.
  Widget cardsOf(
    List<ReplyRow> rows, {
    required Widget Function(ReplyRow row, List<int> next) tile,
    bool onCards = true,
  }) {
    final threads = <List<int>>[];
    for (final (index, row) in rows.indexed) {
      if (row.depth == 0 || threads.isEmpty) threads.add([]);
      threads.last.add(index);
    }
    Widget one(int index) => tile(
          rows[index],
          [for (final later in rows.skip(index + 1)) later.depth],
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (order, thread) in threads.indexed)
          _moving(
            rows[thread.first].comment.id,
            Container(
              margin: EdgeInsets.only(top: order == 0 || !onCards ? 0 : 10),
              padding: onCards ? const EdgeInsets.all(5) : EdgeInsets.zero,
              decoration: onCards
                  ? BoxDecoration(
                      color: HomeLook.card,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: HomeLook.line),
                    )
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  one(thread.first),
                  for (final index in thread.skip(1))
                    _moving(rows[index].comment.id, one(index)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// [child] as it comes or goes with the comment [id].
  Widget _moving(int id, Widget child) => _Place(
        key: ValueKey('comment-place-$id'),
        arrives: _arrived.contains(id),
        leaves: _leaving.containsKey(id),
        onGone: () {
          if (mounted) setState(() => _forget(id));
        },
        child: child,
      );

  /// Its answers went with it.
  void _forget(int id) {
    _leaving.remove(id);
    final below = [
      for (final comment in _leaving.values)
        if (comment.parentId == id) comment.id,
    ];
    below.forEach(_forget);
  }

  // --- Changing one ------------------------------------------------------

  void startEdit(TakeComment comment, [String? words]) {
    setState(() => edit = CommentEdit(comment.id, words ?? comment.body));
    editingChanged(true);
  }

  void endEdit() {
    setState(() => edit = null);
    editingChanged(false);
  }

  /// A comment begins or ends being changed.
  void editingChanged(bool editing) {}

  /// Leaves it as it was. What was typed can be had back for a while.
  void dropEdit(TakeComment comment, String words) {
    final l10n = context.l10n;
    endEdit();
    if (words.trim() == comment.body.trim()) return;
    ScaffoldMessenger.maybeOf(context)?.toast(
      l10n.editDropped,
      kind: ToastKind.removed,
      action: ToastAction(
        label: l10n.findUndo,
        onPressed: () {
          if (mounted) startEdit(comment, words);
        },
      ),
    );
  }

  /// Saves [words] with [save]; null once they are in the page, otherwise
  /// what to tell the author.
  Future<String?> saveEdit(
    TakeComment comment,
    String words,
    Future<String?> Function(TakeComment comment, String words) save,
  ) async {
    final problem = await save(comment, words);
    if (problem == null && mounted && edit?.id == comment.id) endEdit();
    return problem;
  }
}

/// Where a comment stands: it unfolds when it has just been written and folds
/// away when it goes.
class _Place extends StatefulWidget {
  const _Place({
    super.key,
    required this.arrives,
    required this.leaves,
    required this.onGone,
    required this.child,
  });

  /// Read once.
  final bool arrives;
  final bool leaves;
  final VoidCallback onGone;
  final Widget child;

  @override
  State<_Place> createState() => _PlaceState();
}

class _PlaceState extends State<_Place> {
  late bool _out = !widget.arrives;

  @override
  void initState() {
    super.initState();
    if (_out) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _out = true);
    });
  }

  @override
  Widget build(BuildContext context) => IosUnfold(
        open: (_out || !motionEnabled(context)) && !widget.leaves,
        duration: motionDuration(context, IosMotion.release),
        onEnd: () {
          if (widget.leaves) widget.onGone();
        },
        child: widget.child,
      );
}

/// The comments of a list: in its panel, or on cards of their own.
class CommentList extends StatefulWidget {
  const CommentList({
    super.key,
    required this.comments,
    required this.onReply,
    this.onRewrite,
    this.onDelete,
    this.onVote,
    this.onOpenProfile,
    this.showStance = false,
    this.onCards = true,
    this.onEditing,
    this.highlightId,
    this.highlightKey,
  });

  final List<TakeComment> comments;
  final ValueChanged<TakeComment> onReply;

  /// A comment begins or ends being changed.
  final ValueChanged<bool>? onEditing;

  /// Saves other words for a comment of the viewer; what went wrong, or null.
  final Future<String?> Function(TakeComment comment, String words)? onRewrite;
  final ValueChanged<TakeComment>? onDelete;
  final ValueChanged<TakeComment>? onVote;
  final ValueChanged<int>? onOpenProfile;
  final bool showStance;
  final bool onCards;
  final int? highlightId;
  final GlobalKey? highlightKey;

  @override
  State<CommentList> createState() => _CommentListState();
}

class _CommentListState extends State<CommentList> with CommentCards {
  @override
  void initState() {
    super.initState();
    if (widget.highlightId case final id?) unfoldTo(id, widget.comments);
  }

  @override
  void editingChanged(bool editing) => widget.onEditing?.call(editing);

  @override
  void didUpdateWidget(CommentList old) {
    super.didUpdateWidget(old);
    final had = {for (final comment in old.comments) comment.id};
    final added = [
      for (final comment in widget.comments)
        if (!had.contains(comment.id)) comment.id,
    ];
    commentsChanged(old.comments, widget.comments);
    // An answer just sent shows where it landed.
    if (added.length == 1) unfoldTo(added.single, widget.comments);
  }

  @override
  Widget build(BuildContext context) => cardsOf(
        rowsOf(widget.comments, byTop: null),
        onCards: widget.onCards,
        tile: (row, next) {
          final comment = row.comment;
          final onDelete = widget.onDelete;
          final onRewrite = widget.onRewrite;
          return KeyedSubtree(
            key: comment.id == widget.highlightId ? widget.highlightKey : null,
            child: CommentTile(
              comment: comment,
              depth: row.depth,
              next: next,
              answers: row.answers,
              folded: isFolded(row),
              current: comment.id == widget.highlightId,
              showStance: widget.showStance,
              flush: !widget.onCards,
              edit: edit?.id == comment.id ? edit : null,
              onFold: () => fold(row),
              onReply: () => widget.onReply(comment),
              onVote:
                  widget.onVote == null ? null : () => widget.onVote!(comment),
              onOpenAuthor: widget.onOpenProfile == null
                  ? null
                  : () => widget.onOpenProfile!(comment.authorId),
              onEdit: onRewrite == null ? null : () => startEdit(comment),
              onSave: onRewrite == null
                  ? null
                  : (words) => saveEdit(comment, words, onRewrite),
              onDrop: (words) => dropEdit(comment, words),
              onDelete: onDelete == null ? null : () => onDelete(comment),
            ),
          );
        },
      );
}
