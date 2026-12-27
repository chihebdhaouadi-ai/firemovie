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

  /// From this width there is room for the star beside the words.
  static const _starFrom = 440.0;

  @override
  State<HolidayCard> createState() => _HolidayCardState();
}

class _HolidayCardState extends State<HolidayCard> with SnowTime {
  @override
  Widget build(BuildContext context) {
    Widget words({double end = 0}) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.only(end: end),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: HomeLook.text(18,
                        weight: FontWeight.w600,
                        color: HolidayCard._ink,
                        height: 1.3,
                        tracking: -.01),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.body,
                    style: HomeLook.text(15,
                        color: HolidayCard._body, height: 1.45),
                  ),
                ],
              ),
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
          // The pictures end where the card ends, so they always stand on its
          // lower edge, behind the words, which stay easy to read.
          Widget card(Widget scene, Widget child) => Stack(
                children: [
                  Positioned.fill(
                      child: Snowfall(color: Colors.white, child: scene)),
                  child,
                ],
              );
          if (box.maxWidth >= HolidayCard._besideFrom) {
            return card(
              _scene(.31),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 174),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(90, 22, 0, 20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 380),
                    child: words(),
                  ),
                ),
              ),
            );
          }
          final star = box.maxWidth >= HolidayCard._starFrom;
          final scale = star ? .25 : .22;
          return card(
            _scene(scale, starAtEnd: true, star: star),
            Padding(
              // The gift and the snow under the words; only the tree reaches
              // up beside the buttons.
              padding: EdgeInsets.fromLTRB(20, 20, 20, 385 * scale),
              child: SizedBox(
                width: double.infinity,
                child: words(end: star ? 380 * scale - 20 : 0),
              ),
            ),
          );
        }),
      ),
    );
  }

  /// The pictures in their corners, [scale] points to one of the drawing's.
  /// The branch with its star hangs where the words start, or on the other
  /// side with [starAtEnd].
  Widget _scene(double scale, {bool star = true, bool starAtEnd = false}) {
    Widget picture(String name, double width, double height) => Image.asset(
          'assets/holiday/$name.webp',
          width: width * scale,
          height: height * scale,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.medium,
        );
    final branch = SizedBox(
      width: 380 * scale,
      height: 330 * scale,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(left: 0, top: 0, child: picture('branch', 380, 262)),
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
        ],
      ),
    );
    final scene = ExcludeSemantics(
      child: Stack(
        children: [
          Positioned(left: 0, bottom: 0, child: picture('snow', 380, 152)),
          Positioned(
            right: 0,
            bottom: 0,
            child: CustomPaint(
              foregroundPainter: snowing ? _Lights(snowTime, scale) : null,
              child: picture('gift', 1032, 562),
            ),
          ),
          if (star)
            Positioned(
              left: starAtEnd ? null : 0,
              right: starAtEnd ? 0 : null,
              top: 0,
              child: Transform.flip(flipX: starAtEnd, child: branch),
            ),
        ],
      ),
    );
    // Arabic reads from the other side, so the scene turns round with it.
    return Directionality.of(context) == TextDirection.rtl
        ? Transform.flip(flipX: true, child: _still(scene))
        : _still(scene);
  }

  Widget _still(Widget scene) => RepaintBoundary(child: scene);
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
                weight: strong ? FontWeight.w600 : FontWeight.w500,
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
