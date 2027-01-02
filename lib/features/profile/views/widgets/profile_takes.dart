import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/show_spoilers.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/theme/post_look.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../film_reviews/domain/take_tag.dart';
import '../../../film_reviews/presentation/reaction_labels.dart'
    show topicTagLabel;
import '../../../film_reviews/presentation/widgets/post_tag.dart';
import '../../../home/data/home_models.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/calm_poster.dart' as wall;
import '../../../home/views/widgets/calm/calm_posts.dart'
    show CalmPortrait, CalmPoster, FeelingChips, hasFilm, openPost, subjectName;
import '../../../home/views/widgets/take_summary_card.dart'
    show absoluteApiUrl, relativeTakeTime;
import '../../data/profile_stats.dart' show takeReactions;

/// Someone's takes and topics: their words, with the film they are about
/// beside them. Two columns with the room for them.
class ProfileTakes extends StatelessWidget {
  const ProfileTakes({
    super.key,
    required this.items,
    required this.reviews,
    this.showAuthor = false,
    this.onClosed,
  });

  final List<FeedItem> items;
  final ReviewRepository reviews;

  /// Names the writer, where they are not all the same person's.
  final bool showAuthor;

  /// After one that was opened is closed again.
  final VoidCallback? onClosed;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 760 ? 2 : 1;
          Widget card(int index) => _TakeCard(
                key: ValueKey('profile-take-${items[index].take.id}'),
                item: items[index],
                reviews: reviews,
                showAuthor: showAuthor,
                narrow: constraints.maxWidth / columns < 480,
                onClosed: onClosed,
              );
          // Two by two, read across, newest first.
          if (isGlassLook(context)) {
            const gap = 16.0;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < items.length; i += columns) ...[
                  if (i > 0) const SizedBox(height: gap),
                  // Cards beside each other are as tall as the taller one.
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var k = i; k < i + columns; k++) ...[
                          if (k > i) const SizedBox(width: gap),
                          Expanded(
                            child: k < items.length
                                ? card(k)
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i += columns) ...[
                if (i > 0)
                  Divider(height: 1, thickness: 1, color: PostLook.divider),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var k = i; k < i + columns; k++) ...[
                      if (k > i) const SizedBox(width: 48),
                      Expanded(
                        child: k < items.length
                            ? card(k)
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          );
        },
      );
}

/// A take or a topic as Explore shows it, with a few lines of its words: what
/// it is and when, then the film with what was thought of it. The film is on
/// the left of a take and on the right of a topic.
class _TakeCard extends StatelessWidget {
  const _TakeCard({
    super.key,
    required this.item,
    required this.reviews,
    required this.showAuthor,
    required this.narrow,
    this.onClosed,
  });

  final FeedItem item;
  final ReviewRepository reviews;
  final bool showAuthor;

  /// Too little room for the words beside the film.
  final bool narrow;
  final VoidCallback? onClosed;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: ShowSpoilers.current,
        builder: (context, showSpoilers, _) => PostTextSize(
          // Under the same width as in Explore the words go under the film.
          child: Builder(
            builder: (context) =>
                _card(context, showSpoilers: showSpoilers, narrow: narrow),
          ),
        ),
      );

  /// The film's cover or the person's photo; null for a post about neither.
  Widget? _picture() {
    final take = item.take;
    if (take.person case final person?) {
      return CalmPortrait(
        person: person,
        width: PostLook.posterWidth,
        height: PostLook.posterHeight,
      );
    }
    if (hasFilm(item)) {
      return CalmPoster(film: item.film, width: PostLook.posterWidth);
    }
    final image = absoluteApiUrl(take.imageUrl);
    if (image == null) return null;
    return SizedBox(
      width: PostLook.posterWidth,
      height: PostLook.posterHeight,
      child:
          wall.CalmPoster(title: '', url: image, radius: PostLook.posterRadius),
    );
  }

  Widget _card(
    BuildContext context, {
    required bool showSpoilers,
    required bool narrow,
  }) {
    final l10n = context.l10n;
    final take = item.take;
    final isTake = take.tag == TakeTag.review;
    final covered = take.spoiler && !take.isMine && !showSpoilers;
    final title = take.title.trim();
    final body = take.body.trim();
    final subject = subjectName(item);
    final hearts = takeReactions(take);
    final picture = _picture();
    Widget text(String text, TextStyle style, {int lines = 4}) => Text(
          text,
          maxLines: lines,
          overflow: TextOverflow.ellipsis,
          style: style,
        );

    final said = covered
        ? text(l10n.spoilerAlert, PostLook.body)
        : isTake
            ? text(body.isEmpty ? title : body, PostLook.review)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (title.isNotEmpty) text(title, PostLook.title, lines: 3),
                  if (body.isNotEmpty)
                    // A few words without a title are one themselves.
                    text(
                        body,
                        title.isEmpty && body.length <= 140
                            ? PostLook.title
                            : PostLook.body),
                ],
              );
    final feelings = take.authorFeelings;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (subject.isNotEmpty)
          text(subject, isTake ? PostLook.title : PostLook.label, lines: 2),
        if (feelings.isNotEmpty) ...[
          const SizedBox(height: 10),
          FeelingChips(feelings),
        ],
        if (!isTake || !narrow) ...[
          if (subject.isNotEmpty) SizedBox(height: isTake ? 12 : 4),
          said,
        ],
      ],
    );
    return CalmTap(
      onTap: () => unawaited(
          openPost(context, item, reviews).then((_) => onClosed?.call())),
      radius: isGlassLook(context) ? 24 : 12,
      builder: (context, hovered) => _onGround(
        context,
        hovered: hovered,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (showAuthor) Text(take.authorName, style: PostLook.name),
                PostTag(topicTagLabel(l10n, take.tag)),
                if (take.createdAt case final at?)
                  Text(relativeTakeTime(context, at), style: PostLook.detail),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (picture != null && isTake) ...[
                  picture,
                  const SizedBox(width: PostLook.posterGap),
                ],
                Expanded(child: words),
                if (picture != null && !isTake) ...[
                  const SizedBox(width: PostLook.posterGap),
                  picture,
                ],
              ],
            ),
            // Phones: a take's words get the whole width, under the film.
            if (isTake && narrow) ...[const SizedBox(height: 14), said],
            if (hearts > 0 || take.commentCount > 0) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 14,
                runSpacing: 4,
                children: [
                  if (hearts > 0)
                    _fact(BootstrapIcons.heart, '$hearts',
                        l10n.profileStatsReactionCount(hearts)),
                  if (take.commentCount > 0)
                    _fact(BootstrapIcons.chat, '${take.commentCount}',
                        l10n.homeReplies(take.commentCount)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// A card, as posts are on Explore; Android parts them with lines.
  Widget _onGround(
    BuildContext context, {
    required bool hovered,
    required Widget child,
  }) =>
      isGlassLook(context)
          ? AnimatedContainer(
              duration: calmMotion(HomeLook.hover),
              padding: EdgeInsets.all(isGlassPhone(context) ? 16 : 22),
              decoration: BoxDecoration(
                color: hovered ? HomeLook.cardHover : HomeLook.card,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: HomeLook.line),
              ),
              child: child,
            )
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: child,
            );

  Widget _fact(IconData icon, String count, String label) => Semantics(
        label: label,
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: HomeLook.muted),
            const SizedBox(width: 5),
            Text(count, style: HomeLook.text(13, color: HomeLook.muted)),
          ],
        ),
      );
}
