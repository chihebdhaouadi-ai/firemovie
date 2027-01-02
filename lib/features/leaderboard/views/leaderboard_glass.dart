import 'package:flutter/material.dart';

import '../../../core/ios_motion.dart';
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/motion.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/glass_segments.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/ios_parts.dart';
import '../../home/views/widgets/calm/titled_page.dart';
import '../../home/views/widgets/take_summary_card.dart' show TakeAvatar;
import '../data/leaderboard_models.dart';

/// The leaderboard in the glass look: the first three on cards of their
/// metal, and everyone on one ground under them.
class LeaderboardGlass extends StatelessWidget {
  const LeaderboardGlass({
    super.key,
    required this.period,
    required this.board,
    required this.loading,
    required this.failed,
    required this.onPeriod,
    required this.onRetry,
    required this.onOpen,
    required this.onHow,
    required this.count,
  });

  final LeaderboardPeriod period;

  /// The last one read, of whatever period.
  final LeaderboardBoard? board;
  final bool loading;
  final bool failed;
  final ValueChanged<LeaderboardPeriod> onPeriod;
  final VoidCallback onRetry;
  final ValueChanged<int> onOpen;
  final VoidCallback onHow;

  /// Writes a large number.
  final String Function(int value) count;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final board = this.board;
    final phone = isGlassPhone(context);
    return TitledPage(
      title: l10n.leaderboardTitle,
      subtitle: l10n.leaderboardSubtitle,
      maxWidth: PageWidth.main,
      actions: [
        CalmPill(
          text: l10n.leaderboardHowItWorks,
          tone: phone ? CalmPillTone.plain : CalmPillTone.soft,
          onTap: onHow,
        ),
      ],
      slivers: [
        SliverToBoxAdapter(
          child: Align(
            alignment:
                phone ? Alignment.center : AlignmentDirectional.centerStart,
            child: GlassSegments<LeaderboardPeriod>(
              values: LeaderboardPeriod.values,
              selected: period,
              label: (period) => switch (period) {
                LeaderboardPeriod.week => l10n.leaderboardPeriodWeek,
                LeaderboardPeriod.month => l10n.leaderboardPeriodMonth,
                LeaderboardPeriod.all => l10n.leaderboardPeriodAll,
              },
              onSelected: onPeriod,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 28)),
        if (board == null)
          if (failed)
            TitledPageNote(
              child: Center(
                child: CalmEmpty(
                  text: l10n.leaderboardLoadFailed,
                  action: l10n.leaderboardRetry,
                  onAction: onRetry,
                ),
              ),
            )
          else
            const SliverToBoxAdapter(child: ShimmerLoading(LoadingShape.rows))
        else if (board.entries.isEmpty)
          TitledPageNote(
              child: Center(child: CalmEmpty(text: l10n.leaderboardEmpty)))
        else
          SliverToBoxAdapter(
            child: AnimatedOpacity(
              duration: motionDuration(context, HomeLook.open),
              opacity: loading ? .5 : 1,
              child: _ranks(context, board),
            ),
          ),
      ],
    );
  }

  Widget _ranks(BuildContext context, LeaderboardBoard board) {
    final me = board.me;
    final outside = me != null &&
        me.rank != null &&
        !board.entries.any((entry) => entry.userId == me.userId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Podium(
          key: ValueKey(board.period),
          entries: board.entries.take(3).toList(),
          onOpen: onOpen,
          count: count,
        ),
        const SizedBox(height: 28),
        IosGroup(
          indent: 116,
          children: [
            for (final entry in board.entries)
              _Rank(
                entry: entry,
                isMe: entry.userId == me?.userId,
                onTap: () => onOpen(entry.userId),
                count: count,
              ),
          ],
        ),
        if (outside) ...[
          const SizedBox(height: 14),
          IosGroup(
            children: [
              _Rank(
                entry: me,
                isMe: true,
                onTap: () => onOpen(me.userId),
                count: count,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// The first three: the first in the middle and highest.
class _Podium extends StatelessWidget {
  const _Podium({
    super.key,
    required this.entries,
    required this.onOpen,
    required this.count,
  });

  final List<LeaderboardEntry> entries;
  final ValueChanged<int> onOpen;
  final String Function(int value) count;

  /// Second, first, third: their place among [entries], their metal and how
  /// much higher they stand.
  static const _slots = [
    (at: 1, metal: Color(0xFFC9D1DB), up: 26.0),
    (at: 0, metal: Color(0xFFF5C23A), up: 58.0),
    (at: 2, metal: Color(0xFFD08A56), up: 0.0),
  ];

  @override
  Widget build(BuildContext context) {
    final phone = isGlassPhone(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (index, slot) in _slots.indexed) ...[
          if (index > 0) SizedBox(width: phone ? 8 : 16),
          Expanded(
            child: slot.at >= entries.length
                ? const SizedBox.shrink()
                : IosAppear(
                    // The third comes first, the winner last.
                    index: const [1, 2, 0][index] * 2,
                    rise: 40,
                    child: _card(context, entries[slot.at], slot.at + 1,
                        slot.metal, slot.up,
                        phone: phone),
                  ),
          ),
        ],
      ],
    );
  }

  Widget _card(BuildContext context, LeaderboardEntry entry, int rank,
      Color metal, double up,
      {required bool phone}) {
    final face = (phone ? 60.0 : 96.0) + (rank == 1 ? 14 : 0);
    return CalmTap(
      onTap: () => onOpen(entry.userId),
      radius: 28,
      builder: (context, hovered) => CalmLift(
        lifted: hovered,
        radius: 28,
        by: 1.03,
        child: Container(
          padding:
              EdgeInsets.fromLTRB(phone ? 8 : 18, 22, phone ? 8 : 18, 20 + up),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: HomeLook.line),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.alphaBlend(metal.withValues(alpha: .3), HomeLook.card),
                HomeLook.card,
              ],
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: metal),
                child: Text('$rank',
                    style: HomeLook.text(15,
                        weight: FontWeight.w600,
                        color: const Color(0xFF17181C))),
              ),
              const SizedBox(height: 14),
              TakeAvatar(
                  name: entry.username, url: entry.avatarUrl, size: face),
              const SizedBox(height: 14),
              Text(
                entry.username,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: HomeLook.text(phone ? 14 : 17,
                    weight: FontWeight.w600, color: HomeLook.ink),
              ),
              const SizedBox(height: 4),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: entry.reactions.toDouble()),
                duration:
                    motionDuration(context, const Duration(milliseconds: 1100)),
                curve: IosMotion.smooth,
                builder: (context, value, _) => Text.rich(
                  TextSpan(
                    text: count(value.round()),
                    style: TextStyle(
                        fontWeight: FontWeight.w600, color: HomeLook.ink),
                    children: [
                      TextSpan(
                        text:
                            ' ${context.l10n.leaderboardReactionsWord(entry.reactions)}',
                        style: TextStyle(
                            fontWeight: FontWeight.w400, color: HomeLook.muted),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: HomeLook.text(phone ? 13 : 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Rank extends StatelessWidget {
  const _Rank({
    required this.entry,
    required this.isMe,
    required this.onTap,
    required this.count,
  });

  final LeaderboardEntry entry;
  final bool isMe;
  final VoidCallback onTap;
  final String Function(int value) count;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CalmTap(
      onTap: onTap,
      radius: 0,
      sinks: false,
      builder: (context, hovered) => Container(
        // Yourself, found at once.
        color: isMe
            ? HomeLook.accent.withValues(alpha: hovered ? .2 : .13)
            : hovered
                ? HomeLook.fill
                : null,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 38,
              child: Text(
                (entry.rank ?? 0).toString().padLeft(2, '0'),
                style: HomeLook.text(15,
                    weight: FontWeight.w500, color: HomeLook.muted),
              ),
            ),
            TakeAvatar(name: entry.username, url: entry.avatarUrl, size: 44),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isMe
                        ? '${entry.username} ${l10n.leaderboardYouSuffix}'
                        : entry.username,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HomeLook.text(16,
                        weight: FontWeight.w500, color: HomeLook.ink),
                  ),
                  Text(l10n.leaderboardReviewsCount(entry.reviews),
                      style: HomeLook.text(13, color: HomeLook.muted)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(count(entry.reactions),
                    style: HomeLook.text(17,
                        weight: FontWeight.w600, color: HomeLook.accent)),
                Text(l10n.leaderboardReactionsWord(entry.reactions),
                    style: HomeLook.text(12, color: HomeLook.muted)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
