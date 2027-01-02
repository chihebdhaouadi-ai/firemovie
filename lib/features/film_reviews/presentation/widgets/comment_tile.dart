import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/ios_motion.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/glass_menu.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../../core/widgets/own_words.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/composer_parts.dart';
import '../../../home/views/widgets/take_summary_card.dart'
    show TakeAvatar, relativeTakeTime;
import '../../data/translation_repository.dart';
import '../../domain/review_stance.dart';
import '../../domain/take.dart';
import '../../domain/topic_vote.dart';
import 'post_tag.dart';
import 'take_heart.dart' show heartColor;
import 'take_photo.dart';
import 'thread_lines.dart';
import 'translatable_text.dart';

/// A comment while its author changes it, where it stands.
class CommentEdit {
  const CommentEdit(this.id, this.words);

  final int id;

  /// What the field starts with: its words, or those that were put aside.
  final String words;
}

/// One comment in the glass look, the same on posts and on lists: who and when
/// in one line, the words, and under them the few things people do most. The
/// rest is in its menu: the three dots, a long press or, outside a browser, the
/// right mouse button.
///
/// Answers are set in under what they answer, joined to its photo by a line.
class CommentTile extends StatefulWidget {
  const CommentTile({
    super.key,
    required this.comment,
    this.depth = 0,
    this.next = const [],
    this.answers = 0,
    this.folded = false,
    this.current = false,
    this.showStance = false,
    this.flush = false,
    this.edit,
    this.translation,
    this.onFold,
    this.onReply,
    this.onVote,
    this.onOpenAuthor,
    this.onEdit,
    this.onSave,
    this.onDrop,
    this.onDelete,
  });

  final TakeComment comment;
  final int depth;

  /// How deep the comments under this one are, for the lines between them.
  final List<int> next;

  /// How many answer it, and whether they are out of sight.
  final int answers;
  final bool folded;

  /// The one the page is at.
  final bool current;
  final bool showStance;

  /// Starts at the edge of the panel it is in, which has its own air.
  final bool flush;

  /// Set while its author changes it.
  final CommentEdit? edit;

  /// Its words in the reader's language, while the page is translated.
  final TranslatedText? translation;

  final VoidCallback? onFold;
  final VoidCallback? onReply;
  final VoidCallback? onVote;
  final VoidCallback? onOpenAuthor;

  /// For the author alone; null where nothing can be changed.
  final VoidCallback? onEdit;

  /// Saves other words: null once they are, otherwise what to tell the author.
  final Future<String?> Function(String words)? onSave;

  /// Stops changing it, with what was typed so far.
  final ValueChanged<String>? onDrop;
  final VoidCallback? onDelete;

  /// Deeper answers stay at this level, so lines never get too short.
  static const _maxDepth = 3;
  static const _pad = 12.0;
  static const _top = 11.0;

  static double _face(int level) => level == 0 ? 36 : 28;

  /// Where the photo starts, and the line under its middle.
  double _faceAt(int level) =>
      level == 0 ? (flush ? 0 : _pad) : _lineAt(level - 1) + 18;
  double _lineAt(int level) => _faceAt(level) + _face(level) / 2;

  /// What was folded opens at this size again.
  static const foldedLines = 12;

  @override
  State<CommentTile> createState() => _CommentTileState();
}

enum _Do { reply, copy, edit, delete }

class _CommentTileState extends State<CommentTile> {
  static const _inset = 8.0;

  TakeComment get _comment => widget.comment;
  int get _level => widget.depth.clamp(0, CommentTile._maxDepth);

  /// Whether another answer hangs on the line at [level] further down.
  bool _goesOn(int level) {
    for (final depth in widget.next) {
      final shown = depth.clamp(0, CommentTile._maxDepth);
      if (shown <= level) return false;
      if (shown == level + 1) return true;
    }
    return false;
  }

  /// [byButton] when the three dots at the end were pressed.
  Future<void> _menu(BuildContext context, {bool byButton = false}) async {
    final l10n = context.l10n;
    final words = _comment.body.trim();
    final choices = [
      if (widget.onReply != null)
        MenuChoice(_Do.reply, BootstrapIcons.reply, l10n.reviewReply,
            key: ValueKey('comment-do-reply-${_comment.id}')),
      if (words.isNotEmpty)
        MenuChoice(_Do.copy, BootstrapIcons.copy, l10n.chatCopy,
            key: ValueKey('comment-do-copy-${_comment.id}')),
      if (_comment.isMine && widget.onEdit != null)
        MenuChoice(_Do.edit, BootstrapIcons.pencil, l10n.takeActionEdit,
            key: ValueKey('comment-do-edit-${_comment.id}')),
      if (_comment.isMine && widget.onDelete != null)
        MenuChoice(_Do.delete, BootstrapIcons.trash, l10n.takeActionDelete,
            key: ValueKey('comment-do-delete-${_comment.id}'), harm: true),
    ];
    if (choices.isEmpty) return;
    final chosen = await showGlassMenu<_Do>(
      this.context,
      choices: choices,
      held: _Shown(comment: _comment),
      atEnd: byButton,
    );
    if (!mounted || chosen == null) return;
    switch (chosen) {
      case _Do.reply:
        widget.onReply!();
      case _Do.edit:
        widget.onEdit!();
      case _Do.delete:
        widget.onDelete!();
      case _Do.copy:
        final messenger = ScaffoldMessenger.maybeOf(this.context);
        await Clipboard.setData(ClipboardData(text: words));
        messenger?.toast(l10n.chatCopied, icon: BootstrapIcons.copy);
    }
  }

  @override
  Widget build(BuildContext context) {
    final level = _level;
    final face = CommentTile._face(level);
    final middle = CommentTile._top + face / 2;
    final editing = widget.edit != null;
    return CustomPaint(
      foregroundPainter: ThreadLines(
        direction: Directionality.of(context),
        passing: [
          for (var above = 0; above < level - 1; above++)
            if (_goesOn(above)) widget._lineAt(above),
        ],
        into: level == 0 ? null : widget._lineAt(level - 1),
        goesOn: level > 0 && _goesOn(level - 1),
        photoStart: widget._faceAt(level),
        photoMiddle: middle,
        stem: _goesOn(level) ? widget._lineAt(level) : null,
        stemTop: middle + face / 2 + ThreadLines.gap,
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onLongPress: editing
            ? null
            : () {
                HapticFeedback.mediumImpact();
                unawaited(_menu(context));
              },
        // In a browser the right button has the browser's own menu.
        onSecondaryTap:
            editing || kIsWeb ? null : () => unawaited(_menu(context)),
        child: AnimatedContainer(
          key: ValueKey('discussion-reply-${_comment.id}'),
          duration: calmMotion(HomeLook.open),
          decoration: BoxDecoration(
            color: widget.current && !editing
                ? HomeLook.fill.withValues(alpha: .07)
                : HomeLook.fill.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(18),
          ),
          // An answer lights up from its own photo on, not from the lines
          // beside it.
          margin: EdgeInsetsDirectional.only(
              start: level == 0 ? 0 : widget._faceAt(level) - _inset),
          padding: EdgeInsetsDirectional.only(
            start: level == 0 ? widget._faceAt(0) : _inset,
            end: widget.flush ? 0 : CommentTile._pad,
            top: CommentTile._top,
            bottom: 5,
          ),
          child: Semantics(
            container: true,
            selected: widget.current,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Face(
                    comment: _comment, size: face, onTap: widget.onOpenAuthor),
                SizedBox(width: level == 0 ? 12 : 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Head(
                        comment: _comment,
                        showStance: widget.showStance,
                        onTap: widget.onOpenAuthor,
                        menu: editing
                            ? null
                            : Builder(
                                builder: (context) => _Dots(
                                  key: ValueKey('comment-menu-${_comment.id}'),
                                  onTap: () =>
                                      unawaited(_menu(context, byButton: true)),
                                ),
                              ),
                      ),
                      if (widget.edit case final edit?)
                        CommentEditor(
                          key: ValueKey('comment-editor-${_comment.id}'),
                          comment: _comment,
                          words: edit.words,
                          onSave: widget.onSave!,
                          onDrop: widget.onDrop!,
                        )
                      else
                        _said(context),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _said(BuildContext context) {
    final photo = switch (_comment.imageUrl) {
      final url? => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: CommentPhoto(url: url, id: _comment.id),
        ),
      null => null,
    };
    Widget column(Widget? words, Widget? link) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (words != null)
              Padding(
                  padding: const EdgeInsetsDirectional.only(top: 1, end: 6),
                  child: words),
            if (photo != null) photo,
            _foot(context, link),
          ],
        );
    if (_comment.body.trim().isEmpty) return column(null, null);
    return TranslatableText(
      text: _comment.body,
      page: widget.translation,
      collapsedMaxLines: CommentTile.foldedLines,
      style: commentStyle,
      linkStyle: _quiet,
      builder: (context, words, link) => column(words, link),
    );
  }

  static TextStyle get _quiet =>
      HomeLook.text(13, weight: FontWeight.w500, color: HomeLook.muted);

  /// The heart, Reply, and the way to read it in one's own language.
  Widget _foot(BuildContext context, Widget? link) {
    final l10n = context.l10n;
    final fold = widget.answers > 0 && widget.onFold != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Transform.translate(
          // Lines the first icon up with the text.
          offset: Offset(
              Directionality.of(context) == TextDirection.rtl ? 8 : -8, 0),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Nobody likes their own, so there it only counts.
              if (_comment.isMine
                  ? _comment.likes > 0
                  : widget.onVote != null || _comment.likes > 0)
                _Heart(comment: _comment, onTap: widget.onVote),
              if (widget.onReply != null)
                CommentWord(
                  key: ValueKey('discussion-answer-${_comment.id}'),
                  text: l10n.reviewReply,
                  onTap: widget.onReply!,
                ),
              if (link != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: link,
                ),
            ],
          ),
        ),
        if (fold)
          CalmTap(
            key: ValueKey('discussion-fold-${_comment.id}'),
            onTap: widget.onFold,
            radius: 10,
            builder: (context, hovered) => SizedBox(
              height: 36,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedRotation(
                    turns: widget.folded ? 0 : .5,
                    duration: motionDuration(context, HomeLook.open),
                    child: Icon(CupertinoIcons.chevron_down,
                        size: 13,
                        color: hovered ? HomeLook.ink : HomeLook.accent),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      widget.folded
                          ? l10n.reviewShowReplies(widget.answers)
                          : l10n.reviewHideReplies,
                      style: HomeLook.text(13,
                          weight: FontWeight.w500,
                          color: hovered ? HomeLook.ink : HomeLook.accent),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// The words of a comment, read or written.
TextStyle get commentStyle =>
    HomeLook.text(16, color: HomeLook.ink, height: 1.48);

/// A word that does something, under a comment.
class CommentWord extends StatelessWidget {
  const CommentWord({super.key, required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: onTap,
        radius: 10,
        builder: (context, hovered) => Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Center(
            widthFactor: 1,
            child: Text(text,
                style: HomeLook.text(13,
                    weight: FontWeight.w500,
                    color: hovered ? HomeLook.ink : HomeLook.muted)),
          ),
        ),
      );
}

class _Face extends StatelessWidget {
  const _Face({required this.comment, required this.size, this.onTap});

  final TakeComment comment;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final face = TakeAvatar(
      name: comment.authorName,
      url: comment.authorAvatarUrl,
      size: size,
    );
    return onTap == null
        ? face
        : CalmTap(
            key: Key('comment-profile-avatar-${comment.id}'),
            onTap: onTap,
            radius: size / 2,
            label: comment.authorName,
            builder: (context, _) => face,
          );
  }
}

/// Who and when, in one line, with the menu at its end.
class _Head extends StatelessWidget {
  const _Head({
    required this.comment,
    required this.showStance,
    this.onTap,
    this.menu,
  });

  final TakeComment comment;
  final bool showStance;
  final VoidCallback? onTap;
  final Widget? menu;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final when = [
      if (comment.createdAt case final at?) relativeTakeTime(context, at),
      if (comment.edited) l10n.takeEditedMark,
    ].join(', ');
    Widget name(bool hovered) => Text(
          comment.authorName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: hoverStyle(
              context,
              HomeLook.text(15,
                  weight: FontWeight.w500, color: HomeLook.ink, height: 1.35),
              hovered: hovered),
        );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            // As high as the button at its end, which stands on the same line.
            constraints: const BoxConstraints(minHeight: _Dots.height),
            alignment: AlignmentDirectional.centerStart,
            // A long name or large letters send the time to a second line.
            child: Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (onTap == null)
                  name(false)
                else
                  CalmTap(
                    key: Key('comment-profile-${comment.id}'),
                    onTap: onTap,
                    radius: 6,
                    builder: (context, hovered) => name(hovered),
                  ),
                if (comment.isWriter) PostTag(l10n.reviewWriterBadge),
                if (when.isNotEmpty)
                  Text(when,
                      style: HomeLook.text(13,
                          color: HomeLook.muted, height: 1.35)),
                if (showStance && comment.stance != null)
                  Text(
                    _stance(l10n, comment.stance!),
                    style: HomeLook.text(13,
                        weight: FontWeight.w500,
                        color: HomeLook.accent,
                        height: 1.35),
                  ),
              ],
            ),
          ),
        ),
        if (menu != null) menu!,
      ],
    );
  }

  static String _stance(AppLocalizations l10n, ReviewStance stance) =>
      switch (stance) {
        ReviewStance.changedMyMind => l10n.reviewVoteChangedMyMind,
        ReviewStance.disagreeButFair => l10n.reviewVoteDisagreeFair,
      };
}

class _Dots extends StatelessWidget {
  const _Dots({super.key, required this.onTap});

  final VoidCallback onTap;

  static const height = 28.0;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: onTap,
        radius: 14,
        label: context.l10n.takeMenuTooltip,
        tooltip: context.l10n.takeMenuTooltip,
        // Less high than a thumb needs, so as not to push the words down. All
        // of the comment opens the same menu when it is held.
        builder: (context, hovered) => SizedBox(
          width: 44,
          height: height,
          child: Icon(CupertinoIcons.ellipsis,
              size: 18, color: hovered ? HomeLook.ink : HomeLook.muted),
        ),
      );
}

/// Hearts of a comment. Nobody likes their own.
class _Heart extends StatelessWidget {
  const _Heart({required this.comment, required this.onTap});

  final TakeComment comment;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final liked = comment.myVote == TopicVote.like;
    final color = liked ? heartColor : HomeLook.muted;
    return CalmTap(
      key: ValueKey('discussion-like-${comment.id}'),
      onTap: comment.isMine ? null : onTap,
      radius: 10,
      selected: liked,
      label: '${l10n.discussionLike}, ${comment.likes}',
      tooltip: comment.isMine ? null : l10n.discussionLike,
      builder: (context, hovered) => Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IosBurst(
              on: liked,
              color: heartColor,
              size: 54,
              child: IosPop(
                on: liked,
                from: .6,
                child: Icon(
                  liked ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                  size: 17,
                  color: hovered && !liked ? HomeLook.ink : color,
                ),
              ),
            ),
            if (comment.likes > 0) ...[
              const SizedBox(width: 6),
              Text(
                '${comment.likes}',
                style: HomeLook.text(13,
                        weight: FontWeight.w500,
                        color: hovered && !liked ? HomeLook.ink : color)
                    .copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A comment as it is shown over the page while its menu is open: only who,
/// when and the words.
class _Shown extends StatelessWidget {
  const _Shown({required this.comment});

  final TakeComment comment;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Face(comment: comment, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Head(comment: comment, showStance: false),
                  if (comment.body.trim().isNotEmpty)
                    OwnWords(comment.body.trim(),
                        maxLines: 8, style: commentStyle),
                  if (comment.imageUrl case final url?)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: CommentPhoto(url: url, id: comment.id),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
}

/// A photo sent with a comment; a tap shows it whole.
class CommentPhoto extends StatelessWidget {
  const CommentPhoto({super.key, required this.url, required this.id});

  final String url;
  final int id;

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: CalmTap(
            key: Key('comment-photo-$id'),
            radius: 16,
            label: context.l10n.discussionPhoto,
            onTap: () => showDialog<void>(
              context: context,
              barrierColor: const Color(0xE6000000),
              builder: (context) => GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: InteractiveViewer(
                    child: Center(child: TakePhoto(url: url))),
              ),
            ),
            builder: (context, _) => ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: TakePhoto(url: url),
            ),
          ),
        ),
      );
}

/// The words of a comment as a field, in the place they stand in. The round
/// buttons under them leave it as it was or save it; so do Escape and Ctrl or
/// Cmd with Enter.
class CommentEditor extends StatefulWidget {
  const CommentEditor({
    super.key,
    required this.comment,
    required this.words,
    required this.onSave,
    required this.onDrop,
  });

  final TakeComment comment;
  final String words;
  final Future<String?> Function(String words) onSave;
  final ValueChanged<String> onDrop;

  @override
  State<CommentEditor> createState() => _CommentEditorState();
}

class _CommentEditorState extends State<CommentEditor> {
  late final _words = TextEditingController(text: widget.words);
  final _focus = FocusNode();
  bool _saving = false;
  String? _problem;

  String get _text => _words.text.trim();
  int get _left => maxWords - _text.length;

  bool get _ready =>
      _text != widget.comment.body.trim() &&
      _left >= 0 &&
      // A photo says enough without words.
      (_text.isNotEmpty || widget.comment.imageUrl != null);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focus.requestFocus();
      _words.selection = TextSelection.collapsed(offset: _words.text.length);
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    _words.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_ready || _saving) return;
    setState(() {
      _saving = true;
      _problem = null;
    });
    final problem = await widget.onSave(_text);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _problem = problem;
    });
  }

  void _drop() {
    if (!_saving) widget.onDrop(_words.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): _drop,
        const SingleActivator(LogicalKeyboardKey.enter, control: true): () =>
            unawaited(_save()),
        const SingleActivator(LogicalKeyboardKey.enter, meta: true): () =>
            unawaited(_save()),
      },
      child: TextFieldTapRegion(
          child: Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FormGround(
              radius: 20,
              padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 6, 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: Semantics(
                      label: l10n.commentEditTitle,
                      child: TextField(
                        key: const ValueKey('comment-edit-field'),
                        controller: _words,
                        focusNode: _focus,
                        readOnly: _saving,
                        minLines: 1,
                        maxLines: 14,
                        keyboardType: TextInputType.multiline,
                        textCapitalization: TextCapitalization.sentences,
                        cursorColor: HomeLook.accent,
                        style: commentStyle,
                        // Over the keyboard with the buttons under it.
                        scrollPadding:
                            const EdgeInsets.fromLTRB(20, 90, 20, 80),
                        decoration:
                            bareField(l10n.reviewCommentHint, commentStyle),
                        onChanged: (_) => setState(() => _problem = null),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (_left <= roomWarning)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 10),
                          child: Text('$_left',
                              style: HomeLook.text(13,
                                  color: _left < 0
                                      ? HomeLook.danger
                                      : HomeLook.muted)),
                        ),
                      FormButton(
                        key: const ValueKey('comment-edit-cancel'),
                        icon: BootstrapIcons.x_lg,
                        label: l10n.takeCancel,
                        size: 34,
                        onTap: _saving ? null : _drop,
                      ),
                      FormButton(
                        key: const ValueKey('comment-edit-save'),
                        icon: BootstrapIcons.check_lg,
                        label: l10n.takeEditSave,
                        size: 34,
                        on: true,
                        busy: _saving,
                        onTap: _ready ? () => unawaited(_save()) : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (_problem case final problem?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: FormProblem(problem),
              ),
          ],
        ),
      )),
    );
  }
}
