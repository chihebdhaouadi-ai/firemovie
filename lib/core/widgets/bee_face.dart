import 'package:flutter/widgets.dart';

import '../motion.dart';

/// What the bee does with its eyes.
enum BeeEyes { open, shut, peek }

/// The flat bee of the logo, drawn so it can look around. Profile pictures use
/// the 3D one, `BeePortrait`.
///
/// The eyes follow [look] (-1 to 1 each way) and [eyes]; both glide unless the
/// device asks for less motion.
class BeeFace extends StatelessWidget {
  const BeeFace({
    super.key,
    required this.size,
    required this.color,
    required this.eyeColor,
    this.look = Offset.zero,
    this.eyes = BeeEyes.open,
  });

  /// Height; the bee is a little narrower.
  final double size;
  final Color color;
  final Color eyeColor;
  final Offset look;
  final BeeEyes eyes;

  @override
  Widget build(BuildContext context) {
    const duration = Duration(milliseconds: 220);
    return ExcludeSemantics(
      child: TweenAnimationBuilder<Offset>(
        tween: Tween(end: look),
        duration: calmMotion(duration),
        curve: Curves.easeOut,
        builder: (context, look, _) => TweenAnimationBuilder<Offset>(
          // How far each eye is open: dx the first, dy the second.
          tween: Tween(
            end: switch (eyes) {
              BeeEyes.open => const Offset(1, 1),
              BeeEyes.shut => Offset.zero,
              BeeEyes.peek => const Offset(0, 1),
            },
          ),
          duration: calmMotion(duration),
          curve: Curves.easeOut,
          builder: (context, open, _) => CustomPaint(
            size:
                Size(size * BeePainter.box.width / BeePainter.box.height, size),
            painter: BeePainter(
              color: color,
              eyeColor: eyeColor,
              look: look,
              open: open,
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws the bee in the logo's own coordinates: the head's centre is 0,0.
class BeePainter extends CustomPainter {
  const BeePainter({
    required this.color,
    required this.eyeColor,
    this.look = Offset.zero,
    this.open = const Offset(1, 1),
  });

  final Color color;
  final Color eyeColor;
  final Offset look;
  final Offset open;

  /// The logo's bee with a little room around it.
  static const box = Rect.fromLTRB(-140, -200, 140, 128);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / box.width, size.height / box.height)
      ..translate(-box.left, -box.top);
    _head(canvas);
    _eyes(canvas);
    canvas.restore();
  }

  void _head(Canvas canvas) {
    final antennae = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    for (final side in const [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(42 * side, -80)
          ..cubicTo(44 * side, -118, 66 * side, -152, 92 * side, -182),
        antennae,
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(0, -98)
        ..cubicTo(64, -98, 118, -58, 118, -2)
        ..cubicTo(118, 54, 66, 98, 0, 98)
        ..cubicTo(-66, 98, -118, 54, -118, -2)
        ..cubicTo(-118, -58, -64, -98, 0, -98)
        ..close(),
      Paint()..color = color,
    );
  }

  void _eyes(Canvas canvas) {
    final paint = Paint()..color = eyeColor;
    final shift = Offset(look.dx * 20, look.dy * 16);
    for (final (x, open) in [(-48.0, open.dx), (48.0, open.dy)]) {
      final center = Offset(x, -1) + shift;
      if (open < .2) {
        // Shut: a soft curve, as if asleep.
        canvas.drawPath(
          Path()
            ..moveTo(center.dx - 22, center.dy - 4)
            ..quadraticBezierTo(
                center.dx, center.dy + 20, center.dx + 22, center.dy - 4),
          Paint()
            ..color = eyeColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 9
            ..strokeCap = StrokeCap.round,
        );
        continue;
      }
      canvas.drawOval(
        Rect.fromCenter(center: center, width: 34, height: 66 * open),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(BeePainter old) =>
      old.color != color ||
      old.eyeColor != eyeColor ||
      old.look != look ||
      old.open != open;
}
