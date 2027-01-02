import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/motion.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/session.dart';
import '../../../../core/auth/auth_gate.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../film_reviews/domain/take.dart';
import '../../../film_reviews/domain/take_tag.dart';
import '../../../film_reviews/domain/topic_vote.dart';
import '../../../film_reviews/presentation/widgets/comment_thread.dart';
import '../../../film_reviews/presentation/widgets/mention_suggestions.dart';
import '../../../social/data/social_models.dart';
import '../../data/home_models.dart';
import 'explore_take_card.dart';
import 'calm/calm_controls.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../film_reviews/data/take_actions_repository.dart';
import '../../../film_reviews/presentation/widgets/take_actions.dart';

/// Where a thread's post and comments come from: a take, or a collection.
/// The sheet looks the same for both; only the data calls differ.
abstract class ExploreThreadSource {
  const ExploreThreadSource();

  /// Comment count to show before the comments load.
  int get initialCount;

  /// Review takes label each reply's stance.
  bool get showReviewStance => false;

  /// Whether comments carry hearts.
  bool get canVote => false;

  Future<List<TakeComment>> fetch();

  Future<TakeComment> post(String body, {int? parentId});

  /// Gives the viewer's own [comment] other words.
  Future<TakeComment> edit(TakeComment comment, String body);

  /// Removes the viewer's own [comment], with its replies.
  Future<void> delete(TakeComment comment);

  Future<TakeComment> vote(
    TakeComment comment,
    TopicVote kind, {
    required bool active,
  }) =>
      throw UnsupportedError('This thread has no comment votes.');

  /// The post shown beside the comments on wide windows. [focusComposer]
  /// moves the cursor to the reply box (the post's own comment button).
  Widget buildPost(BuildContext context, VoidCallback focusComposer);
}

/// A take's thread, with comment votes.
class TakeThreadSource extends ExploreThreadSource {
  const TakeThreadSource({
    required this.item,
    required this.repository,
    this.actions,
  });

  final FeedItem item;
  final ReviewRepository repository;

  /// Where edits go; the real API when left out.
  final TakeActionsRepository? actions;

  @override
  int get initialCount => item.take.commentCount;

  @override
  bool get showReviewStance => item.take.tag == TakeTag.review;

  @override
  bool get canVote => true;

  @override
  Future<List<TakeComment>> fetch() => repository.fetchComments(item.take.id);

  @override
  Future<TakeComment> post(String body, {int? parentId}) =>
      repository.postComment(item.take.id, body: body, parentId: parentId);

  @override
  Future<TakeComment> edit(TakeComment comment, String body) =>
      (actions ?? ApiTakeActionsRepository())
          .editComment(comment.id, body: body);

  @override
  Future<void> delete(TakeComment comment) =>
      (actions ?? ApiTakeActionsRepository()).deleteComment(comment.id);

  @override
  Future<TakeComment> vote(
    TakeComment comment,
    TopicVote kind, {
    required bool active,
  }) =>
      repository.setCommentVote(comment.id, kind, active: active);

  @override
  Widget buildPost(BuildContext context, VoidCallback focusComposer) =>
      ExploreTakeCard(
        key: const ValueKey('explore-thread-post'),
        item: item,
        repository: repository,
        onOpenThread: focusComposer,
        showReplyPreview: false,
      );
}

Future<void> showExploreThreadSheet(
  BuildContext context, {
  required FeedItem item,
  required ReviewRepository repository,
}) =>
    showExploreThread(
      context,
      TakeThreadSource(item: item, repository: repository),
    );

/// Opens the Explore comment sheet for any [source]: the post on the start
/// side and its comments on the end side on wide windows, comments only on
/// narrow ones.
Future<void> showExploreThread(
  BuildContext context,
  ExploreThreadSource source,
) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: !motionEnabled(context)
        ? Duration.zero
        : const Duration(milliseconds: 450),
    pageBuilder: (context, animation, secondaryAnimation) =>
        _ExploreThreadSheet(source: source),
    transitionBuilder: (context, animation, secondaryAnimation, child) => child,
  );
}

class _ExploreThreadSheet extends StatefulWidget {
  const _ExploreThreadSheet({required this.source});

  final ExploreThreadSource source;

  @override
  State<_ExploreThreadSheet> createState() => _ExploreThreadSheetState();
}

class _ExploreThreadSheetState extends State<_ExploreThreadSheet> {
  /// Friends offered while typing `@name` in the composer.
  List<SocialUser> _mentionFriends = const [];

  final _input = TextEditingController();
  final _focus = FocusNode();
  final _commentsScroll = ScrollController();

  List<TakeComment>? _comments;
  TakeComment? _replyTo;
  Animation<double>? _routeAnimationForFocus;
  bool _loading = true;
  bool _sending = false;
  bool _sendFailed = false;
  bool _sortByTop = true;
  bool _focusHandled = false;
  int? _latestPostedCommentId;

  @override
  void initState() {
    super.initState();
    MentionFriends.load().then((friends) {
      if (mounted) setState(() => _mentionFriends = friends);
    });
    _loadComments();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Guests would be sent to sign-in just for opening the replies.
    if (_focusHandled || Session.isGuest) return;
    _focusHandled = true;
    final animation = ModalRoute.of(context)?.animation;
    if (!motionEnabled(context) ||
        animation == null ||
        animation.value >= .78) {
      _focus.requestFocus();
      return;
    }
    _routeAnimationForFocus = animation;
    animation.addListener(_focusAfterEntrance);
    _focusAfterEntrance();
  }

  @override
  void dispose() {
    _routeAnimationForFocus?.removeListener(_focusAfterEntrance);
    _commentsScroll.dispose();
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _focusAfterEntrance() {
    final animation = _routeAnimationForFocus;
    if (!mounted || animation == null || animation.value < .78) return;
    animation.removeListener(_focusAfterEntrance);
    _routeAnimationForFocus = null;
    _focus.requestFocus();
  }

  Future<void> _loadComments() async {
    setState(() => _loading = true);
    try {
      final comments = await widget.source.fetch();
      if (!mounted) return;
      setState(() {
        _comments = comments;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  TakeComment? _findComment(int id) {
    for (final comment in _comments ?? const <TakeComment>[]) {
      if (comment.id == id) return comment;
    }
    return null;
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

  Future<void> _voteComment(TakeComment comment, TopicVote kind) async {
    if (Session.isGuest &&
        !await signInFirst(context, context.l10n.authReasonReact)) {
      return;
    }
    if (!mounted) return;
    final current = _findComment(comment.id) ?? comment;
    final nextVote = current.myVote == kind ? null : kind;
    _replaceComment(current.withMyVote(nextVote));
    try {
      final updated = await widget.source.vote(
        current,
        kind,
        active: nextVote != null,
      );
      if (mounted) _replaceComment(updated);
    } catch (_) {
      if (!mounted) return;
      _replaceComment(current);
      ScaffoldMessenger.maybeOf(context)
          ?.toastFailed(context.l10n.reviewVoteFailed);
    }
  }

  Future<void> _editComment(TakeComment comment) async {
    final saved = await showEditCommentSheet(
      context,
      comment: comment,
      save: (body) => widget.source.edit(comment, body),
    );
    if (saved != null && mounted) _replaceComment(saved);
  }

  Future<void> _deleteComment(TakeComment comment) async {
    final deleted = await confirmDeleteComment(
      context,
      comment: comment,
      answers: repliesUnder(_comments ?? const [], comment.id),
      delete: () => widget.source.delete(comment),
    );
    if (!deleted || !mounted) return;
    setState(() {
      _comments = withoutComment(_comments ?? const [], comment.id);
      if (_comments!.every((left) => left.id != _replyTo?.id)) _replyTo = null;
    });
  }

  void _startReply(TakeComment comment) {
    setState(() => _replyTo = comment);
    _focus.requestFocus();
  }

  void _cancelReply() => setState(() => _replyTo = null);

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending || _loading) {
      if (text.isEmpty) _focus.requestFocus();
      return;
    }
    final replyTo = _replyTo;
    final mention = replyTo == null ? null : '@${replyTo.authorName}';
    final body =
        mention == null || text == mention || text.startsWith('$mention ')
            ? text
            : '$mention $text';
    setState(() {
      _sending = true;
      _sendFailed = false;
    });
    try {
      final comment = await widget.source.post(body, parentId: replyTo?.id);
      if (!mounted) return;
      setState(() {
        _comments = [...?_comments, comment];
        _replyTo = null;
        _sending = false;
        _input.clear();
        _latestPostedCommentId = comment.id;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_commentsScroll.hasClients) return;
        _commentsScroll.animateTo(
          _commentsScroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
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
  Widget build(BuildContext context) {
    final routeAnimation = ModalRoute.of(context)?.animation;
    final reduceMotion = !motionEnabled(context);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): _close,
      },
      child: Focus(
        autofocus: true,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                key: const ValueKey('explore-thread-backdrop'),
                behavior: HitTestBehavior.opaque,
                onTap: _close,
                child: _buildBackdrop(routeAnimation),
              ),
            ),
            Positioned.fill(
              child: AnimatedPadding(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 1100;
                      final width = isWide
                          ? math
                              .min(1220.0, constraints.maxWidth - 48)
                              .toDouble()
                          : constraints.maxWidth;
                      final height = isWide
                          ? math
                              .min(900.0, constraints.maxHeight - 48)
                              .toDouble()
                          : constraints.maxHeight;
                      final rightWidth =
                          math.min(500.0, width * .44).toDouble();
                      final right = _panel(isWide: isWide);
                      return Center(
                        child: SizedBox(
                          key: const ValueKey('explore-thread-dialog'),
                          width: width,
                          height: height,
                          child: isWide
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(22),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(
                                        child: _postPanel(routeAnimation),
                                      ),
                                      SizedBox(
                                        width: rightWidth,
                                        child: _panelMotion(
                                          right,
                                          routeAnimation,
                                          reduceMotion: reduceMotion,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : _panelMotion(
                                  right,
                                  routeAnimation,
                                  reduceMotion: reduceMotion,
                                ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackdrop(Animation<double>? routeAnimation) {
    final animation = routeAnimation;
    if (animation == null || !motionEnabled(context)) {
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: ColoredBox(color: Colors.black.withValues(alpha: .62)),
      );
    }
    final dimProgress = animation.drive(
      CurveTween(curve: const Interval(0, .68, curve: Curves.easeOut)),
    );
    return AnimatedBuilder(
      animation: dimProgress,
      builder: (context, child) {
        final progress = dimProgress.value;
        return BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 10 * progress,
            sigmaY: 10 * progress,
          ),
          child: ColoredBox(
            color: Colors.black.withValues(alpha: .62 * progress),
          ),
        );
      },
    );
  }

  Widget _postPanel(Animation<double>? routeAnimation) {
    final progress = routeAnimation?.drive(
      CurveTween(curve: const Interval(0, .88, curve: Curves.easeOutCubic)),
    );
    // On a surface of its own: the post's colours follow the theme, so over
    // the dark backdrop it could not be read in light mode.
    final post = Material(
      key: const ValueKey('explore-thread-post-panel'),
      color: LuxeColors.bg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: widget.source.buildPost(context, () => _focus.requestFocus()),
      ),
    );
    if (progress == null || !motionEnabled(context)) {
      return post;
    }
    return FadeTransition(
      opacity: progress,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(-.04, 0),
          end: Offset.zero,
        ).animate(progress),
        child: post,
      ),
    );
  }

  Widget _panelMotion(
    Widget panel,
    Animation<double>? routeAnimation, {
    required bool reduceMotion,
  }) {
    if (routeAnimation == null || reduceMotion) return panel;
    final progress = routeAnimation.drive(
      CurveTween(
        curve: const Interval(.13, 1, curve: Curves.easeOutCubic),
      ),
    );
    return FadeTransition(
      opacity: progress,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(.05, 0),
          end: Offset.zero,
        ).animate(progress),
        child: panel,
      ),
    );
  }

  Widget _panel({required bool isWide}) {
    final l10n = context.l10n;
    final commentCount = _comments?.length ?? widget.source.initialCount;
    return Material(
      key: const ValueKey('explore-thread-sheet'),
      color: LuxeColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: isWide
            ? const BorderRadiusDirectional.horizontal(
                end: Radius.circular(22),
              )
            : BorderRadius.zero,
        side: BorderSide(color: LuxeColors.hair),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 72,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 14, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.exploreReplyCount(commentCount),
                      key: const ValueKey('explore-thread-title'),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: LuxeColors.text,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('explore-thread-close'),
                    tooltip:
                        MaterialLocalizations.of(context).closeButtonTooltip,
                    onPressed: _close,
                    icon: const Icon(BootstrapIcons.x_lg, size: 18),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: LuxeColors.hair),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
            child: Row(
              children: [
                _sortChip(
                  label: l10n.exploreSortTop,
                  selected: _sortByTop,
                  onTap: () => setState(() => _sortByTop = true),
                ),
                const SizedBox(width: 8),
                _sortChip(
                  label: l10n.exploreSortNewest,
                  selected: !_sortByTop,
                  onTap: () => setState(() => _sortByTop = false),
                ),
              ],
            ),
          ),
          Expanded(child: _threadContent()),
          Divider(height: 1, color: LuxeColors.hair),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommentComposer(
                    mentionFriends: _mentionFriends,
                    controller: _input,
                    focusNode: _focus,
                    sending: _sending || _loading,
                    onSend: _send,
                    replyingTo: _replyTo?.authorName,
                    onCancelReply: _cancelReply,
                    hintText: l10n.exploreWriteReply,
                    disableEmptySend: true,
                    sendEnabledColor: LuxeColors.accent,
                    sendButtonKey: const ValueKey('explore-thread-send'),
                  ),
                  if (_sendFailed)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        l10n.reviewCommentFailed,
                        style: TextStyle(
                          color: AppColors.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sortChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: !motionEnabled(context)
            ? Duration.zero
            : const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? LuxeColors.accent.withValues(alpha: .16) : null,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? LuxeColors.accent : LuxeColors.hair,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? LuxeColors.accent : LuxeColors.muted,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  void _close() => Navigator.of(context).maybePop();

  Widget _threadContent() {
    final l10n = context.l10n;
    if (_loading) {
      return const ShimmerLoading(LoadingShape.rows);
    }
    final comments = _comments;
    if (comments == null) {
      if (isGlassLook(context)) {
        return CalmEmpty(
          text: l10n.reviewCommentsFailed,
          action: l10n.homeSectionErrorRetry,
          onAction: _loadComments,
        );
      }
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.reviewCommentsFailed,
              style: TextStyle(color: LuxeColors.muted),
            ),
            TextButton(
              onPressed: _loadComments,
              child: Text(l10n.homeSectionErrorRetry),
            ),
          ],
        ),
      );
    }
    if (comments.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.exploreNoRepliesYet,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: LuxeColors.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.exploreBeFirstRespond,
                textAlign: TextAlign.center,
                style: TextStyle(color: LuxeColors.muted, height: 1.5),
              ),
            ],
          ),
        ),
      );
    }
    final ordered = [...comments]..sort(_compareComments);
    return SingleChildScrollView(
      controller: _commentsScroll,
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 88),
      child: CommentThread(
        comments: ordered,
        onReply: _startReply,
        onEdit: _editComment,
        onDelete: _deleteComment,
        onVote: widget.source.canVote ? _voteComment : null,
        showReviewStance: widget.source.showReviewStance,
        animateReplies: true,
      ),
    );
  }

  int _compareComments(TakeComment a, TakeComment b) {
    if (a.id == _latestPostedCommentId) return 1;
    if (b.id == _latestPostedCommentId) return -1;
    if (_sortByTop) {
      final aScore = a.votesOf(TopicVote.like);
      final bScore = b.votesOf(TopicVote.like);
      final byScore = bScore.compareTo(aScore);
      if (byScore != 0) return byScore;
    }
    final aDate = a.createdAt;
    final bDate = b.createdAt;
    if (aDate == null) return bDate == null ? 0 : 1;
    if (bDate == null) return -1;
    return bDate.compareTo(aDate);
  }
}
