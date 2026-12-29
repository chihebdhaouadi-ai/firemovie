import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/theme/home_look.dart';
import 'calm_controls.dart';
import 'snowfall.dart';

/// The guest card at Christmas: a night scene with a gift, a lit tree, a
/// swinging star and snow. The pictures were cut out for a dark ground, so
/// the card is dark in light mode too.
class HolidayCard extends StatefulWidget {
  const HolidayCard({
    super.key,
    required this.title,
    required this.body,
    required this.actions,
  });

  final String title;
  final String body;
  final List<Widget> actions;

  /// From the first of December until after the last Christmas, the eastern
  /// one.
  static bool inSeason(DateTime day) =>
      day.month == DateTime.december ||
      (day.month == DateTime.january && day.day <= 10);

  static const _ground = Color(0xFF0F0F0E);
  static const _ink = Color(0xFFF5F5F2);
  static const _body = Color(0xFFD8D8D3);
  static const _quiet = Color(0xFFB4B4AE);
  static const _sage = Color(0xFFAEC4B3);
  static const _onSage = Color(0xFF0D110E);

  /// From this width the scene stands beside the words; below it, under them.
  static const _besideFrom = 620.0;

  /// The scene under the words: its scale, and the height that stays free of
  /// words for it.
  static const _underScale = .33;
  static const _underHeight = 78.0;

  @override
  State<HolidayCard> createState() => _HolidayCardState();
}

class _HolidayCardState extends State<HolidayCard> with SnowTime {
  @override
  Widget build(BuildContext context) {
    Widget words() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.title,
              style: HomeLook.text(17,
                  weight: FontWeight.w600,
                  color: HolidayCard._ink,
                  height: 1.3,
                  tracking: -.01),
            ),
            const SizedBox(height: 4),
            Text(
              widget.body,
              style: HomeLook.text(15, color: HolidayCard._body, height: 1.45),
            ),
            const SizedBox(height: 14),
            Wrap(spacing: 4, runSpacing: 4, children: widget.actions),
          ],
        );
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: ColoredBox(
        color: HolidayCard._ground,
        child: LayoutBuilder(builder: (context, box) {
          if (box.maxWidth >= HolidayCard._besideFrom) {
            return Stack(
              children: [
                // Behind the words, so they stay easy to read.
                Positioned.fill(
                  child: Snowfall(color: Colors.white, child: _scene(.31)),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 174),
                  child: Padding(
                    padding:
                        const EdgeInsetsDirectional.fromSTEB(90, 22, 0, 20),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 380),
                      child: words(),
                    ),
                  ),
                ),
              ],
            );
          }
          return Stack(
            children: [
              Positioned.fill(child: _under()),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    20, 20, 20, HolidayCard._underHeight),
                child: SizedBox(width: double.infinity, child: words()),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _picture(String name, double width, double height, double scale) =>
      Image.asset(
        'assets/holiday/$name.webp',
        width: width * scale,
        height: height * scale,
        fit: BoxFit.fill,
        filterQuality: FilterQuality.medium,
      );

  /// The gift, the bauble and the tree, with their lights.
  Widget _gift(double scale) => CustomPaint(
        foregroundPainter: snowing ? _Lights(snowTime, scale) : null,
        child: _picture('gift', 1032, 562, scale),
      );

  /// Narrow cards: one snowy ground from edge to edge with the gift on it.
  /// The flakes fall under the words only, never through them, and behind
  /// the gift.
  Widget _under() => _turned([
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: HolidayCard._underHeight,
          child: Snowfall(
            color: Colors.white,
            appear: 16,
            child: SizedBox.expand(),
          ),
        ),
        // As wide as the widest of these cards, so it is never stretched;
        // narrower ones show less of its far end.
        Positioned(
          right: 0,
          bottom: 0,
          child: _picture('ground', 620, 40, 1),
        ),
        // Only things that are whole: the tree of the wide card has no top of
        // its own, it needs the card's edge.
        Positioned(
          right: 2,
          bottom: 0,
          child: _picture('present', 504, 215, HolidayCard._underScale),
        ),
      ]);

  /// The pictures in their corners, [scale] points to one of the drawing's.
  Widget _scene(double scale) {
    return _turned([
      Positioned(
        left: 0,
        top: 0,
        child: _picture('branch', 380, 262, scale),
      ),
      Positioned(
        left: 0,
        bottom: 0,
        child: _picture('snow', 380, 152, scale),
      ),
      // A little larger than the card is high, so the tree runs out of it at
      // the top instead of ending inside.
      Positioned(right: 0, bottom: 0, child: _gift(scale * 1.08)),
      Positioned(
        left: 129 * scale - 67 * .764 * scale,
        top: 0,
        child: _Star(
          time: snowTime,
          scale: scale,
          child: Image.asset(
            'assets/holiday/star.webp',
            width: 134 * .764 * scale,
            filterQuality: FilterQuality.medium,
          ),
        ),
      ),
    ]);
  }

  /// Arabic reads from the other side, so the scene turns round with it.
  Widget _turned(List<Widget> pictures) {
    final scene = RepaintBoundary(
        child: ExcludeSemantics(child: Stack(children: pictures)));
    return Directionality.of(context) == TextDirection.rtl
        ? Transform.flip(flipX: true, child: scene)
        : scene;
  }
}

/// The star on its thread, swinging from the branch.
class _Star extends StatelessWidget {
  const _Star({required this.time, required this.scale, required this.child});

  final ValueNotifier<double> time;
  final double scale;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: time,
        builder: (context, seconds, star) => Transform.rotate(
          // Six degrees to each side, there and back in four seconds.
          angle: math.sin(seconds * math.pi / 2) * math.pi / 30,
          alignment: Alignment.topCenter,
          child: star,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 1.2,
              height: 171 * scale,
              color: const Color(0xFFB08A4E),
            ),
            child,
          ],
        ),
      );
}

/// The lights of the tree and the glint on the gold thread, each brightening
/// in its own time.
class _Lights extends CustomPainter {
  _Lights(this.time, this.scale) : super(repaint: time);

  final ValueNotifier<double> time;
  final double scale;

  /// Where they are in the gift picture.
  static const _at = [
    Offset(790, 40),
    Offset(865, 70),
    Offset(735, 113),
    Offset(777, 128),
    Offset(855, 148),
    Offset(690, 211),
    Offset(768, 206),
    Offset(920, 208),
    Offset(665, 284),
    Offset(705, 295),
  ];
  static const _glint = Offset(275, 475);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(scale);
    for (final (i, at) in _at.indexed) {
      final glow = math.sin(time.value * (1.1 + i % 4 * .35) + i * 2.1);
      if (glow <= 0) continue;
      _soft(canvas, at, 52, const Color(0xFFFFC46B), glow * .5);
    }
    // A short flash now and then.
    final flash = math.pow(math.max(0, math.sin(time.value * 1.3)), 6);
    if (flash > .02) {
      _soft(canvas, _glint, 30, const Color(0xFFFFE2A8), flash * .8);
      final pen = Paint()
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFFFF0D0).withValues(alpha: flash * .9);
      final reach = 26.0 * flash;
      canvas
        ..drawLine(_glint - Offset(reach, 0), _glint + Offset(reach, 0), pen)
        ..drawLine(_glint - Offset(0, reach), _glint + Offset(0, reach), pen);
    }
  }

  void _soft(Canvas canvas, Offset at, double radius, Color color, num alpha) {
    final circle = Rect.fromCircle(center: at, radius: radius);
    canvas.drawCircle(
      at,
      radius,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = RadialGradient(colors: [
          color.withValues(alpha: alpha.toDouble()),
          color.withValues(alpha: 0),
        ]).createShader(circle),
    );
  }

  @override
  bool shouldRepaint(_Lights old) => old.time != time || old.scale != scale;
}

/// A button on the night card, whose colours stay in light mode.
class HolidayPill extends StatelessWidget {
  const HolidayPill({
    super.key,
    required this.text,
    required this.onTap,
    this.strong = false,
  });

  final String text;
  final VoidCallback? onTap;
  final bool strong;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: onTap,
        radius: 22,
        builder: (context, hovered) => Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: EdgeInsets.symmetric(horizontal: strong ? 22 : 14),
          decoration: BoxDecoration(
            color: strong
                ? (hovered ? const Color(0xFFC2D5C6) : HolidayCard._sage)
                : null,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              text,
              style: HomeLook.text(
                15,
                weight: strong ? FontWeight.w500 : FontWeight.w500,
                color: strong
                    ? HolidayCard._onSage
                    : hovered
                        ? HolidayCard._ink
                        : HolidayCard._quiet,
              ),
            ),
          ),
        ),
      );
}
