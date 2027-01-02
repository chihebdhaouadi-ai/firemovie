import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../core/ios_motion.dart';
import '../../../core/motion.dart';
import '../../../core/theme/home_look.dart';
import '../../../l10n/app_localizations.dart';
import '../bloc/streak_state.dart';
import '../data/streak.dart';
import 'popcorn/popcorn_bucket.dart';
import 'popcorn/popcorn_painter.dart';

/// What the bucket says, in a few words and then in a line.
({String title, String body}) streakWords(
    AppLocalizations l10n, StreakState state) {
  final streak = state.streak!;
  final days = streak.days;
  if (streak.spilled case final spilled?) {
    return (
      title: l10n.streakSpilled,
      body: l10n.streakSpilledBody(spilled.days),
    );
  }
  if (days == 0) return (title: l10n.streakEmpty, body: l10n.streakEmptyBody);
  if (state.shaky) {
    return (title: l10n.streakAtRisk, body: l10n.streakAtRiskBody(days));
  }
  if (!streak.today) {
    return (title: l10n.streakDays(days), body: l10n.streakNotYet);
  }
  return (
    title: l10n.streakDays(days),
    body:
        streak.left == 0 ? l10n.streakSafe : l10n.streakMoreShort(streak.left),
  );
}

/// How it is read out: the number, and whether today is in.
String streakSpoken(AppLocalizations l10n, StreakState state) {
  final words = streakWords(l10n, state);
  return '${l10n.streakTitle}. ${words.title}. ${words.body}';
}

/// A number that turns like a counter when it changes.
class TurningNumber extends StatelessWidget {
  const TurningNumber(this.number, {super.key, required this.style});

  final int number;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => ClipRect(
        child: AnimatedSwitcher(
          duration: motionDuration(context, IosMotion.move),
          switchInCurve: IosMotion.smooth,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, shown) {
            final coming = child.key == ValueKey(number);
            return SlideTransition(
              position: Tween<Offset>(
                begin: Offset(0, coming ? .9 : -.9),
                end: Offset.zero,
              ).animate(shown),
              child: FadeTransition(opacity: shown, child: child),
            );
          },
          child:
              Text('$number', key: ValueKey(number), maxLines: 1, style: style),
        ),
      );
}

/// The bucket as small as an icon, with the number beside it: in the bars and
/// next to a name.
class StreakBadge extends StatelessWidget {
  const StreakBadge({
    super.key,
    required this.days,
    this.height = 24,
    this.fontSize = 15,
    this.color,
    this.mood = BucketMood.calm,
  });

  final int days;

  /// Of the bucket.
  final double height;
  final double fontSize;
  final Color? color;
  final BucketMood mood;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PopcornBucket(
            level: days < Streak.full ? days : Streak.full,
            height: height,
            // With room for a full one's heap.
            size: Size(height * 1.06, height * 1.28),
            margin: height * .04,
            mood: mood,
            small: true,
            grounded: false,
          ),
          if (days > 0) ...[
            SizedBox(width: height * .22),
            Padding(
              // The figures stand level with the bucket, not with its heap.
              padding: EdgeInsets.only(top: height * .2),
              child: TurningNumber(
                days,
                style: HomeLook.text(fontSize,
                    weight: FontWeight.w600,
                    color: color ?? HomeLook.ink,
                    height: 1.15),
              ),
            ),
          ],
        ],
      );
}

/// The last seven days, today at the end. The days that counted are pieces of
/// popcorn, and the ones in a row hang together.
class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key, required this.streak});

  final Streak streak;

  static bool _same(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final now = streak.date;
    final days = [
      for (var back = 6; back >= 0; back--)
        DateTime(now.year, now.month, now.day - back),
    ];
    final counted = [
      for (final day in days) streak.recent.any((other) => _same(day, other)),
    ];
    final dark = Theme.of(context).brightness == Brightness.dark;
    final chain = PopcornColors.butter.withValues(alpha: dark ? .2 : .38);
    return ExcludeSemantics(
      child: Row(
        key: const ValueKey('streak-week'),
        children: [
          for (final (at, day) in days.indexed)
            Expanded(
              child: Column(
                children: [
                  SizedBox(
                    height: 40,
                    width: double.infinity,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (counted[at])
                          Positioned.fill(
                            top: 1,
                            bottom: 1,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: chain,
                                borderRadius:
                                    BorderRadiusDirectional.horizontal(
                                  start: Radius.circular(
                                      at == 0 || !counted[at - 1] ? 19 : 0),
                                  end: Radius.circular(
                                      at == 6 || !counted[at + 1] ? 19 : 0),
                                ),
                              ),
                            ),
                          ),
                        _Day(
                          counted: counted[at],
                          today: at == 6,
                          shape: day.day,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    DateFormat('EEEEE', locale).format(day),
                    style: HomeLook.text(13,
                        weight: at == 6 ? FontWeight.w600 : FontWeight.w400,
                        color: at == 6 ? HomeLook.ink : HomeLook.muted,
                        height: 1.2),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.counted, required this.today, required this.shape});

  final bool counted;
  final bool today;
  final int shape;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: motionDuration(context, IosMotion.release),
        switchInCurve: IosMotion.spring,
        transitionBuilder: (child, shown) =>
            ScaleTransition(scale: shown, child: child),
        child: counted
            ? PopcornPiece(
                key: const ValueKey(true), size: 30, shape: shape, tone: shape)
            : Container(
                key: const ValueKey(false),
                width: today ? 28 : 8,
                height: today ? 28 : 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: today ? null : HomeLook.line,
                  border: today
                      ? Border.all(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? PopcornColors.butter
                              : const Color(0xFFDE9F1E),
                          width: 2)
                      : null,
                ),
              ),
      );
}
