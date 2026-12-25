import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../about/views/widgets/about_layout.dart';
import '../../../../../core/l10n_context.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../film_reviews/data/review_repository.dart';
import '../../../../film_reviews/domain/take.dart';
import '../../../../film_reviews/domain/take_tag.dart';
import '../../../../film_reviews/presentation/widgets/take_heart.dart'
    show heartColor, heartCount;
import '../../../../stories/data/friend_story.dart';
import '../../../../stories/views/story_circles.dart';
import '../../../data/home_models.dart';
import '../take_summary_card.dart' show TakeAvatar, relativeTakeTime;
import 'calm_controls.dart';
import 'calm_posts.dart';

/// What the wide shell hands to Explore: the composer it opens from the top
/// bar, friends' stories, and the ways in for guests.
class ExploreShell {
  const ExploreShell({
    this.composing = false,
    this.onCloseComposer,
    this.onNewList,
    this.pickVideo,
    this.stories = const [],
    this.isStorySeen,
    this.onOpenStory,
    this.guest = false,
    this.onJoin,
    this.onSignIn,
    this.posted = 0,
  });

  /// Goes up with every post written on its own page (phones), so the feed
  /// shows it from the top.
  final int posted;

  final bool composing;
  final VoidCallback? onCloseComposer;

  final VoidCallback? onNewList;

  /// Overrides the composer's video picker, for tests.
  final Future<XFile?> Function()? pickVideo;
  final List<FriendStory> stories;
  final bool Function(FriendStory story)? isStorySeen;
  final ValueChanged<int>? onOpenStory;

  /// Guests get a short welcome above the posts.
  final bool guest;
  final VoidCallback? onJoin;
  final VoidCallback? onSignIn;
}

/// The quiet column beside Explore: friends' stories, what people are
/// talking about, the next film on the viewer's watchlist and a Pro link.
class ExploreSide extends StatelessWidget {
  const ExploreSide({
    super.key,
    required this.reviews,
    this.shell = const ExploreShell(),
    this.recent = const [],
  });

  final ReviewRepository reviews;
  final ExploreShell shell;

  /// The newest posts in the feed beside it.
  final List<FeedItem> recent;

  static const width = 264.0;

  /// The most answered recent topics that give nothing away.
  static List<FeedItem> talking(List<FeedItem> recent) => ([
        for (final item in recent)
          if (item.take.commentCount > 0 &&
              !item.take.spoiler &&
              item.take.tag != TakeTag.review &&
              item.take.tag != TakeTag.poll)
            item,
      ]..sort((a, b) => b.take.commentCount.compareTo(a.take.commentCount)))
          .take(3)
          .toList();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final talks = talking(recent);
    final sections = [
      if (shell.stories.isNotEmpty)
        _SideSection(
          title: l10n.storiesTitle,
          child: ExploreStories(shell: shell),
        ),
      if (talks.isNotEmpty)
        _SideSection(
          title: l10n.homePeopleTalking,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final item in talks) _Talking(item: item, reviews: reviews),
            ],
          ),
        ),
      const AboutLinks(oneLine: true),
    ];
    return Column(
      key: const ValueKey('explore-side'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, section) in sections.indexed) ...[
          if (i > 0) const SizedBox(height: 36),
          section,
        ],
      ],
    );
  }
}

/// Friends' story circles, in the side column or above the feed.
class ExploreStories extends StatelessWidget {
  const ExploreStories({super.key, required this.shell});

  final ExploreShell shell;

  @override
  Widget build(BuildContext context) => StoryStrip(
        stories: shell.stories,
        isSeen: shell.isStorySeen ?? (_) => false,
        onOpen: (index) => shell.onOpenStory?.call(index),
        collapse: 0,
      );
}

/// What BFilm is, in two lines, with the ways in. Quiet, so the
/// posts stay the loudest thing on the page.
class GuestWelcome extends StatelessWidget {
  const GuestWelcome({super.key, this.onJoin, this.onSignIn});

  final VoidCallback? onJoin;
  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      key: const ValueKey('guest-welcome'),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      decoration: BoxDecoration(
        color: HomeLook.soft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Wrap(
        spacing: 24,
        runSpacing: 16,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.guestIntroTitle, style: HomeLook.heading),
                const SizedBox(height: 4),
                Text(l10n.guestIntroBody,
                    style: HomeLook.text(15, height: 1.45)),
              ],
            ),
          ),
          Wrap(
            spacing: 4,
            children: [
              CalmPill(
                key: const ValueKey('guest-join'),
                text: l10n.authCreateAccount,
                tone: CalmPillTone.accent,
                onTap: onJoin,
              ),
              // Phones have it at the top of the page.
              if (onSignIn != null)
                CalmPill(
                  key: const ValueKey('guest-sign-in'),
                  text: l10n.authSignIn,
                  onTap: onSignIn,
                ),
              CalmPill(
                key: const ValueKey('guest-new-here'),
                text: l10n.aboutNewHere,
                onTap: () => AboutPage.newHere.open(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SideSection extends StatelessWidget {
  const _SideSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(title, style: HomeLook.heading)),
          const SizedBox(height: 8),
          child,
        ],
      );
}

/// One lively discussion in the side column: who started it, its words in
/// bold, then its likes and replies.
class _Talking extends StatelessWidget {
  const _Talking({required this.item, required this.reviews});

  final FeedItem item;
  final ReviewRepository reviews;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final Take take = item.take;
    final title = take.title.trim();
    final likes = heartCount(take);
    return CalmTap(
      onTap: () => openPost(context, item, reviews),
      radius: 10,
      builder: (context, hovered) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                TakeAvatar(
                  name: take.authorName,
                  url: take.authorAvatarUrl,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    take.authorName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HomeLook.text(13,
                        weight: FontWeight.w500, color: HomeLook.body),
                  ),
                ),
                if (take.createdAt case final at?) ...[
                  const SizedBox(width: 8),
                  Text(relativeTakeTime(context, at),
                      style: HomeLook.text(13, color: HomeLook.muted)),
                ],
              ],
            ),
            const SizedBox(height: 7),
            Text(
              title.isEmpty ? take.body.trim() : title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: HomeLook.text(16,
                      weight: FontWeight.w700,
                      color: HomeLook.ink,
                      height: 1.35,
                      tracking: -.01)
                  .copyWith(
                      decoration: hovered ? TextDecoration.underline : null),
            ),
            const SizedBox(height: 7),
            Wrap(
              spacing: 14,
              children: [
                if (likes > 0)
                  _fact(BootstrapIcons.heart_fill, heartColor,
                      l10n.takeHeartCount(likes)),
                _fact(BootstrapIcons.chat, HomeLook.muted,
                    l10n.homeReplies(take.commentCount)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _fact(IconData icon, Color color, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 6),
          Text(text, style: HomeLook.text(13, color: HomeLook.muted)),
        ],
      );
}
