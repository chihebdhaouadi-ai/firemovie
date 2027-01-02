import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/app_toast.dart';
import '../../../../leaderboard/data/leaderboard_models.dart';
import '../../../../leaderboard/data/leaderboard_repository.dart';
import '../../../../profile/views/profile_screen.dart';
import '../../../../social/data/social_repository.dart';
import '../take_summary_card.dart' show TakeAvatar;
import 'calm_controls.dart';
import 'explore_side.dart' show SideBleed, SideGroup;

/// The people whose takes are liked most and whom the viewer does not follow
/// yet, each with Follow. Nothing at all when there is nobody to suggest.
class WhoToFollow extends StatefulWidget {
  const WhoToFollow({super.key, required this.social, this.board});

  final SocialRepository social;

  /// Who is liked most; the real board when left out.
  final Future<LeaderboardBoard> Function()? board;

  static const _shown = 3;

  @override
  State<WhoToFollow> createState() => _WhoToFollowState();
}

class _WhoToFollowState extends State<WhoToFollow> {
  List<LeaderboardEntry> _people = const [];

  /// Followed from here. They stay in the list, so it can be taken back.
  final _following = <int>{};

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final (board, known) = await (
        (widget.board ??
            () => LeaderboardRepository().fetch(LeaderboardPeriod.all))(),
        widget.social.connections(),
      ).wait;
      final skip = {
        board.me?.userId,
        for (final user in known.following) user.id,
        for (final user in known.friends) user.id,
      };
      if (!mounted) return;
      setState(() => _people = board.entries
          .where((entry) => !skip.contains(entry.userId))
          .take(WhoToFollow._shown)
          .toList(growable: false));
    } catch (_) {
      // The column reads fine without it.
    }
  }

  Future<void> _toggle(int id) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final failed = context.l10n.friendActionFailed;
    final follow = !_following.contains(id);
    void show(bool on) =>
        setState(() => on ? _following.add(id) : _following.remove(id));
    show(follow);
    try {
      await (follow ? widget.social.follow(id) : widget.social.unfollow(id));
    } catch (_) {
      if (mounted) show(!follow);
      messenger?.toastFailed(failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_people.isEmpty) return const SizedBox.shrink();
    return SideGroup(
      above: 32,
      child: Column(
        key: const ValueKey('who-to-follow'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(context.l10n.whoToFollow, style: HomeLook.sideTitle),
          ),
          const SizedBox(height: 8),
          for (final person in _people) _row(context, person),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, LeaderboardEntry person) {
    final l10n = context.l10n;
    final on = _following.contains(person.userId);
    // The ground reaches past the text, which stays in line with the titles.
    return SideBleed(
      child: CalmTap(
        key: ValueKey('follow-person-${person.userId}'),
        onTap: () => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => ProfileScreen(userId: person.userId),
          ),
        ),
        builder: (context, hovered) => AnimatedContainer(
          duration: calmMotion(HomeLook.hover),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: hovered
                ? HomeLook.hovered
                : HomeLook.hovered.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              TakeAvatar(
                  name: person.username, url: person.avatarUrl, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      person.username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HomeLook.text(15,
                          weight: FontWeight.w500, color: HomeLook.ink),
                    ),
                    Text(
                      [
                        if (person.watched case final films?)
                          l10n.listFilmCount(films),
                        l10n.leaderboardReviewsCount(person.reviews),
                      ].join(', '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HomeLook.text(13, color: HomeLook.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _FollowButton(
                key: ValueKey('follow-${person.userId}'),
                on: on,
                onTap: () => unawaited(_toggle(person.userId)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FollowButton extends StatelessWidget {
  const _FollowButton({super.key, required this.on, required this.onTap});

  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CalmTap(
      onTap: onTap,
      radius: 18,
      selected: on,
      builder: (context, hovered) => AnimatedContainer(
        duration: calmMotion(HomeLook.hover),
        height: 34,
        constraints: const BoxConstraints(maxWidth: 132),
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: on
              ? HomeLook.ink.withValues(alpha: 0)
              : HomeLook.ink.withValues(alpha: hovered ? .86 : 1),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: on ? HomeLook.line : HomeLook.ink.withValues(alpha: 0)),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            on ? l10n.followOn : l10n.profileFollow,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: HomeLook.text(14,
                weight: FontWeight.w500,
                color: on ? HomeLook.ink : HomeLook.background),
          ),
        ),
      ),
    );
  }
}
