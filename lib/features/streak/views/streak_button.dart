import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/l10n_context.dart';
import '../../../core/motion.dart';
import '../../../core/theme/home_look.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import '../bloc/streak_cubit.dart';
import '../data/streak.dart';
import 'popcorn/popcorn_bucket.dart';
import 'popcorn/popcorn_painter.dart';
import 'streak_page.dart';
import 'streak_parts.dart';

BucketMood _moodOf(StreakState state) =>
    state.shaky ? BucketMood.shaky : BucketMood.calm;

/// The bucket in the bar of a phone. Nothing until it is known, for guests and
/// where the server has none.
class StreakButton extends StatelessWidget {
  const StreakButton({super.key});

  @override
  Widget build(BuildContext context) {
    final state = StreakCubit.watch(context);
    final streak = state?.streak;
    if (state == null || streak == null) return const SizedBox.shrink();
    return CalmTap(
      key: const ValueKey('streak-button'),
      onTap: () => unawaited(showStreak(context)),
      radius: 22,
      label: streakSpoken(context.l10n, state),
      builder: (context, hovered) => SizedBox(
        height: 44,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          // The bar stays as high as it is, however large the text.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: StreakBadge(
              days: streak.days,
              height: 25,
              fontSize: 16,
              mood: _moodOf(state),
              // Grey until today is in.
              color: streak.today ? HomeLook.ink : HomeLook.muted,
            ),
          ),
        ),
      ),
    );
  }
}

/// The bucket in the panel of a wide window: with the number and what it needs
/// today, or small where the panel has [labels] but little room, or none.
class StreakTile extends StatelessWidget {
  const StreakTile({super.key, required this.labels, this.roomy = true});

  final bool labels;
  final bool roomy;

  @override
  Widget build(BuildContext context) {
    final state = StreakCubit.watch(context);
    final streak = state?.streak;
    if (state == null || streak == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ground = dark
        ? const [Color(0xFF4A2022), Color(0xFF2A1719)]
        : const [Color(0xFFFFE3A6), Color(0xFFFFF3D9)];
    final large = labels && roomy;
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: CalmTap(
        key: const ValueKey('streak-tile'),
        onTap: () => unawaited(showStreak(context)),
        radius: 22,
        label: streakSpoken(l10n, state),
        tooltip: labels ? null : l10n.streakTitle,
        builder: (context, hovered) => AnimatedContainer(
          duration: calmMotion(HomeLook.hover),
          height: large ? 108 : (labels ? 52 : 74),
          padding: EdgeInsetsDirectional.fromSTEB(
              labels ? 10 : 0, 0, labels ? 14 : 0, 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                for (final color in ground)
                  hovered
                      ? Color.alphaBlend(
                          PopcornColors.butter.withValues(alpha: .1), color)
                      : color,
              ],
            ),
          ),
          child: large
              ? _large(context, state, streak)
              : labels
                  ? Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: StreakBadge(
                        days: streak.days,
                        height: 30,
                        fontSize: 18,
                        mood: _moodOf(state),
                      ),
                    )
                  : _narrow(state, streak),
        ),
      ),
    );
  }

  Widget _large(BuildContext context, StreakState state, Streak streak) {
    final l10n = context.l10n;
    final words = streakWords(l10n, state);
    return Row(
      children: [
        PopcornBucket(
          level: streak.level,
          height: 70,
          size: const Size(78, 100),
          margin: 10,
          mood: _moodOf(state),
          waiting: !streak.today && !state.shaky && streak.spilled == null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (streak.days > 0) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    TurningNumber(
                      streak.days,
                      style: HomeLook.text(30,
                          weight: FontWeight.w600,
                          color: HomeLook.ink,
                          height: 1.1,
                          tracking: -.03),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.streakInARow(streak.days),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HomeLook.text(13,
                            weight: FontWeight.w500, color: HomeLook.ink),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
              ],
              Text(
                streak.today
                    ? l10n.streakSafe
                    : state.shaky || streak.days == 0
                        ? words.title
                        : l10n.streakNotYet,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: HomeLook.text(13,
                    weight: state.shaky ? FontWeight.w500 : FontWeight.w400,
                    color: state.shaky ? HomeLook.ink : HomeLook.body,
                    height: 1.3),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _narrow(StreakState state, Streak streak) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          PopcornBucket(
            level: streak.level,
            height: 32,
            size: const Size(36, 42),
            margin: 1,
            small: true,
            grounded: false,
            mood: _moodOf(state),
          ),
          if (streak.days > 0) ...[
            const SizedBox(height: 3),
            TurningNumber(
              streak.days,
              style: HomeLook.text(14,
                  weight: FontWeight.w600, color: HomeLook.ink, height: 1.2),
            ),
          ],
        ],
      );
}
