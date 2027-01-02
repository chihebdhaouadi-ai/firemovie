import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../core/widgets/ios_glass.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/avatar_frame.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../film_reviews/data/api_review_repository.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../film_reviews/domain/film_reaction.dart';
import '../../../film_reviews/domain/movie_review_summary.dart';
import '../../../film_reviews/domain/take.dart';
import '../../../film_reviews/presentation/reaction_labels.dart';
import '../../../film_reviews/presentation/open_take.dart';
import '../../../home/views/widgets/take_summary_card.dart' show absoluteApiUrl;
import '../../../profile/views/profile_screen.dart';
import '../../data/friend_story_seen_store.dart';
import 'overview_panel.dart';

class FriendActivity extends StatefulWidget {
  const FriendActivity({
    super.key,
    required this.movieId,
    this.repository,
    this.embedded = false,
    this.seenStore,
  });

  final String movieId;
  final ReviewRepository? repository;

  /// True when the caller draws the title and card around it (film page).
  final bool embedded;

  /// Remembers which friends were opened; the device store by default.
  final FriendStorySeenStore? seenStore;

  @override
  State<FriendActivity> createState() => _FriendActivityState();
}

class _FriendActivityState extends State<FriendActivity> {
  late final ReviewRepository _repository =
      widget.repository ?? ApiReviewRepository();
  late final Future<List<FriendFilmActivity>> _future =
      _repository.fetchFriendActivity(widget.movieId);
  late final FriendStorySeenStore _seenStore =
      widget.seenStore ?? const PrefsFriendStorySeenStore();
  Set<String> _seen = const {};

  @override
  void initState() {
    super.initState();
    _seenStore.load().then((seen) {
      if (mounted) setState(() => _seen = seen);
    });
  }

  String _keyFor(FriendStoryGroup friend) =>
      friendStoryKey(widget.movieId, friend.userId, friend.updatedAt);

  void _open(FriendStoryGroup activity) {
    final key = _keyFor(activity);
    if (activity.hasTake && !_seen.contains(key)) {
      setState(() => _seen = {..._seen, key});
      _seenStore.markSeen(key);
    }
    final takeId = activity.takeId;
    if (takeId != null) {
      // Takes open on the same page as topics.
      openFilmTake(
        context,
        widget.movieId,
        takeId,
        reviews: widget.repository,
      );
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ProfileScreen(userId: activity.userId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final body = FutureBuilder<List<FriendFilmActivity>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return LinearProgressIndicator(
            color: AppColors.accentGlow,
            backgroundColor: AppColors.surfaceRaised,
          );
        }
        if (snapshot.hasError) {
          return Text(
            l10n.findDetailsErrorTitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
            ),
          );
        }
        // One bubble per friend, however many feelings they picked.
        final items = FriendStoryGroup.group(
          snapshot.data ?? const <FriendFilmActivity>[],
        );
        if (items.isEmpty) return const _NoFriendActivity();
        // Like stories: a row of friends, unseen ones ringed.
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) SizedBox(width: tokens.spaceMd),
                FriendStory(
                  friend: items[i],
                  seen: _seen.contains(_keyFor(items[i])),
                  onTap: () => _open(items[i]),
                ),
              ],
            ],
          ),
        );
      },
    );
    if (widget.embedded) return body;

    return OverviewPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.overviewActivityTitle,
            style: theme.textTheme.titleSmall?.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: tokens.spaceMd),
          body,
        ],
      ),
    );
  }
}

/// Empty state: a people icon beside the message.
class _NoFriendActivity extends StatelessWidget {
  const _NoFriendActivity();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: tokens.minTouchTarget,
          height: tokens.minTouchTarget,
          decoration: BoxDecoration(
            color: LuxeColors.surface2,
            shape: BoxShape.circle,
          ),
          child: Icon(
            BootstrapIcons.people,
            size: 22,
            color: LuxeColors.muted,
          ),
        ),
        SizedBox(width: tokens.spaceMd),
        Expanded(
          child: Text(
            context.l10n.overviewNoFriendActivity,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: LuxeColors.muted,
            ),
          ),
        ),
      ],
    );
  }
}

/// One friend's activity on a film, merged from the server's rows (one row
/// per feeling): their feelings in order, latest change and their take.
class FriendStoryGroup {
  const FriendStoryGroup({
    required this.userId,
    required this.username,
    required this.feelings,
    required this.updatedAt,
    this.avatarUrl,
    this.takeId,
  });

  final int userId;
  final String username;
  final String? avatarUrl;

  /// Up to three feelings, each once.
  final List<FilmReaction> feelings;
  final DateTime updatedAt;
  final int? takeId;

  /// Whether the friend wrote a take on the film (not only feelings).
  bool get hasTake => takeId != null;

  /// Merges [items] into one entry per friend, most recent friend first.
  static List<FriendStoryGroup> group(List<FriendFilmActivity> items) {
    final byUser = <int, List<FriendFilmActivity>>{};
    for (final item in items) {
      byUser.putIfAbsent(item.userId, () => []).add(item);
    }
    final groups = [
      for (final rows in byUser.values)
        FriendStoryGroup(
          userId: rows.first.userId,
          username: rows.first.username,
          avatarUrl: rows
              .map((row) => row.avatarUrl)
              .firstWhere((url) => url != null, orElse: () => null),
          feelings: {for (final row in rows) row.reaction}
              .take(MovieReviewSummary.maxFeelings)
              .toList(growable: false),
          updatedAt: rows
              .map((row) => row.updatedAt)
              .reduce((a, b) => a.isAfter(b) ? a : b),
          takeId: rows
              .map((row) => row.takeId)
              .firstWhere((id) => id != null, orElse: () => null),
        ),
    ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return groups;
  }
}

/// One friend as a story bubble: their picture with their name under it. Who
/// wrote a take has a small quotation mark on the picture, and a ring around it
/// until the take is opened. What they felt is said on hovering and to screen
/// readers.
class FriendStory extends StatelessWidget {
  const FriendStory({
    super.key,
    required this.friend,
    required this.seen,
    required this.onTap,
  });

  final FriendStoryGroup friend;
  final bool seen;
  final VoidCallback onTap;

  /// Room for the frame's ornaments around the photo.
  static const _box = 84.0;
  static const _photo = 64.0;

  /// The mark is a third of the photo, as the system's are.
  static const _mark = 22.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Only a shared take is something new to open.
    final fresh = friend.hasTake && !seen;
    final felt = friend.feelings
        .map((reaction) => reactionLabel(l10n, reaction))
        .join(', ');
    return CalmTap(
      onTap: onTap,
      radius: 16,
      label: fresh
          ? l10n.overviewFriendStoryNew(friend.username, felt)
          : l10n.overviewFriendStorySeen(friend.username, felt),
      tooltip: felt.isEmpty ? null : felt,
      builder: (context, hovered) => SizedBox(
        width: _box + 4,
        child: Column(
          children: [
            SizedBox.square(
              dimension: _box,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  AvatarFrame(
                    size: _photo,
                    avatarUrl: absoluteApiUrl(friend.avatarUrl),
                    initial: friend.username,
                    backgroundColor: LuxeColors.surface2,
                    ringWidth: fresh ? 2.5 : 0,
                    ringColor: HomeLook.accent,
                  ),
                  if (friend.hasTake)
                    PositionedDirectional(
                      // On the photo's own edge, towards its lower end.
                      end: (_box - _photo) / 2 - 4,
                      bottom: (_box - _photo) / 2 - 2,
                      child: _WroteMark(
                        size: _mark,
                        // Wide pages have the row on a card.
                        ground: isGlassRoomy(context)
                            ? HomeLook.card
                            : HomeLook.background,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              friend.username,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: HomeLook.text(13,
                  weight: fresh ? FontWeight.w600 : FontWeight.w500,
                  color: hovered ? HomeLook.ink : HomeLook.accent,
                  height: 1.3),
            ),
          ],
        ),
      ),
    );
  }
}

/// On the photo of a friend who wrote about the film: a speech bubble with
/// words in it, cut out of the photo by a ring of the ground's own colour.
class _WroteMark extends StatelessWidget {
  const _WroteMark({required this.size, required this.ground});

  final double size;

  /// What the photo lies on.
  final Color ground;

  @override
  Widget build(BuildContext context) => Container(
        key: const ValueKey('friend-wrote-mark'),
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: HomeLook.accent,
          border: Border.all(
              color: ground,
              width: 2,
              strokeAlign: BorderSide.strokeAlignOutside),
        ),
        child: Icon(
          CupertinoIcons.text_bubble_fill,
          size: size * .56,
          color: HomeLook.onAccent,
        ),
      );
}
