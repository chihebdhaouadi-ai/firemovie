import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../film_reviews/data/review_repository.dart';
import '../../../../film_reviews/domain/take.dart';
import '../../../../film_reviews/domain/take_tag.dart';
import '../../../../pro/views/pro_pricing_screen.dart';
import '../../../../stories/data/friend_story.dart';
import '../../../../stories/views/story_circles.dart';
import '../../../bloc/home_bloc.dart';
import '../../../bloc/home_screen_state.dart';
import '../../../data/home_models.dart';
import '../../home_navigation.dart';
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
  });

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

  Film? _nextFilm(BuildContext context) {
    if (context.read<HomeBloc?>() == null) return null;
    return context.select<HomeBloc, Film?>((bloc) => switch (bloc.state) {
          HomeLoaded(:final sections) => switch (sections[HomeList.watchlist]) {
              SectionContent(:final films) => films.firstOrNull,
              _ => null,
            },
          _ => null,
        });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final next = _nextFilm(context);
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
      if (next != null)
        _SideSection(
          title: l10n.homeOnWatchlist,
          child: _NextFilm(film: next),
        ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: CalmTap(
          key: const ValueKey('calm-pro-link'),
          onTap: () => unawaited(openProPricing(context)),
          radius: 8,
          builder: (context, hovered) => ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Align(
              widthFactor: 1,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                l10n.homeAboutPro,
                style: HomeLook.text(13,
                    color: hovered ? HomeLook.ink : HomeLook.muted),
              ),
            ),
          ),
        ),
      ),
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
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CalmPill(
                key: const ValueKey('guest-join'),
                text: l10n.authCreateAccount,
                tone: CalmPillTone.accent,
                onTap: onJoin,
              ),
              const SizedBox(width: 4),
              CalmPill(
                key: const ValueKey('guest-sign-in'),
                text: l10n.authSignIn,
                onTap: onSignIn,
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

/// One lively discussion in the side column: its words and reply count.
class _Talking extends StatelessWidget {
  const _Talking({required this.item, required this.reviews});

  final FeedItem item;
  final ReviewRepository reviews;

  @override
  Widget build(BuildContext context) {
    final Take take = item.take;
    final title = take.title.trim();
    return CalmTap(
      onTap: () => openPost(context, item, reviews),
      radius: 8,
      builder: (context, hovered) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.isEmpty ? take.body.trim() : title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: HomeLook.text(15,
                  height: 1.45, color: hovered ? HomeLook.ink : null),
            ),
            const SizedBox(height: 4),
            Text(
              context.l10n.homeReplies(take.commentCount),
              style: HomeLook.text(13, color: HomeLook.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// The film at the top of the viewer's watchlist; its page says where to
/// watch it.
class _NextFilm extends StatelessWidget {
  const _NextFilm({required this.film});

  final Film film;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          children: [
            CalmPoster(film: film, width: 76),
            const SizedBox(width: 16),
            Expanded(
              child: CalmTap(
                onTap: () => openOverview(context, film),
                radius: 8,
                builder: (context, hovered) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(film.displayTitle,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: HomeLook.text(15,
                            weight: FontWeight.w600,
                            color: HomeLook.ink,
                            height: 1.4)),
                    const SizedBox(height: 4),
                    Text(context.l10n.homeSeeWhereToWatch,
                        style: HomeLook.text(13,
                            color: hovered ? HomeLook.ink : HomeLook.muted)),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}
