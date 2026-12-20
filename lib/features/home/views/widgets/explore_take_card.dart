import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../film_reviews/data/take_actions_repository.dart';
import '../../../film_reviews/domain/take.dart';
import '../../../film_reviews/domain/take_tag.dart';
import '../../../film_reviews/domain/topic_vote.dart';
import '../../../film_reviews/domain/take_skin.dart';
import '../../../film_reviews/presentation/reaction_labels.dart';
import '../../../film_reviews/presentation/widgets/take_actions.dart';
import '../../../film_reviews/presentation/widgets/take_skin_background.dart';
import '../../../profile/views/profile_screen.dart';
import '../../../social/data/social_repository.dart';
import '../../data/home_models.dart';
import 'explore_action_row.dart';
import 'film_tile.dart';
import 'take_summary_card.dart';

/// Side gutter of every post.
const double _gutter = 16;

/// Author avatar size; the thread rail runs down from its centre.
const double _avatarSize = 40;

/// Space between the avatar column and the text column.
const double _columnGap = 12;

/// Space above the author row.
const double _topPad = 16;

/// Where the text column starts, measured from the post's edge.
const double _contentStart = _gutter + _avatarSize + _columnGap;

/// Poster frame of a take: wider than tall, like a feed photo.
const double _posterAspect = 16 / 10;

/// Tallest a poster gets. On a phone the 16:10 frame stays under it; on a
/// wide column the poster becomes a banner instead of filling the screen.
const double _posterMaxHeight = 300;

/// Agree / disagree colours of the hot-take bar. The palette has no role for
/// them, so they stay one-off themed values.
Color get _agreeGreen =>
    themed(const Color(0xFF4AA66D), const Color(0xFF276B40));
Color get _disagreeRed =>
    themed(const Color(0xFFC75050), const Color(0xFFA83A3A));

TextStyle get _mutedSmall => TextStyle(color: LuxeColors.muted, fontSize: 13);

/// One post in the Explore feed, laid out as a thread: the author's avatar
/// on the left, the text, pills and media in the column beside it, then the
/// [ExploreActionRow] and the reply previews, joined to the avatar by a
/// rail. Takes and scenes show the poster as a rounded photo; questions,
/// conversations and hot takes show their film as a pill; polls show their
/// option bars. Posts are flat and split by hairlines drawn by the list.
class ExploreTakeCard extends StatefulWidget {
  const ExploreTakeCard({
    super.key,
    required this.item,
    required this.repository,
    required this.onOpenThread,
    this.threadRevision = 0,
    this.showReplyPreview = true,
    this.overlayForegroundColor,
    this.actions,
    this.social,
    this.onRemoved,
  });

  final FeedItem item;

  /// Called when the viewer deleted this post from its ⋮ menu.
  final VoidCallback? onRemoved;
  final ReviewRepository repository;

  /// Opens the replies sheet.
  final VoidCallback onOpenThread;

  /// Bumped after the replies sheet closes so the preview reloads.
  final int threadRevision;
  final bool showReplyPreview;

  /// Foreground color for metadata and actions painted over a dark overlay.
  final Color? overlayForegroundColor;

  /// Where shares go; the real API when left out.
  final TakeActionsRepository? actions;

  /// Where the friends list for sharing comes from.
  final SocialRepository? social;

  @override
  State<ExploreTakeCard> createState() => _ExploreTakeCardState();
}

class _ExploreTakeCardState extends State<ExploreTakeCard> {
  late Future<List<TakeComment>> _comments =
      widget.repository.fetchComments(widget.item.take.id);

  /// The take as shown. Hearts, saves and poll votes change it here.
  late Take _take = widget.item.take;

  /// Spoiler posts hide their text until the reader taps. Not persisted.
  bool _spoilerRevealed = false;

  @override
  void didUpdateWidget(ExploreTakeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item != widget.item) {
      _take = widget.item.take;
    }
    if (oldWidget.item.take.id != widget.item.take.id ||
        oldWidget.threadRevision != widget.threadRevision) {
      _comments = widget.repository.fetchComments(widget.item.take.id);
    }
  }

  void _revealSpoiler() => setState(() => _spoilerRevealed = true);

  /// Moves the viewer's poll choice to [optionId]. The bars move at once and
  /// go back if the server rejects the vote. Choosing again does nothing.
  Future<void> _votePoll(int optionId) async {
    final current = _take;
    if (current.myPollOptionId == optionId) return;
    final optimistic = current.withPollVote(optionId);
    setState(() => _take = optimistic);
    try {
      final updated = await widget.repository.setPollVote(current.id, optionId);
      // Ignore the answer if the viewer has since picked another option.
      if (!mounted || _take.myPollOptionId != optionId) return;
      setState(() => _take = updated);
    } catch (_) {
      if (!mounted) return;
      if (identical(_take, optimistic)) {
        setState(() => _take = current);
      }
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(context.l10n.reviewVoteFailed)),
      );
    }
  }

  TakeComment? _mostVoted(List<TakeComment> comments, TopicVote vote) {
    TakeComment? best;
    var bestCount = 0;
    for (final comment in comments) {
      final count = comment.votesOf(vote);
      if (count > bestCount) {
        best = comment;
        bestCount = count;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<TakeComment>>(
      future: _comments,
      builder: (context, snapshot) {
        final comments = snapshot.data ?? const <TakeComment>[];
        final take = _take;
        final replyCount =
            snapshot.hasData ? comments.length : take.commentCount;
        final topLevel = [
          for (final comment in comments)
            if (comment.parentId == null) comment,
        ];
        final post = _PostData(
          take: take,
          film: widget.item.film,
          topLevel: topLevel,
          replyCount: replyCount,
        );
        return switch (take.tag) {
          TakeTag.review || TakeTag.scene => _posterPost(context, post),
          TakeTag.question => _questionPost(context, post),
          TakeTag.poll => _pollPost(context, post),
          TakeTag.discussion => _conversationPost(context, post),
          TakeTag.hotTake => _hotTakePost(context, post),
        };
      },
    );
  }

  /// The thread frame every post type shares: the author's avatar on the
  /// left, everything else in the column beside it, the action row under
  /// that and the reply previews last. When there are replies to preview, a
  /// line runs down from the avatar to them.
  Widget _thread(
    BuildContext context,
    _PostData post, {
    required String kind,
    required List<Widget> content,
    List<Widget> replies = const [],
    bool hasReply = false,
  }) {
    final take = post.take;
    final createdAt = take.createdAt;
    return _Post(
      takeId: take.id,
      children: [
        Stack(
          children: [
            if (widget.showReplyPreview && hasReply)
              PositionedDirectional(
                start: _gutter + _avatarSize / 2 - 1,
                top: _topPad + _avatarSize + 6,
                bottom: 0,
                child: Container(
                  key: const ValueKey('explore-reply-rail'),
                  width: 2,
                  decoration: BoxDecoration(
                    color: LuxeColors.hair,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                      _gutter, _topPad, _gutter, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ProfileLink(
                        key: Key('explore-author-avatar-${take.id}'),
                        name: take.authorName,
                        userId: take.authorId,
                        mine: take.isMine,
                        child: TakeAvatar(
                          name: take.authorName,
                          url: take.authorAvatarUrl,
                          frame: take.authorFrame,
                          size: _avatarSize,
                        ),
                      ),
                      const SizedBox(width: _columnGap),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _ThreadHeader(
                              name: take.authorName,
                              userId: take.authorId,
                              mine: take.isMine,
                              kind: kind,
                              foregroundColor: widget.overlayForegroundColor,
                              time: createdAt == null
                                  ? null
                                  : relativeTakeTime(context, createdAt),
                              menu: SizedBox(
                                width: 32,
                                height: 32,
                                child: TakeTopActions(
                                  key: ValueKey('explore-menu-${take.id}'),
                                  take: take,
                                  vertical: true,
                                  iconColor: widget.overlayForegroundColor,
                                  actions: widget.actions,
                                  social: widget.social,
                                  reviews: widget.repository,
                                  onSaved: (updated) =>
                                      setState(() => _take = updated),
                                  onEdited: (updated) =>
                                      setState(() => _take = updated),
                                  onDeleted: () => widget.onRemoved?.call(),
                                ),
                              ),
                            ),
                            ...content,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                      _contentStart - 6, 0, _gutter - 6, 0),
                  child: ExploreActionRow(
                    take: take,
                    commentCount: post.replyCount,
                    reviews: widget.repository,
                    actions: widget.actions,
                    social: widget.social,
                    foregroundColor: widget.overlayForegroundColor,
                    onComment: widget.onOpenThread,
                    onChanged: (updated) => setState(() => _take = updated),
                  ),
                ),
              ],
            ),
          ],
        ),
        if (widget.showReplyPreview)
          Padding(
            padding:
                const EdgeInsetsDirectional.fromSTEB(_gutter, 0, _gutter, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: replies,
            ),
          ),
      ],
    );
  }

  Widget _spoiler(Widget child) => _SpoilerVeil(
        hidden: _take.spoiler && !_spoilerRevealed,
        onReveal: _revealSpoiler,
        child: child,
      );

  /// The post's headline (topics only, when it has one) and its own text,
  /// folded to a few lines with "See more", drawn on the skin its author
  /// picked.
  Widget _body(Take take, {bool topic = false}) {
    final title = take.title.trim();
    final body = take.body.trim();
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: body.isEmpty ? 0 : 6),
            child: Text(
              title,
              key: ValueKey('explore-title-${take.id}'),
              style: TextStyle(
                color: LuxeColors.text,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          ),
        if (body.isNotEmpty)
          _ExpandableText(
            key: ValueKey('explore-body-${take.id}'),
            text: body,
            maxLines: topic ? 4 : 5,
            style: TextStyle(
              color: LuxeColors.text,
              fontSize: 16,
              fontWeight:
                  topic && title.isEmpty ? FontWeight.w500 : FontWeight.w400,
              height: 1.4,
            ),
          ),
      ],
    );
    final skinned = take.skin == TakeSkin.normal
        ? text
        : Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 2),
            child: TakeSkinBackground(
              key: ValueKey('explore-skin-${take.id}'),
              skin: take.skin,
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              borderRadius: const BorderRadius.all(Radius.circular(16)),
              child: SizedBox(width: double.infinity, child: text),
            ),
          );
    return _spoiler(skinned);
  }

  /// The film as a soft pill under a text-led post.
  List<Widget> _filmPill(Film film) => film.displayTitle.trim().isEmpty
      // Polls and questions can be about no film in particular.
      ? const []
      : [
          const SizedBox(height: 12),
          _FilmPill(film: film),
        ];

  /// The first reply beside the rail, or an invitation to reply.
  List<Widget> _replies(_PostData post) {
    final preview = post.preview;
    if (preview == null) {
      return [
        _ReplyInvite(
          text:
              '${context.l10n.exploreNoRepliesYet} · ${context.l10n.exploreBeFirstRespond}',
          onTap: widget.onOpenThread,
        ),
      ];
    }
    return [
      _ThreadReply(comment: preview, onTap: widget.onOpenThread),
      _ReplyInvite(
        text: context.l10n.exploreViewReplies(post.replyCount),
        onTap: widget.onOpenThread,
        strong: true,
      ),
    ];
  }

  /// Takes and scenes: the text first, then the poster as a rounded photo
  /// with the film's title and a badge.
  Widget _posterPost(BuildContext context, _PostData post) {
    final l10n = context.l10n;
    final take = post.take;
    final isScene = take.tag == TakeTag.scene;
    final reaction = take.reaction;
    // Text only: the reaction emoji has no glyph in the bundled fonts.
    final badge = isScene
        ? l10n.topicTagScene
        : reaction == null
            ? topicTagLabel(l10n, take.tag)
            : reactionLabel(l10n, reaction);
    return _thread(
      context,
      post,
      kind: isScene ? l10n.topicTagScene : l10n.topicTagReview,
      hasReply: post.preview != null,
      content: [
        const SizedBox(height: 8),
        _CoverPost(
          film: post.film,
          badge: badge,
          text: [
            if (take.body.trim().isNotEmpty || take.title.trim().isNotEmpty)
              _body(take),
            if (isScene && (take.scene.isNotEmpty || take.timecode.isNotEmpty))
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (take.scene.isNotEmpty)
                      _InfoPill(icon: BootstrapIcons.film, text: take.scene),
                    if (take.timecode.isNotEmpty)
                      _InfoPill(
                          icon: BootstrapIcons.clock, text: take.timecode),
                  ],
                ),
              ),
          ],
        ),
      ],
      replies: _replies(post),
    );
  }

  /// Questions: the question, the film, then the first reply.
  Widget _questionPost(BuildContext context, _PostData post) => _thread(
        context,
        post,
        kind: context.l10n.topicTagQuestion,
        hasReply: post.preview != null,
        content: [
          _body(post.take, topic: true),
          ..._filmPill(post.film),
        ],
        replies: _replies(post),
      );

  /// Polls: option bars filled by vote share, the viewer's vote outlined.
  Widget _pollPost(BuildContext context, _PostData post) {
    final l10n = context.l10n;
    final take = post.take;
    final total = take.totalPollVotes;
    final voted = take.myPollOptionId != null;
    return _thread(
      context,
      post,
      kind: l10n.topicTagPoll,
      content: [
        _body(take, topic: true),
        ..._filmPill(post.film),
        const SizedBox(height: 6),
        for (final option in take.pollOptions)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: _PollOption(
              key: ValueKey('explore-poll-option-${option.id}'),
              label: option.label,
              share: total == 0 ? 0 : option.votes / total,
              showShare: voted,
              selected: take.myPollOptionId == option.id,
              onTap: () => _votePoll(option.id),
            ),
          ),
        const SizedBox(height: 10),
        Text(
          '${l10n.pollVoteCount(total)} · '
          '${voted ? l10n.exploreThanksVoting : l10n.pollVoteHint}',
          style: _mutedSmall,
        ),
      ],
    );
  }

  /// Conversations: the opening line, the film, then the first reply.
  Widget _conversationPost(BuildContext context, _PostData post) => _thread(
        context,
        post,
        kind: context.l10n.topicTagDiscussion,
        hasReply: post.preview != null,
        content: [
          _body(post.take, topic: true),
          ..._filmPill(post.film),
        ],
        replies: _replies(post),
      );

  /// Hot takes: the claim, the agree / disagree split from topic votes, and
  /// the best reply on each side.
  Widget _hotTakePost(BuildContext context, _PostData post) {
    final l10n = context.l10n;
    final take = post.take;
    final likes = take.topicVotesOf(TopicVote.like);
    final dislikes = take.topicVotesOf(TopicVote.dislike);
    final total = likes + dislikes;
    final fresh = total == 0;
    final agree = fresh ? 50 : (likes * 100 / total).round();
    final bestLiked = _mostVoted(post.topLevel, TopicVote.like);
    final bestDisliked = _mostVoted(post.topLevel, TopicVote.dislike);
    Widget side(TakeComment? best, String label) => best == null
        ? _ReplyInvite(
            text: '$label · ${l10n.exploreBeFirstArgue(label)}',
            onTap: widget.onOpenThread,
          )
        : _ThreadReply(comment: best, label: label, onTap: widget.onOpenThread);
    return _thread(
      context,
      post,
      kind: l10n.topicTagHotTake,
      hasReply: bestLiked != null || bestDisliked != null,
      content: [
        _body(take, topic: true),
        ..._filmPill(post.film),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: SizedBox(
            height: 8,
            child: Row(
              children: fresh
                  ? [Expanded(child: ColoredBox(color: LuxeColors.surface2))]
                  : [
                      Expanded(
                        flex: agree.clamp(1, 99).toInt(),
                        child: ColoredBox(color: _agreeGreen),
                      ),
                      Expanded(
                        flex: (100 - agree).clamp(1, 99).toInt(),
                        child: ColoredBox(color: _disagreeRed),
                      ),
                    ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: fresh
              ? [
                  Flexible(
                    child: Text(
                      l10n.exploreNoVotesYet,
                      style: _mutedSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ]
              : [
                  // Long translations shrink instead of pushing past the edge.
                  Flexible(
                    child: Text(
                      l10n.exploreAgreePercent(agree),
                      style: _mutedSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n.exploreDisagreePercent(100 - agree),
                      style: _mutedSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
        ),
      ],
      replies: [
        side(bestLiked, l10n.exploreFor),
        side(bestDisliked, l10n.exploreAgainst),
      ],
    );
  }
}

/// What every post layout reads, worked out once per build.
class _PostData {
  const _PostData({
    required this.take,
    required this.film,
    required this.topLevel,
    required this.replyCount,
  });

  final Take take;
  final Film film;
  final List<TakeComment> topLevel;
  final int replyCount;

  /// The reply to preview: the first with text, since a photo-only reply
  /// would show as an empty line.
  TakeComment? get preview {
    for (final comment in topLevel) {
      if (comment.body.trim().isNotEmpty) return comment;
    }
    return topLevel.isEmpty ? null : topLevel.first;
  }
}

/// The flat post frame: no card, no shadow, just the column.
class _Post extends StatelessWidget {
  const _Post({required this.takeId, required this.children});

  final int takeId;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: ValueKey('explore-post-$takeId'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }
}

/// "name · [Question] · 3d", level with the avatar's middle.
class _ThreadHeader extends StatelessWidget {
  const _ThreadHeader({
    required this.name,
    required this.userId,
    required this.mine,
    required this.kind,
    this.foregroundColor,
    this.time,
    this.menu,
  });

  final String name;

  /// The author, whose profile the name opens.
  final int userId;
  final bool mine;
  final String kind;
  final Color? foregroundColor;
  final String? time;

  /// The post's ⋮ options, pinned to the end of the row.
  final Widget? menu;

  @override
  Widget build(BuildContext context) {
    final time = this.time;
    final mutedForeground =
        foregroundColor?.withValues(alpha: .78) ?? LuxeColors.muted;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _avatarSize),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: _ProfileLink(
                    name: name,
                    userId: userId,
                    mine: mine,
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: foregroundColor ?? LuxeColors.text,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: foregroundColor?.withValues(alpha: .35) ??
                          LuxeColors.hair,
                    ),
                  ),
                  child: Text(
                    kind,
                    maxLines: 1,
                    style: TextStyle(
                      color: mutedForeground,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .4,
                    ),
                  ),
                ),
                if (time != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    '·',
                    style: _mutedSmall.copyWith(color: mutedForeground),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      time,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _mutedSmall.copyWith(color: mutedForeground),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (menu case final menu?) menu,
        ],
      ),
    );
  }
}

/// Text cut to [maxLines] with a "See more" link that opens it in place.
class _ExpandableText extends StatefulWidget {
  const _ExpandableText({
    super.key,
    required this.text,
    required this.maxLines,
    required this.style,
  });

  final String text;
  final int maxLines;
  final TextStyle style;

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    if (_expanded) return Text(widget.text, style: widget.style);
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(
            text: widget.text,
            style: DefaultTextStyle.of(context).style.merge(widget.style),
          ),
          maxLines: widget.maxLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();
        final text = Text(
          widget.text,
          maxLines: widget.maxLines,
          overflow: TextOverflow.ellipsis,
          style: widget.style,
        );
        if (!overflows) return text;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            text,
            Semantics(
              button: true,
              child: InkWell(
                onTap: () => setState(() => _expanded = true),
                borderRadius: BorderRadius.circular(6),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 32),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: 1,
                    child: Text(
                      context.l10n.topicSeeMore,
                      style: TextStyle(
                        color: LuxeColors.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The film's poster as a rounded photo inside the text column, with a
/// dark gradient, the title at the bottom and the badge in the top corner.
class _MediaPoster extends StatelessWidget {
  const _MediaPoster({required this.film, required this.badge});

  final Film film;
  final String badge;

  @override
  Widget build(BuildContext context) {
    final scrim = AppPalette.current.scrim;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = math.min(width / _posterAspect, _posterMaxHeight);
        return ClipRRect(
          key: const ValueKey('explore-post-poster'),
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                FilmPoster(
                  film: film,
                  width: width,
                  height: height,
                  radius: 0,
                  // A banner crop keeps the upper part of the poster, where
                  // faces and titles usually are.
                  alignment: const Alignment(0, -0.35),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [.45, 1],
                      colors: [scrim.withValues(alpha: 0), scrim],
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 10,
                  end: 10,
                  child: _Badge(label: badge),
                ),
                PositionedDirectional(
                  start: 14,
                  end: 14,
                  bottom: 12,
                  child: Text(
                    film.displayTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          // Light text on the scrim in both themes.
                          color: AppPalette.dark.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Takes and scenes: the text on a panel of its own, then the cover as its
/// own rounded card ([_MediaPoster]). The panel's background is the part of
/// the same poster just above the cover's crop, blurred and tinted toward
/// the card so the words stay readable: the picture seems to carry on above
/// the cover, out of focus.
class _CoverPost extends StatelessWidget {
  const _CoverPost({
    required this.film,
    required this.badge,
    required this.text,
  });

  final Film film;
  final String badge;
  final List<Widget> text;

  /// A poster's height for its width (2:3).
  static const _posterRatio = 3 / 2;

  /// Where the banner crop sits in the poster, as in [_MediaPoster].
  static const _cropAlignment = -0.35;

  /// Space between the text panel and the cover card.
  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return _MediaPoster(film: film, badge: badge);
    final tint = AppPalette.current.background;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final clear = math.min(width / _posterAspect, _posterMaxHeight);
        final full = width * _posterRatio;
        // Where the cover's crop starts in the poster; the panel shows what
        // is just above it.
        final cropTop =
            math.max(0.0, (full - clear) * (1 + _cropAlignment) / 2);
        final blur = ImageFilter.blur(sigmaX: 18, sigmaY: 18);
        return Column(
          key: const ValueKey('explore-post-cover'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              key: const ValueKey('explore-post-text-panel'),
              borderRadius: BorderRadius.circular(14),
              child: Stack(
                children: [
                  // Fallback under everything: the poster stretched over the
                  // panel, so a tall text never runs past the picture.
                  Positioned.fill(
                    child: ExcludeSemantics(
                      child: ImageFiltered(
                        imageFilter: blur,
                        child: FilmPoster(
                          film: film,
                          width: width,
                          height: full,
                          radius: 0,
                          alignment: Alignment.topCenter,
                        ),
                      ),
                    ),
                  ),
                  // The poster lined up so the panel's bottom edge meets
                  // the top of the cover's crop, less the gap.
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: -(full - math.max(0.0, cropTop - _gap)),
                    height: full,
                    child: ExcludeSemantics(
                      child: ImageFiltered(
                        imageFilter: blur,
                        child: FilmPoster(
                          film: film,
                          width: width,
                          height: full,
                          radius: 0,
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            tint.withValues(alpha: .74),
                            tint.withValues(alpha: .5),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: text,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: _gap),
            _MediaPoster(film: film, badge: badge),
          ],
        );
      },
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 200),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: LuxeColors.bg.withValues(alpha: .92),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: LuxeColors.text,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// The film a text-led post is about: a soft pill with a tiny poster.
class _FilmPill extends StatelessWidget {
  const _FilmPill({required this.film});

  final Film film;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(5, 5, 14, 5),
      decoration: BoxDecoration(
        color: LuxeColors.surface,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipOval(
            child: FilmPoster(film: film, width: 26, height: 26, radius: 0),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              film.displayTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: LuxeColors.text,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A scene's name or timecode as a soft pill with an icon.
class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: LuxeColors.surface,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Icon(icon, size: 13, color: LuxeColors.muted),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: LuxeColors.text,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One reply under the post: its avatar on the rail, the reply beside it.
class _ThreadReply extends StatelessWidget {
  const _ThreadReply({required this.comment, required this.onTap, this.label});

  final TakeComment comment;
  final VoidCallback onTap;

  /// Shown before the author's name, e.g. "For".
  final String? label;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: _avatarSize,
                child: Center(
                  child: _ProfileLink(
                    name: comment.authorName,
                    userId: comment.authorId,
                    mine: comment.isMine,
                    child: TakeAvatar(
                      name: comment.authorName,
                      url: comment.authorAvatarUrl,
                      frame: comment.authorFrame,
                      size: 32,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: _columnGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ProfileLink(
                      name: comment.authorName,
                      userId: comment.authorId,
                      mine: comment.isMine,
                      child: Text(
                        label == null
                            ? comment.authorName
                            : '$label · ${comment.authorName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: LuxeColors.text,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      comment.body,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: LuxeColors.text,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A muted line in the reply column: "View all 3 replies", or an invitation
/// to reply when there is nothing to preview.
class _ReplyInvite extends StatelessWidget {
  const _ReplyInvite({
    required this.text,
    required this.onTap,
    this.strong = false,
  });

  final String text;
  final VoidCallback onTap;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: _contentStart - _gutter),
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                text,
                style: TextStyle(
                  color: LuxeColors.muted,
                  fontSize: strong ? 14 : 13,
                  fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Blurs [child] behind a "Spoiler · Tap to reveal" veil until tapped.
class _SpoilerVeil extends StatelessWidget {
  const _SpoilerVeil({
    required this.hidden,
    required this.onReveal,
    required this.child,
  });

  final bool hidden;
  final VoidCallback onReveal;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!hidden) return child;
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: '${l10n.topicSpoilerLabel}, ${l10n.exploreSpoilerReveal}',
      // The tap area is excluded below; keep its action for screen readers.
      onTap: onReveal,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onReveal,
        child: Stack(
          children: [
            ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
              child: child,
            ),
            Positioned.fill(
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: LuxeColors.surface,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '${l10n.topicSpoilerLabel} · ${l10n.exploreSpoilerReveal}',
                    style: TextStyle(
                      color: LuxeColors.text,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PollOption extends StatelessWidget {
  const _PollOption({
    super.key,
    required this.label,
    required this.share,
    required this.showShare,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final double share;
  final bool showShare;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final percent = (share * 100).round();
    final highlight = AppColors.reactionCount;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: LuxeColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: selected
              ? BorderSide(color: highlight, width: 1.5)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedFractionallySizedBox(
                    duration: motionDuration(
                        context, const Duration(milliseconds: 500)),
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: showShare ? share.clamp(0.0, 1.0) : 0,
                    child: ColoredBox(
                      color: highlight.withValues(alpha: .18),
                    ),
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              TextStyle(color: LuxeColors.text, fontSize: 15),
                        ),
                      ),
                      if (showShare) ...[
                        const SizedBox(width: 8),
                        Text(
                          '$percent%',
                          style: TextStyle(
                            color: LuxeColors.text,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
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
}

/// Opens [userId]'s profile: yours when [mine]. On wide windows it opens in
/// the centre column, since this sits inside it.
void _openProfile(BuildContext context,
    {required int userId, required bool mine}) {
  Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => ProfileScreen(userId: mine ? null : userId),
    ),
  );
}

/// An author's photo or name that opens their profile. A link cursor on the
/// web; one button with their name for screen readers.
class _ProfileLink extends StatelessWidget {
  const _ProfileLink({
    super.key,
    required this.name,
    required this.userId,
    required this.mine,
    required this.child,
  });

  final String name;
  final int userId;
  final bool mine;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    void open() => _openProfile(context, userId: userId, mine: mine);
    return Semantics(
      button: true,
      label: context.l10n.exploreOpenProfile(name),
      excludeSemantics: true,
      onTap: open,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: open,
          child: child,
        ),
      ),
    );
  }
}
