import 'dart:async';
import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/motion.dart';
import '../../../core/session.dart';
import '../../../core/auth/auth_gate.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/l10n_context.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../../core/widgets/luxe_palette.dart';
import '../../home/data/home_models.dart';
import '../../home/views/widgets/calm/subject_search.dart' show PersonPhoto;
import '../../home/views/widgets/film_tile.dart';
import '../data/api_review_repository.dart';
import '../../social/data/social_repository.dart';
import '../data/review_repository.dart';
import '../data/take_actions_repository.dart';
import '../data/translation_repository.dart';
import '../domain/take.dart';
import 'widgets/comment_thread.dart';
import 'widgets/mention_suggestions.dart';
import '../../social/data/social_models.dart';
import 'widgets/wide_discussion.dart';
import '../domain/topic_person.dart';
import '../domain/topic_vote.dart';
import 'widgets/take_actions.dart';

/// A question or discussion on its own page: the question leads, the movie
/// (if any) sits under it, and the comments follow with a heart each.
class TopicDetailScreen extends StatefulWidget implements AddressedPage {
  @override
  String? get address => AppAddress.take(item.take.id);

  const TopicDetailScreen({
    super.key,
    required this.item,
    this.repository,
    this.onTakeChanged,
    this.onDeleted,
    this.replyToCommentId,
    this.openAtReplies = false,
    this.actions,
    this.social,
    this.translations,
  });

  /// Translates the page; the real API when left out.
  final TranslationRepository? translations;

  final FeedItem item;
  final ReviewRepository? repository;

  /// Opens with the composer replying to this comment (from a mention).
  final int? replyToCommentId;

  /// Opens at the replies rather than the post (from its replies button).
  final bool openAtReplies;
  final TakeActionsRepository? actions;
  final SocialRepository? social;

  /// Called with the saved take after a like or dislike on the question.
  final ValueChanged<Take>? onTakeChanged;

  /// Called once the author deleted it here, before the page closes.
  final VoidCallback? onDeleted;

  @override
  State<TopicDetailScreen> createState() => _TopicDetailScreenState();
}

class _TopicDetailScreenState extends State<TopicDetailScreen> {
  /// Friends offered while typing `@name` in the composer.
  List<SocialUser> _mentionFriends = const [];

  late final ReviewRepository _repository =
      widget.repository ?? ApiReviewRepository();
  final _input = TextEditingController();
  final _inputFocus = FocusNode();

  List<TakeComment>? _comments;
  bool _loading = true;
  bool _sending = false;
  bool _sendFailed = false;

  /// The photo picked for the next comment, and its bytes for the preview.
  XFile? _photo;
  Uint8List? _photoBytes;

  Future<void> _pickPhoto() async {
    if (Session.isGuest &&
        !await signInFirst(context, context.l10n.authReasonReply)) {
      return;
    }
    if (!mounted) return;
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _photo = file;
      _photoBytes = bytes;
    });
  }

  void _removePhoto() => setState(() {
        _photo = null;
        _photoBytes = null;
      });

  /// Finds the comment opened from a mention, to scroll to it.
  final _focusKey = GlobalKey();

  /// Scrolls the comment that tagged the viewer into view once it is laid out.
  void _scrollToFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _focusKey.currentContext;
      if (!mounted || target == null) return;
      Scrollable.ensureVisible(
        target,
        alignment: .6,
        duration: !motionEnabled(context)
            ? Duration.zero
            : const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      );
    });
  }

  TakeComment? _replyTo;

  late Take _take = widget.item.take;

  /// Keeps the saved vote on this page and tells the screen that opened it.
  void _takeVoted(Take updated) {
    setState(() => _take = updated);
    widget.onTakeChanged?.call(updated);
  }

  @override
  void initState() {
    super.initState();
    MentionFriends.load(widget.social).then((friends) {
      if (mounted) setState(() => _mentionFriends = friends);
    });
    _loadComments();
    Session.signIns.addListener(_onSignedIn);
  }

  /// A guest signed in while reading: the same page, with their own votes.
  Future<void> _onSignedIn() async {
    unawaited(_loadComments());
    unawaited(MentionFriends.load(widget.social).then((friends) {
      if (mounted) setState(() => _mentionFriends = friends);
    }));
    try {
      final item = await (widget.actions ?? ApiTakeActionsRepository())
          .fetchTake(_take.id);
      if (mounted) _takeVoted(item.take);
    } catch (_) {
      // The copy on the page still reads fine.
    }
  }

  @override
  void dispose() {
    Session.signIns.removeListener(_onSignedIn);
    _input.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    try {
      final comments = await _repository.fetchComments(_take.id);
      if (!mounted) return;
      setState(() {
        _comments = comments;
        _loading = false;
        final target = widget.replyToCommentId;
        if (target != null && _replyTo == null) {
          _replyTo = _findComment(target);
        }
      });
      if (widget.replyToCommentId != null) _scrollToFocus();
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  void _retryComments() {
    setState(() => _loading = true);
    _loadComments();
  }

  TakeComment? _findComment(int id) {
    for (final comment in _comments ?? const <TakeComment>[]) {
      if (comment.id == id) return comment;
    }
    return null;
  }

  void _cancelReply() => setState(() => _replyTo = null);

  void _deleted() {
    widget.onDeleted?.call();
    Navigator.of(context).maybePop();
  }

  void _replaceComment(TakeComment updated) {
    final comments = _comments;
    if (comments == null) return;
    setState(() {
      _comments = [
        for (final comment in comments)
          if (comment.id == updated.id) updated else comment,
      ];
    });
  }

  Future<void> _editComment(TakeComment comment) async {
    final saved = await showEditCommentSheet(
      context,
      comment: comment,
      save: (body) => (widget.actions ?? ApiTakeActionsRepository())
          .editComment(comment.id, body: body),
    );
    if (saved != null && mounted) _replaceComment(saved);
  }

  /// Saves what its author wrote over it in the page.
  Future<String?> _rewriteComment(TakeComment comment, String words) async {
    final l10n = context.l10n;
    try {
      final saved = await (widget.actions ?? ApiTakeActionsRepository())
          .editComment(comment.id, body: words);
      if (mounted) _replaceComment(saved);
      return null;
    } catch (_) {
      return l10n.takeEditFailed;
    }
  }

  Future<void> _deleteComment(TakeComment comment) async {
    final deleted = await confirmDeleteComment(
      context,
      comment: comment,
      answers: repliesUnder(_comments ?? const [], comment.id),
      delete: () => (widget.actions ?? ApiTakeActionsRepository())
          .deleteComment(comment.id),
    );
    if (!deleted || !mounted) return;
    setState(() {
      _comments = withoutComment(_comments ?? const [], comment.id);
      if (_comments!.every((left) => left.id != _replyTo?.id)) _replyTo = null;
    });
  }

  /// Moves the viewer's vote on a reply at once, and back if it is refused.
  Future<void> _voteComment(TakeComment comment, TopicVote kind) async {
    if (Session.isGuest &&
        !await signInFirst(context, context.l10n.authReasonReact)) {
      return;
    }
    if (!mounted) return;
    final before = _findComment(comment.id) ?? comment;
    final vote = before.myVote == kind ? null : kind;
    _replaceComment(before.withMyVote(vote));
    try {
      final saved = await _repository.setCommentVote(
        before.id,
        kind,
        active: vote != null,
      );
      if (mounted) _replaceComment(saved);
    } catch (_) {
      if (!mounted) return;
      _replaceComment(before);
      ScaffoldMessenger.maybeOf(context)
          ?.toastFailed(context.l10n.reviewVoteFailed);
    }
  }

  Future<void> _send() async {
    final body = _input.text.trim();
    final photo = _photo;
    if (body.isEmpty && photo == null) {
      _inputFocus.requestFocus();
      return;
    }
    if (_sending) return;
    setState(() {
      _sending = true;
      _sendFailed = false;
    });
    try {
      final comment = await _repository.postComment(
        _take.id,
        body: body,
        parentId: _replyTo?.id,
        image: photo,
      );
      if (!mounted) return;
      setState(() {
        _sending = false;
        _comments = [...?_comments, comment];
        _replyTo = null;
        _photo = null;
        _photoBytes = null;
        _input.clear();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _sendFailed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: HomeLook.background,
        body: SafeArea(
          bottom: false,
          child: WideDiscussion(
            item: FeedItem(film: widget.item.film, take: _take),
            reviews: _repository,
            comments: _comments,
            loading: _loading,
            focusCommentId: widget.replyToCommentId,
            openAtReplies: widget.openAtReplies,
            composerFocus: _inputFocus,
            replyingTo: _replyTo,
            onReply: (comment) {
              setState(() => _replyTo = comment);
              _inputFocus.requestFocus();
            },
            onCancelReply: _cancelReply,
            onEdit: _editComment,
            onRewrite: _rewriteComment,
            onDelete: _deleteComment,
            onVote: _voteComment,
            onRetry: _retryComments,
            onTakeChanged: _takeVoted,
            onDeleted: _deleted,
            actions: widget.actions,
            social: widget.social,
            translations: widget.translations,
            composer: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CommentComposer(
                  mentionFriends: _mentionFriends,
                  controller: _input,
                  focusNode: _inputFocus,
                  sending: _sending,
                  onSend: _send,
                  floating: true,
                  problem:
                      _sendFailed ? context.l10n.reviewCommentFailed : null,
                  replyingTo: _replyTo?.authorName,
                  replyingWords: _replyTo?.body,
                  onCancelReply: _cancelReply,
                  onPickPhoto: _pickPhoto,
                  photo: _photoBytes,
                  onRemovePhoto: _removePhoto,
                  hintText: context.l10n.exploreWriteReply,
                  fillColor: HomeLook.soft,
                  sendEnabledColor: HomeLook.accent,
                  sendIconColor: HomeLook.onAccent,
                ),
                if (_sendFailed && !isGlassLook(context))
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      context.l10n.reviewCommentFailed,
                      style: HomeLook.text(15, color: HomeLook.ink),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}

/// "About this movie": the topic's film with its poster, opening the film
/// when tapped. Shown on the topic page and on the trending topic cards.
class TopicFilmBlock extends StatelessWidget {
  const TopicFilmBlock({
    super.key,
    required this.film,
    this.person,
    this.onTap,
    this.compact = false,
  });

  final Film film;

  /// Shown instead of the film when the topic is about someone.
  final TopicPerson? person;
  final VoidCallback? onTap;

  /// A slimmer row with a smaller poster and lighter text, for cards.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final person = this.person;
    final about = person == null ? l10n.topicAboutFilm : l10n.topicAboutPerson;
    final name = person?.name ?? film.displayTitle;

    final block = Container(
      padding: EdgeInsets.all(compact ? 7 : 10),
      decoration: BoxDecoration(
        color: LuxeColors.bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: LuxeColors.hair),
      ),
      child: Row(
        children: [
          if (person != null)
            PersonPhoto(
              person: person,
              width: compact ? 24 : 42,
              height: compact ? 36 : 63,
              radius: compact ? 4 : 7,
            )
          else
            FilmPoster(
              film: film,
              width: compact ? 24 : 42,
              height: compact ? 36 : 63,
              radius: compact ? 4 : 7,
            ),
          SizedBox(width: compact ? 10 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  about.toUpperCase(),
                  style: TextStyle(
                    color: LuxeColors.muted,
                    fontSize: compact ? 9 : 10,
                    letterSpacing: compact ? 1.1 : 1.4,
                  ),
                ),
                SizedBox(height: compact ? 1 : 2),
                Text(
                  name,
                  maxLines: compact ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: LuxeColors.text,
                    fontSize: compact ? 13 : 15,
                    fontWeight: compact ? FontWeight.w500 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Icon(BootstrapIcons.chevron_right,
              size: compact ? 14 : null, color: LuxeColors.muted),
        ],
      ),
    );
    final onTap = this.onTap;
    if (onTap == null) return block;
    return Semantics(
      button: true,
      label: '$about: $name',
      // The tap area is excluded below; keep its action for screen readers.
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey(person == null
            ? 'topic-film-${film.imdbId}'
            : 'topic-person-${person.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: block,
      ),
    );
  }
}
