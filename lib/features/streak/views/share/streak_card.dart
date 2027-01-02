import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/brand.dart';
import '../../data/streak.dart';
import '../popcorn/popcorn_painter.dart';
import '../popcorn/popcorn_pile.dart';

/// The picture of a streak, for social media: the number as large as a film's
/// title on a poster, with the bucket in front of it. Always dark, whatever
/// the theme, since it is looked at elsewhere.
class StreakCard extends StatefulWidget {
  const StreakCard({super.key, required this.days, this.name});

  final int days;
  final String? name;

  /// Four by five, the tallest picture feeds show whole.
  static const size = Size(360, 450);

  @override
  State<StreakCard> createState() => _StreakCardState();
}

class _StreakCardState extends State<StreakCard> {
  late final _pile = PopcornPile()..fill(_level);

  int get _level => widget.days.clamp(0, Streak.full);

  @override
  void didUpdateWidget(StreakCard old) {
    super.didUpdateWidget(old);
    if (old.days != widget.days) _pile.fill(_level);
  }

  @override
  void dispose() {
    _pile.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final digits = '${widget.days}';
    final name = widget.name;
    return MediaQuery(
      // The same for everybody, whatever their text size.
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: SizedBox.fromSize(
        size: StreakCard.size,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -.5),
              radius: 1.05,
              colors: [Color(0xFF7A2A2B), Color(0xFF43191C), Color(0xFF1C0E10)],
              stops: [0, .5, 1],
            ),
          ),
          child: Stack(
            children: [
              // Short numbers are as tall as a film's title; long ones as wide
              // as the picture.
              Positioned(
                left: 20,
                right: 20,
                top: 18,
                height: 212,
                child: FittedBox(
                  child: Text(
                    digits,
                    textDirection: TextDirection.ltr,
                    style: HomeLook.text(200,
                            weight: FontWeight.w600,
                            color: PopcornColors.butter,
                            height: 1)
                        .copyWith(letterSpacing: -10),
                  ),
                ),
              ),
              Positioned.fill(
                child: CustomPaint(
                  painter: PopcornPainter(
                    pile: _pile,
                    height: 172,
                    foot: const Offset(180, 366),
                    dark: true,
                  ),
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                bottom: 22,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.streakRow(widget.days),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: HomeLook.text(20,
                                weight: FontWeight.w600,
                                color: PopcornColors.cream,
                                height: 1.2),
                          ),
                          if (name != null && name.isNotEmpty)
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: HomeLook.text(14,
                                  color: const Color(0xFFD9BFA6), height: 1.3),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 3),
                      child: BrandLogo(height: 24, dark: true),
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
