import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:image_picker/image_picker.dart';

import '../../../../about/views/widgets/about_layout.dart';
import '../../../../../core/l10n_context.dart';
import '../../../../../core/layout/window_size.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/show_talking.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../film_reviews/data/review_repository.dart';
import '../../../../film_reviews/domain/take.dart';
import '../../../../film_reviews/domain/take_tag.dart';
import '../../../../film_reviews/presentation/widgets/take_heart.dart'
    show heartCount;
import '../../../data/home_models.dart';
import '../take_summary_card.dart' show TakeAvatar, relativeTakeTime;
import 'calm_controls.dart';
import 'calm_posts.dart';
import '../../../../../core/widgets/ios_glass.dart';
import 'holiday_card.dart';

/// What the wide shell hands to Explore: the composer it opens from the top
/// bar, and the ways in for guests.
class ExploreShell {
  const ExploreShell({
    this.composing = false,
    this.onCompose,
    this.name,
    this.avatarUrl,
    this.onCloseComposer,
    this.pickVideo,
    this.guest = false,
    this.onJoin,
    this.onSignIn,
    this.posted = 0,
    this.people,
  });

  /// People to follow, beside the feed on wide windows; members only.
  final Widget? people;

  /// Goes up with every post written on its own page (phones), so the feed
  /// shows it from the top.
  final int posted;

  final bool composing;

  /// Opens the topic form from the line above the posts; no line without it.
  final VoidCallback? onCompose;

  /// The viewer, for the picture on that line.
  final String? name;
  final String? avatarUrl;
  final VoidCallback? onCloseComposer;

  /// Overrides the composer's video picker, for tests.
  final Future<XFile?> Function()? pickVideo;

  /// Guests get a short welcome above the posts.
  final bool guest;
  final VoidCallback? onJoin;
  final VoidCallback? onSignIn;
}

/// The quiet column beside Explore: what people are talking about, who to
/// follow, and links to Pro and the about pages.
class ExploreSide extends StatelessWidget {
  const ExploreSide({
    super.key,
    required this.reviews,
    this.recent = const [],
    this.people,
  });

  final Widget? people;

  final ReviewRepository reviews;

  /// The newest posts in the feed beside it.
  final List<FeedItem> recent;

  static const width = PageWidth.side;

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
    // Titles and words stand in line; what lies under the mouse reaches past.
    return Column(
      key: const ValueKey('explore-side'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (talks.isNotEmpty)
          ValueListenableBuilder<bool>(
            valueListenable: ShowTalking.current,
            builder: (context, open, _) => _SideSection(
              title: l10n.homePeopleTalking,
              open: open,
              onToggle: () => unawaited(ShowTalking.select(!open)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final item in talks)
                    _Talking(item: item, reviews: reviews),
                ],
              ),
            ),
          ),
        if (people case final people?) people,
        SizedBox(height: isGlassLook(context) ? 18 : 28),
        if (!isGlassLook(context)) ...[
          Divider(height: 1, color: HomeLook.line),
          const SizedBox(height: 10),
        ],
        const AboutLinks(oneLine: true),
      ],
    );
  }
}

/// What BFilm is, in two lines, with the ways in. Quiet, so the
/// posts stay the loudest thing on the page.
class GuestWelcome extends StatelessWidget {
  const GuestWelcome({super.key, this.onJoin, this.onSignIn, this.today});

  /// For tests; Christmas has its own look.
  final DateTime? today;

  final VoidCallback? onJoin;
  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (HolidayCard.inSeason(today ?? DateTime.now())) {
      return HolidayCard(
        key: const ValueKey('guest-welcome'),
        title: l10n.guestIntroTitle,
        body: l10n.guestIntroBody,
        actions: [
          HolidayPill(
            key: const ValueKey('guest-join'),
            text: l10n.authCreateAccount,
            strong: true,
            onTap: onJoin,
          ),
          // Phones have it at the top of the page.
          if (onSignIn != null)
            HolidayPill(
              key: const ValueKey('guest-sign-in'),
              text: l10n.authSignIn,
              onTap: onSignIn,
            ),
          HolidayPill(
            key: const ValueKey('guest-new-here'),
            text: l10n.aboutNewHere,
            onTap: () => AboutPage.newHere.open(context),
          ),
        ],
      );
    }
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

/// One part of the column: on a ground of its own in the glass look, open on
/// the page on Android.
class SideGroup extends StatelessWidget {
  const SideGroup({super.key, required this.child, this.above = 0});

  final Widget child;

  /// Room over it where it has no ground.
  final double above;

  static const _pad = 20.0;

  @override
  Widget build(BuildContext context) {
    if (!isGlassLook(context)) {
      return Padding(padding: EdgeInsets.only(top: above), child: child);
    }
    return Padding(
      padding: EdgeInsets.only(top: above > 0 ? 16 : 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: HomeLook.card,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: HomeLook.line),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_pad, 18, _pad, 12),
          child: child,
        ),
      ),
    );
  }
}

/// Lets [child] reach 12 past both sides of the column.
class SideBleed extends StatelessWidget {
  const SideBleed({super.key, required this.child});

  final Widget child;

  static const reach = 12.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => OverflowBox(
          fit: OverflowBoxFit.deferToChild,
          minWidth: constraints.maxWidth + 2 * reach,
          maxWidth: constraints.maxWidth + 2 * reach,
          child: child,
        ),
      );
}

/// A titled part of the column that can be put away; its title stays, with
/// the way to bring it back.
class _SideSection extends StatelessWidget {
  const _SideSection({
    required this.title,
    required this.open,
    required this.onToggle,
    required this.child,
  });

  final String title;
  final bool open;
  final VoidCallback onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final action = open ? l10n.sideHide : l10n.sideShow;
    return SideGroup(
        child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                  header: true, child: Text(title, style: HomeLook.sideTitle)),
            ),
            CalmTap(
              key: const ValueKey('side-talking-toggle'),
              onTap: onToggle,
              radius: 8,
              label: '$action, $title',
              builder: (context, hovered) => Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(10, 4, 0, 4),
                child: Text(action,
                    style: HomeLook.text(13,
                        color: hovered ? HomeLook.ink : HomeLook.muted)),
              ),
            ),
          ],
        ),
        if (open) ...[
          const SizedBox(height: 8),
          CalmReveal(child: child),
        ],
      ],
    ));
  }
}

/// One lively discussion in the side column: who started it, its words, then
/// its likes and replies.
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
    return SideBleed(
        child: CalmTap(
      onTap: () => openPost(context, item, reviews),
      builder: (context, hovered) => AnimatedContainer(
        duration: calmMotion(HomeLook.hover),
        padding: const EdgeInsets.symmetric(
            horizontal: SideBleed.reach, vertical: 10),
        decoration: BoxDecoration(
          color: hovered
              ? HomeLook.hovered
              : HomeLook.hovered.withValues(alpha: 0),
          borderRadius: BorderRadius.circular(16),
        ),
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
              // Under the section's title in weight as well as in place.
              style: HomeLook.text(15, color: HomeLook.ink, height: 1.4),
            ),
            const SizedBox(height: 7),
            Wrap(
              spacing: 14,
              children: [
                if (likes > 0)
                  _fact(BootstrapIcons.heart, l10n.takeHeartCount(likes)),
                _fact(BootstrapIcons.chat, l10n.homeReplies(take.commentCount)),
              ],
            ),
          ],
        ),
      ),
    ));
  }

  Widget _fact(IconData icon, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: HomeLook.muted),
          const SizedBox(width: 6),
          Text(text, style: HomeLook.text(13, color: HomeLook.muted)),
        ],
      );
}
